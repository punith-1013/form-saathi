import 'dart:convert';
import 'package:flutter/services.dart';

/// Representation of a Karnataka Bank branch record.
class BankBranchOption {
  const BankBranchOption({
    required this.bank,
    required this.branch,
    required this.city,
    required this.district,
    required this.ifsc,
  });

  final String bank;
  final String branch;
  final String city;
  final String district;
  final String ifsc;

  String get formValue =>
      'Bank: $bank\nBranch: $branch\nCity: $city\nDistrict: $district\nIFSC: $ifsc';

  factory BankBranchOption.fromJson(Map<String, dynamic> json) =>
      BankBranchOption(
        bank: json['bank']?.toString() ?? '',
        branch: json['branch']?.toString() ?? '',
        city: json['city']?.toString() ?? '',
        district: json['district']?.toString() ?? '',
        ifsc: json['ifsc']?.toString() ?? '',
      );
}

/// Service to load and filter Karnataka bank branches from assets.
class BankLookupService {
  static List<BankBranchOption>? _cachedBranches;
  static Future<List<BankBranchOption>>? _loadingFuture;

  /// Loads all bank branches from assets with caching.
  static Future<List<BankBranchOption>> loadKarnatakaBranches() {
    if (_cachedBranches != null) {
      return Future.value(_cachedBranches);
    }
    return _loadingFuture ??= () async {
      try {
        final jsonString = await rootBundle.loadString(
          'assets/karnataka_bank_branches.json',
        );
        final records = jsonDecode(jsonString) as List<dynamic>;
        _cachedBranches = records
            .whereType<Map<String, dynamic>>()
            .map(BankBranchOption.fromJson)
            .where(
              (branch) =>
                  branch.bank.isNotEmpty &&
                  branch.branch.isNotEmpty &&
                  branch.ifsc.isNotEmpty,
            )
            .toList();
        return _cachedBranches!;
      } catch (_) {
        return <BankBranchOption>[];
      }
    }();
  }

  /// Searches and filters branches by search query, bank name, and district.
  static List<BankBranchOption> filterBranches(
    List<BankBranchOption> allBranches, {
    String query = '',
    String? selectedBank,
    String? selectedDistrict,
  }) {
    final cleanQuery = query.trim().toLowerCase();

    return allBranches.where((branch) {
      if (selectedBank != null &&
          selectedBank.isNotEmpty &&
          branch.bank != selectedBank) {
        return false;
      }

      if (selectedDistrict != null &&
          selectedDistrict.isNotEmpty &&
          branch.district != selectedDistrict) {
        return false;
      }

      if (cleanQuery.isEmpty) return true;

      return branch.bank.toLowerCase().contains(cleanQuery) ||
          branch.branch.toLowerCase().contains(cleanQuery) ||
          branch.city.toLowerCase().contains(cleanQuery) ||
          branch.district.toLowerCase().contains(cleanQuery) ||
          branch.ifsc.toLowerCase().contains(cleanQuery);
    }).toList();
  }

  /// Extracts distinct banks for filtering.
  static List<String> extractBanks(List<BankBranchOption> branches) {
    final set = <String>{};
    for (final b in branches) {
      if (b.bank.isNotEmpty) set.add(b.bank);
    }
    final list = set.toList()..sort();
    return list;
  }

  /// Extracts distinct districts for filtering.
  static List<String> extractDistricts(List<BankBranchOption> branches) {
    final set = <String>{};
    for (final b in branches) {
      if (b.district.isNotEmpty) set.add(b.district);
    }
    final list = set.toList()..sort();
    return list;
  }
}
