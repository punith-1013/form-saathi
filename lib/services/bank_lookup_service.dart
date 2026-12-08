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
        final branches = records
            .whereType<Map<String, dynamic>>()
            .map(BankBranchOption.fromJson)
            .where(
              (branch) =>
                  branch.bank.trim().isNotEmpty &&
                  branch.branch.trim().isNotEmpty &&
                  branch.ifsc.trim().isNotEmpty,
            )
            // IFSC is the unique branch identifier; drop accidental duplicates.
            .fold<Map<String, BankBranchOption>>({}, (unique, branch) {
              unique.putIfAbsent(
                branch.ifsc.trim().toUpperCase(),
                () => branch,
              );
              return unique;
            })
            .values
            .toList();
        if (branches.isNotEmpty) {
          _cachedBranches = branches;
        } else {
          _loadingFuture = null;
        }
        return branches;
      } catch (_) {
        // Leave the cache empty so a later open can retry loading the asset.
        _loadingFuture = null;
        return <BankBranchOption>[];
      }
    }();
  }

  /// Searches bank, branch, city, district and IFSC with one query.
  /// Every query word must match somewhere in the branch record, so users can
  /// combine terms such as "Canara Mysuru" or "SBI Jayanagar".
  static List<BankBranchOption> searchBranches(
    List<BankBranchOption> allBranches, {
    required String query,
    int limit = 150,
  }) {
    final words = _normalize(query)
        .split(' ')
        .where((word) => word.isNotEmpty)
        .toList();
    if (words.isEmpty) return const [];

    final ranked = <({BankBranchOption branch, int score})>[];
    for (final branch in allBranches) {
      final bank = _normalize(branch.bank);
      final name = _normalize(branch.branch);
      final city = _normalize(branch.city);
      final district = _normalize(branch.district);
      final ifsc = _normalize(branch.ifsc);
      final fields = [bank, name, city, district, ifsc];
      if (!words.every((word) => fields.any((field) => field.contains(word)))) {
        continue;
      }

      var score = 10;
      final fullQuery = words.join(' ');
      if (bank.startsWith(fullQuery) || ifsc.startsWith(fullQuery)) {
        score = 0;
      } else if (name.startsWith(fullQuery)) {
        score = 1;
      } else if (bank.contains(fullQuery) || ifsc.contains(fullQuery)) {
        score = 2;
      } else if (name.contains(fullQuery)) {
        score = 3;
      } else if (city.contains(fullQuery) || district.contains(fullQuery)) {
        score = 4;
      } else if (words.any((word) => bank.startsWith(word))) {
        score = 5;
      }
      ranked.add((branch: branch, score: score));
    }

    ranked.sort((a, b) {
      final byScore = a.score.compareTo(b.score);
      if (byScore != 0) return byScore;
      final byBank = a.branch.bank.compareTo(b.branch.bank);
      return byBank != 0 ? byBank : a.branch.branch.compareTo(b.branch.branch);
    });
    return ranked.take(limit).map((item) => item.branch).toList();
  }

  static String _normalize(String value) => value
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
      .trim()
      .replaceAll(RegExp(r'\s+'), ' ');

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
