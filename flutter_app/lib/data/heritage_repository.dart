import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/heritage_item.dart';

class CollectionRecord {
  final String status; // 'saved' | 'studied' | 'experienced'
  final String note;

  const CollectionRecord({required this.status, this.note = ''});

  Map<String, dynamic> toJson() => {'status': status, 'note': note};

  factory CollectionRecord.fromJson(Map<String, dynamic> json) =>
      CollectionRecord(
        status: json['status'] as String? ?? 'saved',
        note: json['note'] as String? ?? '',
      );
}

class HeritageRepository {
  static const _collectionKey = 'albion_heritage_collection_v1';

  Future<HeritageCatalog> loadCatalog() async {
    final raw = await rootBundle.loadString(
      'assets/data/heritage_catalog.json',
    );
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return HeritageCatalog.fromJson(map);
  }

  Future<Map<String, CollectionRecord>> loadCollection() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_collectionKey);
    if (raw == null || raw.isEmpty) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map(
      (k, v) =>
          MapEntry(k, CollectionRecord.fromJson(v as Map<String, dynamic>)),
    );
  }

  Future<void> saveCollection(Map<String, CollectionRecord> records) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = records.map((k, v) => MapEntry(k, v.toJson()));
    await prefs.setString(_collectionKey, jsonEncode(payload));
  }
}
