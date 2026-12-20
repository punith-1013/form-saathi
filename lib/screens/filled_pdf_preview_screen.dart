import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../data/form_catalogue_data.dart';
import '../services/pdf_export_service.dart';

/// Shows the generated file before sending those same bytes to the share sheet.
class FilledPdfPreviewScreen extends StatefulWidget {
  const FilledPdfPreviewScreen({
    super.key,
    required this.bytes,
    required this.title,
  });

  final Uint8List bytes;
  final String title;

  @override
  State<FilledPdfPreviewScreen> createState() => _FilledPdfPreviewScreenState();
}

class _FilledPdfPreviewScreenState extends State<FilledPdfPreviewScreen> {
  bool _sharing = false;

  Future<void> _share() async {
    setState(() => _sharing = true);
    try {
      final shared = await PdfExportService.sharePreparedPdf(
        widget.bytes,
        widget.title,
      );
      if (!shared && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(t('Sharing was unavailable. Please try again.')),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(t('Could not share the PDF. Please try again.')),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(t('Filled PDF preview'))),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PdfPreview(
                build: (_) async => widget.bytes,
                useActions: false,
                allowPrinting: false,
                allowSharing: false,
                canChangePageFormat: false,
                canChangeOrientation: false,
                canDebug: false,
                dynamicLayout: false,
                onError: (_, error) => Center(
                  child: Text(
                    t(
                      'PDF preview could not be displayed. You can still share the generated file.',
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _sharing ? null : _share,
                  icon: const Icon(Icons.share_rounded),
                  label: Text(t('Share this filled PDF')),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
