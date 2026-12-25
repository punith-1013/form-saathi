import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf/pdf.dart' as pdfcore;
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../data/published_bank_forms.dart';

/// Places reviewed answers on a published form when no layout is mapped yet.
class BankReferenceFillScreen extends StatefulWidget {
  const BankReferenceFillScreen({
    super.key,
    required this.form,
    required this.answers,
  });

  final PublishedBankForm form;
  final Map<String, String> answers;

  @override
  State<BankReferenceFillScreen> createState() => _BankReferenceFillScreenState();
}

class _BankReferenceFillScreenState extends State<BankReferenceFillScreen> {
  final pages = <Uint8List>[];
  final placements = <int, List<_Placement>>{};
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await rootBundle.load(widget.form.asset);
      final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      await for (final page in Printing.raster(bytes, dpi: 130)) {
        pages.add(await page.toPng());
        if (!mounted) return;
        setState(() {});
      }
    } catch (e) {
      error = 'Could not load the bank form: $e';
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _place(int page, Offset point) async {
    final entries = widget.answers.entries
        .where((e) => e.value.trim().isNotEmpty && !e.key.startsWith('Confirm '))
        .toList();
    final chosen = await showModalBottomSheet<MapEntry<String, String>>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * .65,
          child: ListView(
            children: [
              const ListTile(title: Text('Choose the answer for this position')),
              for (final entry in entries)
                ListTile(
                  title: Text(entry.key),
                  subtitle: Text(entry.value),
                  onTap: () => Navigator.pop(context, entry),
                ),
            ],
          ),
        ),
      ),
    );
    if (chosen == null || !mounted) return;
    setState(() {
      placements.putIfAbsent(page, () => []).add(
        _Placement(point, chosen.key, chosen.value),
      );
    });
  }

  Future<void> _export() async {
    final doc = pw.Document();
    final font = pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSansKannada.ttf'));
    for (var i = 0; i < pages.length; i++) {
      final image = pw.MemoryImage(pages[i]);
      final size = await _imageSize(pages[i]);
      final width = size.width;
      final height = size.height;
      final scale = 72 / 130;
      doc.addPage(pw.Page(
        pageFormat: pdfcore.PdfPageFormat(width * scale, height * scale),
        margin: pw.EdgeInsets.zero,
        build: (_) => pw.Stack(children: [
          pw.Positioned.fill(child: pw.Image(image, fit: pw.BoxFit.fill)),
          for (final item in placements[i] ?? <_Placement>[])
            pw.Positioned(
              left: item.point.dx * width * scale,
              top: item.point.dy * height * scale,
              child: pw.Text(item.value, style: pw.TextStyle(font: font, fontSize: 8)),
            ),
        ]),
      ));
    }
    final bytes = await doc.save();
    await Printing.sharePdf(bytes: bytes, filename: 'FormSaathi-bank-draft.pdf');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text('${widget.form.bank} · Draft'),
      actions: [
        IconButton(
          tooltip: 'Share draft PDF',
          onPressed: loading || pages.isEmpty || error != null ? null : _export,
          icon: const Icon(Icons.share),
        ),
      ],
    ),
    body: Column(children: [
      const Padding(
        padding: EdgeInsets.all(12),
        child: Text('Tap a blank area and choose an answer. Long press an answer to remove it. Review positions before sharing.'),
      ),
      if (loading) const LinearProgressIndicator(),
      if (error != null) Text(error!),
      Expanded(
        child: ListView.builder(
          itemCount: pages.length,
          itemBuilder: (context, page) => Padding(
            padding: const EdgeInsets.all(12),
            child: LayoutBuilder(builder: (context, constraints) {
              return FutureBuilder<Size>(
                future: _imageSize(pages[page]),
                builder: (context, snapshot) {
                  final size = snapshot.data;
                  if (size == null) return const SizedBox.shrink();
                  final width = constraints.maxWidth;
                  final height = width * size.height / size.width;
                  return GestureDetector(
                    onTapDown: (details) => _place(page, Offset(
                      (details.localPosition.dx / width).clamp(0.0, 1.0),
                      (details.localPosition.dy / height).clamp(0.0, 1.0),
                    )),
                    child: SizedBox(width: width, height: height, child: Stack(children: [
                      Positioned.fill(child: Image.memory(pages[page], fit: BoxFit.fill)),
                      for (final item in placements[page] ?? <_Placement>[])
                        Positioned(
                          left: item.point.dx * width,
                          top: item.point.dy * height,
                          child: GestureDetector(
                            onLongPress: () => setState(() => placements[page]!.remove(item)),
                            child: Text(item.value, style: const TextStyle(
                              color: Color(0xff142a4c), fontSize: 11,
                              backgroundColor: Colors.white,
                            )),
                          ),
                        ),
                    ])),
                  );
                },
              );
            }),
          ),
        ),
      ),
    ]),
  );
}

Future<Size> _imageSize(Uint8List bytes) async {
  final image = await decodeImageFromList(bytes);
  final size = Size(image.width.toDouble(), image.height.toDouble());
  image.dispose();
  return size;
}

class _Placement {
  const _Placement(this.point, this.label, this.value);
  final Offset point;
  final String label, value;
}
