import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../shared/models/proposal_history_entry.dart';

class LocalStorageService {
  static const String _boxName = 'proposals';
  late Box<String> _box;

  Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox<String>(_boxName);
  }

  List<ProposalHistoryEntry> getAll() {
    try {
      return _box.values.map((jsonStr) {
        return ProposalHistoryEntry.fromJson(
          jsonDecode(jsonStr) as Map<String, dynamic>,
        );
      }).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (e) {
      debugPrint('Error reading proposals: $e');
      return [];
    }
  }

  Future<void> add(ProposalHistoryEntry entry) async {
    await _box.put(entry.id, jsonEncode(entry.toJson()));
  }

  Future<void> update(ProposalHistoryEntry entry) async {
    await _box.put(entry.id, jsonEncode(entry.toJson()));
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  Future<void> clearAll() async {
    await _box.clear();
  }

  ProposalHistoryEntry? get(String id) {
    final jsonStr = _box.get(id);
    if (jsonStr == null) return null;
    return ProposalHistoryEntry.fromJson(
      jsonDecode(jsonStr) as Map<String, dynamic>,
    );
  }

  int get activeCount =>
      getAll().where((e) => e.status == ProposalStatus.processing).length;

  int get completedCount =>
      getAll().where((e) => e.status == ProposalStatus.completed).length;
}
