import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Database lokal SQLite (`sqflite`) untuk penyimpanan persisten & dukungan offline.
class LocalDbService {
  static Database? _db;
  static bool _unavailable = false;

  static Future<Database?> _database() async {
    if (kIsWeb || _unavailable) return null;
    if (_db != null && _db!.isOpen) return _db;
    try {
      final dbDir = await getDatabasesPath();
      final dbPath = p.join(dbDir, 'ruangaksi_local.db');
      _db = await openDatabase(
        dbPath,
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE user_profile (
              uid TEXT PRIMARY KEY,
              data_json TEXT NOT NULL,
              updated_at INTEGER NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE communities (
              community_id TEXT PRIMARY KEY,
              owner_uid TEXT,
              status_verifikasi TEXT,
              data_json TEXT NOT NULL,
              updated_at INTEGER NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE actions (
              action_id TEXT PRIMARY KEY,
              owner_uid TEXT,
              community_id TEXT,
              status TEXT,
              data_json TEXT NOT NULL,
              updated_at INTEGER NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE donations (
              donation_id TEXT PRIMARY KEY,
              donor_uid TEXT,
              action_id TEXT,
              status_transaksi TEXT,
              data_json TEXT NOT NULL,
              updated_at INTEGER NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE volunteer_registrations (
              reg_id TEXT PRIMARY KEY,
              user_uid TEXT,
              action_id TEXT,
              status_pendaftaran TEXT,
              data_json TEXT NOT NULL,
              updated_at INTEGER NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE action_reports (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              action_id TEXT,
              data_json TEXT NOT NULL,
              updated_at INTEGER NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE form_drafts (
              draft_key TEXT PRIMARY KEY,
              data_json TEXT NOT NULL,
              updated_at INTEGER NOT NULL
            )
          ''');
        },
      );
      return _db;
    } catch (_) {
      _unavailable = true;
      return null;
    }
  }

  static dynamic _sanitizeValue(dynamic v) {
    if (v is Timestamp) return v.toDate().toIso8601String();
    if (v is DateTime) return v.toIso8601String();
    if (v is FieldValue) return DateTime.now().toIso8601String();
    if (v is Map) {
      return v.map((k, val) => MapEntry(k.toString(), _sanitizeValue(val)));
    }
    if (v is List) return v.map(_sanitizeValue).toList();
    return v;
  }

  static String _encode(Map<String, dynamic> map) =>
      jsonEncode(_sanitizeValue(map));

  static Map<String, dynamic>? _decode(Object? raw) {
    if (raw is! String || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {}
    return null;
  }

  // --- USER PROFILE ---

  static Future<void> saveUserProfile(String uid, Map<String, dynamic> profile) async {
    final db = await _database();
    if (db == null || uid.isEmpty) return;
    await db.insert(
      'user_profile',
      {
        'uid': uid,
        'data_json': _encode(profile),
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<Map<String, dynamic>?> getUserProfile(String uid) async {
    final db = await _database();
    if (db == null || uid.isEmpty) return null;
    final rows = await db.query(
      'user_profile',
      where: 'uid = ?',
      whereArgs: [uid],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _decode(rows.first['data_json']);
  }

  // --- COMMUNITIES ---

  static Future<void> upsertCommunity(Map<String, dynamic> comm) async {
    final db = await _database();
    if (db == null) return;
    final id = (comm['community_id'] ?? comm['id'] ?? '').toString();
    if (id.isEmpty) return;
    await db.insert(
      'communities',
      {
        'community_id': id,
        'owner_uid': (comm['owner_uid'] ?? '').toString(),
        'status_verifikasi': (comm['status_verifikasi'] ?? 'pending').toString(),
        'data_json': _encode(comm),
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<Map<String, dynamic>?> getUserCommunity(String uid) async {
    final db = await _database();
    if (db == null || uid.isEmpty) return null;
    final rows = await db.query(
      'communities',
      where: 'owner_uid = ?',
      whereArgs: [uid],
      orderBy: 'updated_at DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _decode(rows.first['data_json']);
  }

  static Future<List<Map<String, dynamic>>> getCommunitiesByStatus(String status) async {
    final db = await _database();
    if (db == null) return [];
    final rows = await db.query(
      'communities',
      where: 'status_verifikasi = ?',
      whereArgs: [status],
      orderBy: 'updated_at DESC',
    );
    return rows.map((r) => _decode(r['data_json'])).whereType<Map<String, dynamic>>().toList();
  }

  // --- ACTIONS / CAMPAIGNS ---

  static Future<void> upsertAction(Map<String, dynamic> action) async {
    final db = await _database();
    if (db == null) return;
    final id = (action['action_id'] ?? action['id'] ?? '').toString();
    if (id.isEmpty) return;
    await db.insert(
      'actions',
      {
        'action_id': id,
        'owner_uid': (action['owner_uid'] ?? '').toString(),
        'community_id': (action['community_id'] ?? '').toString(),
        'status': (action['status'] ?? 'pending').toString(),
        'data_json': _encode(action),
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<void> upsertActions(List<Map<String, dynamic>> list) async {
    for (final a in list) {
      await upsertAction(a);
    }
  }

  static Future<List<Map<String, dynamic>>> getActionsByStatus(String status) async {
    final db = await _database();
    if (db == null) return [];
    final rows = await db.query(
      'actions',
      where: 'status = ?',
      whereArgs: [status],
      orderBy: 'updated_at DESC',
    );
    return rows.map((r) => _decode(r['data_json'])).whereType<Map<String, dynamic>>().toList();
  }

  static Future<List<Map<String, dynamic>>> getCommunityActions(
      String ownerUid, String? communityId) async {
    final db = await _database();
    if (db == null) return [];
    final rows = (communityId != null && communityId.isNotEmpty)
        ? await db.query(
            'actions',
            where: 'community_id = ? OR owner_uid = ?',
            whereArgs: [communityId, ownerUid],
            orderBy: 'updated_at DESC',
          )
        : await db.query(
            'actions',
            where: 'owner_uid = ?',
            whereArgs: [ownerUid],
            orderBy: 'updated_at DESC',
          );
    return rows.map((r) => _decode(r['data_json'])).whereType<Map<String, dynamic>>().toList();
  }

  // --- DONATIONS ---

  static Future<void> upsertDonation(Map<String, dynamic> d) async {
    final db = await _database();
    if (db == null) return;
    final id = (d['donation_id'] ?? d['id'] ?? '').toString();
    if (id.isEmpty) return;
    await db.insert(
      'donations',
      {
        'donation_id': id,
        'donor_uid': (d['donor_uid'] ?? '').toString(),
        'action_id': (d['action_id'] ?? '').toString(),
        'status_transaksi': (d['status_transaksi'] ?? d['status'] ?? 'menunggu_konfirmasi').toString(),
        'data_json': _encode(d),
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<void> upsertDonations(List<Map<String, dynamic>> list) async {
    for (final d in list) {
      await upsertDonation(d);
    }
  }

  static Future<List<Map<String, dynamic>>> getUserDonations(String uid) async {
    final db = await _database();
    if (db == null || uid.isEmpty) return [];
    final rows = await db.query(
      'donations',
      where: 'donor_uid = ?',
      whereArgs: [uid],
      orderBy: 'updated_at DESC',
    );
    return rows.map((r) => _decode(r['data_json'])).whereType<Map<String, dynamic>>().toList();
  }

  static Future<List<Map<String, dynamic>>> getDonationsForAction(String actionId) async {
    final db = await _database();
    if (db == null || actionId.isEmpty) return [];
    final rows = await db.query(
      'donations',
      where: 'action_id = ?',
      whereArgs: [actionId],
      orderBy: 'updated_at DESC',
    );
    return rows.map((r) => _decode(r['data_json'])).whereType<Map<String, dynamic>>().toList();
  }

  static Future<List<Map<String, dynamic>>> getPendingDonations() async {
    final db = await _database();
    if (db == null) return [];
    final rows = await db.query(
      'donations',
      where: 'status_transaksi = ? OR status_transaksi = ?',
      whereArgs: ['menunggu_konfirmasi', 'pending'],
      orderBy: 'updated_at DESC',
    );
    return rows.map((r) => _decode(r['data_json'])).whereType<Map<String, dynamic>>().toList();
  }

  // --- VOLUNTEER REGISTRATIONS ---

  static Future<void> upsertRegistration(Map<String, dynamic> reg) async {
    final db = await _database();
    if (db == null) return;
    final id = (reg['reg_id'] ?? reg['id'] ?? '').toString();
    if (id.isEmpty) return;
    await db.insert(
      'volunteer_registrations',
      {
        'reg_id': id,
        'user_uid': (reg['user_uid'] ?? '').toString(),
        'action_id': (reg['action_id'] ?? '').toString(),
        'status_pendaftaran': (reg['status_pendaftaran'] ?? reg['status'] ?? 'menunggu_konfirmasi').toString(),
        'data_json': _encode(reg),
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<void> upsertRegistrations(List<Map<String, dynamic>> list) async {
    for (final r in list) {
      await upsertRegistration(r);
    }
  }

  static Future<List<Map<String, dynamic>>> getUserRegistrations(String uid) async {
    final db = await _database();
    if (db == null || uid.isEmpty) return [];
    final rows = await db.query(
      'volunteer_registrations',
      where: 'user_uid = ?',
      whereArgs: [uid],
      orderBy: 'updated_at DESC',
    );
    return rows.map((r) => _decode(r['data_json'])).whereType<Map<String, dynamic>>().toList();
  }

  static Future<List<Map<String, dynamic>>> getRegistrationsForAction(String actionId) async {
    final db = await _database();
    if (db == null || actionId.isEmpty) return [];
    final rows = await db.query(
      'volunteer_registrations',
      where: 'action_id = ?',
      whereArgs: [actionId],
      orderBy: 'updated_at DESC',
    );
    return rows.map((r) => _decode(r['data_json'])).whereType<Map<String, dynamic>>().toList();
  }

  // --- ACTION REPORTS ---

  static Future<void> saveReport(Map<String, dynamic> report) async {
    final db = await _database();
    if (db == null) return;
    await db.insert(
      'action_reports',
      {
        'action_id': (report['action_id'] ?? '').toString(),
        'data_json': _encode(report),
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
    );
  }

  static Future<List<Map<String, dynamic>>> getReportsForAction(String actionId) async {
    final db = await _database();
    if (db == null || actionId.isEmpty) return [];
    final rows = await db.query(
      'action_reports',
      where: 'action_id = ?',
      whereArgs: [actionId],
      orderBy: 'updated_at DESC',
    );
    return rows.map((r) => _decode(r['data_json'])).whereType<Map<String, dynamic>>().toList();
  }

  // --- FORM DRAFTS ---

  static Future<void> saveDraft(String key, Map<String, dynamic> data) async {
    final db = await _database();
    if (db == null) return;
    await db.insert(
      'form_drafts',
      {
        'draft_key': key,
        'data_json': _encode(data),
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<Map<String, dynamic>?> getDraft(String key) async {
    final db = await _database();
    if (db == null) return null;
    final rows = await db.query(
      'form_drafts',
      where: 'draft_key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _decode(rows.first['data_json']);
  }

  static Future<void> clearDraft(String key) async {
    final db = await _database();
    if (db == null) return;
    await db.delete('form_drafts', where: 'draft_key = ?', whereArgs: [key]);
  }

  // --- STATUS UPDATES & SIGN OUT ---

  static Future<void> updateRecordStatus(
      String table, String idCol, String id, String statusCol, String newStatus,
      {String? note}) async {
    final db = await _database();
    if (db == null || id.isEmpty) return;
    final rows = await db.query(table, where: '$idCol = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return;
    final existing = _decode(rows.first['data_json']) ?? {};
    existing[statusCol] = newStatus;
    if (table == 'donations') existing['status'] = newStatus;
    if (table == 'volunteer_registrations') existing['status'] = newStatus;
    if (note != null && note.isNotEmpty) existing['catatan_revisi'] = note;
    await db.update(
      table,
      {
        statusCol: newStatus,
        'data_json': _encode(existing),
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      where: '$idCol = ?',
      whereArgs: [id],
    );
  }

  static Future<void> clearSessionData() async {
    final db = await _database();
    if (db == null) return;
    await db.delete('user_profile');
    await db.delete('communities');
    await db.delete('donations');
    await db.delete('volunteer_registrations');
    await db.delete('form_drafts');
  }
}
