import 'package:material_ui/material_ui.dart';
import '../data/form_catalogue_data.dart';
import '../services/bank_lookup_service.dart';

/// Interactive modal for browsing and selecting Karnataka bank branches.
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
  }) {
    return showModalBottomSheet<BankBranchOption>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => BankBranchPickerDialog(
        branches: branches,
        initialValue: initialValue,
      ),
    );
  }

  @override
  State<BankBranchPickerDialog> createState() => _BankBranchPickerDialogState();
}

class _BankBranchPickerDialogState extends State<BankBranchPickerDialog> {
  final _searchController = TextEditingController();
  String _query = '';
  String? _selectedBank;
  String? _selectedDistrict;

  late final List<String> _banks;
  late final List<String> _districts;

  @override
  void initState() {
    super.initState();
    _banks = BankLookupService.extractBanks(widget.branches);
    _districts = BankLookupService.extractDistricts(widget.branches);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = BankLookupService.filterBranches(
      widget.branches,
      query: _query,
      selectedBank: _selectedBank,
      selectedDistrict: _selectedDistrict,
    );

    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: const BoxDecoration(
        color: kPaper,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    t('Select bank and branch in Karnataka'),
                    style: const TextStyle(
                      fontSize: 18,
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

          // Search Field
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: t('Search by bank, branch, city or IFSC...'),
                prefixIcon: const Icon(Icons.search_rounded, color: kTeal),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
              ),
              onChanged: (val) => setState(() => _query = val),
            ),
          ),
          const SizedBox(height: 10),

          // Filters row: Bank and District dropdowns
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                // Bank filter
                Expanded(
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _selectedBank,
                    decoration: InputDecoration(
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      hintText: t('All banks'),
                      hintStyle: const TextStyle(fontSize: 13),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: null,
                        child: Text(t('All banks'),
                            style: const TextStyle(fontSize: 13)),
                      ),
                      ..._banks.map(
                        (b) => DropdownMenuItem(
                          value: b,
                          child: Text(b,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13)),
                        ),
                      ),
                    ],
                    onChanged: (val) => setState(() => _selectedBank = val),
                  ),
                ),
                const SizedBox(width: 8),

                // District filter
                Expanded(
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _selectedDistrict,
                    decoration: InputDecoration(
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      hintText: t('All districts'),
                      hintStyle: const TextStyle(fontSize: 13),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: null,
                        child: Text(t('All districts'),
                            style: const TextStyle(fontSize: 13)),
                      ),
                      ..._districts.map(
                        (d) => DropdownMenuItem(
                          value: d,
                          child: Text(d,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13)),
                        ),
                      ),
                    ],
                    onChanged: (val) => setState(() => _selectedDistrict = val),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Count indicator
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Text(
                  '${filtered.length} ${t('branches found')}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: kMuted,
                  ),
                ),
                const Spacer(),
                if (_selectedBank != null || _selectedDistrict != null || _query.isNotEmpty)
                  TextButton(
                    onPressed: () {
                      _searchController.clear();
                      setState(() {
                        _query = '';
                        _selectedBank = null;
                        _selectedDistrict = null;
                      });
                    },
                    child: Text(t('Reset filters'), style: const TextStyle(fontSize: 12)),
                  ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Branches List
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        t('No matches found. Try another search or enter the branch manually.'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: kMuted),
                      ),
                    ),
                  )
                : ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, idx) {
                      final b = filtered[idx];
                      return Semantics(
                        button: true,
                        label: '${b.bank}, ${b.branch} branch, ${b.city}, IFSC ${b.ifsc}',
                        child: Card(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 4),
                          elevation: 0.5,
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            title: Text(
                              '${b.bank} - ${b.branch}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: kInk,
                              ),
                            ),
                            subtitle: Text(
                              '${b.city}, ${b.district}\nIFSC: ${b.ifsc}',
                              style: const TextStyle(
                                  fontSize: 13, height: 1.3, color: kMuted),
                            ),
                            trailing: const Icon(Icons.arrow_forward_ios_rounded,
                                size: 16, color: kTeal),
                            onTap: () => Navigator.of(context).pop(b),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
