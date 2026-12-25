import 'package:material_ui/material_ui.dart';

import '../data/form_catalogue_data.dart';
import '../services/bank_lookup_service.dart';

/// Search-first picker for selecting a Karnataka bank branch.
class BankBranchPickerDialog extends StatefulWidget {
  const BankBranchPickerDialog({
    super.key,
    required this.branches,
    this.initialValue,
  });

  final List<BankBranchOption> branches;
  final String? initialValue;

  static Future<BankBranchOption?> show(
    BuildContext context, {
    required List<BankBranchOption> branches,
    String? initialValue,
  }) => showModalBottomSheet<BankBranchOption>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) =>
        BankBranchPickerDialog(branches: branches, initialValue: initialValue),
  );

  @override
  State<BankBranchPickerDialog> createState() => _BankBranchPickerDialogState();
}

class _BankBranchPickerDialogState extends State<BankBranchPickerDialog> {
  final _searchController = TextEditingController();
  String _query = '';
  String? _cachedQuery;
  List<BankBranchOption> _cachedResults = const [];
  late final List<String> _popularBanks;

  @override
  void initState() {
    super.initState();
    _popularBanks = _quickBankNames();
    // If the user is changing a previously selected branch, reopen the list
    // around that IFSC instead of showing an empty search.
    final existingIfsc = RegExp(
      r'IFSC:\s*([A-Za-z0-9]+)',
      caseSensitive: false,
    ).firstMatch(widget.initialValue ?? '')?.group(1);
    if (existingIfsc != null) {
      _query = existingIfsc.toUpperCase();
      _searchController.text = _query;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _setSearch(String value) {
    _searchController.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
    setState(() => _query = value);
  }

  @override
  Widget build(BuildContext context) {
    if (_cachedQuery != _query) {
      _cachedQuery = _query;
      _cachedResults = BankLookupService.searchBranches(
        widget.branches,
        query: _query,
      );
    }
    final filtered = _cachedResults;
    final quickBankNames = _popularBanks;
    final availableHeight = MediaQuery.sizeOf(context).height * 0.88;

    return Container(
      height: availableHeight,
      decoration: const BoxDecoration(
        color: kPaper,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    t('Find your bank branch'),
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: kInk,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: t('Close'),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: TextField(
              controller: _searchController,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: t('Search bank, branch, district or IFSC'),
                prefixIcon: const Icon(Icons.search_rounded, color: kTeal),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: t('Clear search'),
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => _setSearch(''),
                      ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          if (widget.branches.isNotEmpty && _query.trim().isEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  t('Popular banks'),
                  style: const TextStyle(
                    color: kMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Wrap(
                spacing: 7,
                runSpacing: 4,
                children: quickBankNames
                    .map(
                      (bank) => ActionChip(
                        visualDensity: VisualDensity.compact,
                        label: Text(bank),
                        onPressed: () => _setSearch(bank),
                        backgroundColor: Colors.white,
                        side: const BorderSide(color: Color(0xFFDCE7E3)),
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.branches.isEmpty
                        ? t('Branch list unavailable')
                        : _query.trim().isEmpty
                        ? t(
                            'Type a bank, branch, city, district or IFSC to search.',
                          )
                        : filtered.length == 150
                        ? t(
                            'Showing the first 150 matches. Add a district or area to narrow your search.',
                          )
                        : '${filtered.length} ${t('matching branches')}',
                    style: const TextStyle(color: kMuted, fontSize: 12),
                  ),
                ),
                if (_query.isNotEmpty)
                  TextButton(
                    onPressed: () => _setSearch(''),
                    child: Text(t('Clear search')),
                  ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: widget.branches.isEmpty
                ? _message(
                    t(
                      'Could not load the branch list. Enter the branch manually.',
                    ),
                    icon: Icons.cloud_off_outlined,
                  )
                : _query.trim().isEmpty
                ? _message(
                    t(
                      'Search for the bank and the area. You can search by district too.',
                    ),
                    icon: Icons.travel_explore_rounded,
                  )
                : filtered.isEmpty
                ? _message(
                    t(
                      'No matches found. Check the spelling or try the district name.',
                    ),
                    icon: Icons.search_off_rounded,
                  )
                : ListView.separated(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 18),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 7),
                    itemBuilder: (context, index) {
                      final branch = filtered[index];
                      return Card(
                        margin: EdgeInsets.zero,
                        elevation: 0,
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: const BorderSide(color: Color(0xFFE3EBE7)),
                        ),
                        child: Semantics(
                          button: true,
                          label:
                              '${branch.bank}, ${branch.branch}, ${branch.district}, IFSC ${branch.ifsc}',
                          child: ListTile(
                            contentPadding: const EdgeInsets.fromLTRB(
                              14,
                              5,
                              8,
                              5,
                            ),
                            title: Text(
                              branch.bank,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: kInk,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 3),
                              child: Text(
                                '${branch.branch}\n${branch.city}, ${branch.district}  ·  IFSC ${branch.ifsc}',
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: kMuted,
                                  height: 1.35,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            trailing: TextButton.icon(
                              onPressed: () =>
                                  Navigator.of(context).pop(branch),
                              icon: const Icon(Icons.add_rounded, size: 18),
                              label: Text(t('Add')),
                            ),
                            onTap: () => Navigator.of(context).pop(branch),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 6, 18, 10),
              child: Text(
                t(
                  'Branch details come from a public IFSC directory. Confirm them with your bank.',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(color: kMuted, fontSize: 10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<String> _quickBankNames() {
    final allBanks = BankLookupService.extractBanks(widget.branches);
    const preferred = [
      'State Bank of India',
      'Canara Bank',
      'HDFC Bank',
      'ICICI Bank',
      'Bank of Baroda',
      'Union Bank of India',
    ];
    final found = <String>[];
    for (final wanted in preferred) {
      for (final bank in allBanks) {
        if (bank.toLowerCase().contains(wanted.toLowerCase()) &&
            !found.contains(bank)) {
          found.add(bank);
          break;
        }
      }
    }
    return found;
  }

  Widget _message(String text, {required IconData icon}) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 38, color: kTeal),
          const SizedBox(height: 12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: kMuted, height: 1.45),
          ),
        ],
      ),
    ),
  );
}
