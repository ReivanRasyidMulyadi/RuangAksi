import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'demo_session.dart';

/// Layanan backend terpusat RuangAksi sesuai PRD v0.2 (Firebase Auth + Cloud Firestore).
class BackendService {
  static bool get _ready => Firebase.apps.isNotEmpty;
  static FirebaseAuth? get _auth => _ready ? FirebaseAuth.instance : null;
  static FirebaseFirestore? get _db =>
      _ready ? FirebaseFirestore.instance : null;
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();
  static const String _roleCacheKey = 'ruangaksi_cached_role';

  static Future<void> _cacheRole(String role) async {
    try {
      await _secureStorage.write(key: _roleCacheKey, value: role);
    } catch (_) {}
  }

  static Future<String> getCachedRole() async {
    try {
      return await _secureStorage.read(key: _roleCacheKey) ?? 'user';
    } catch (_) {
      return 'user';
    }
  }

  static Future<String?> restoreSessionRoute() async {
    final user = _auth?.currentUser;
    if (user == null) return null;
    String name = user.displayName ?? 'Pengguna RuangAksi';
    String phone = user.phoneNumber ?? '-';
    String role = await getCachedRole();
    String domicile = 'Indonesia';
    String bio = '';
    try {
      final doc = await _db?.collection('users').doc(user.uid).get();
      final data = doc?.data();
      if (data != null) {
        name = (data['nama'] ?? name).toString();
        phone = (data['no_wa'] ?? phone).toString();
        role = (data['role'] ?? role).toString();
        domicile = (data['domicile'] ?? domicile).toString();
        bio = (data['bio'] ?? bio).toString();
      }
    } catch (_) {}
    await _cacheRole(role);
    DemoSession.current = DemoAccount(
      name: name,
      email: user.email ?? '',
      phone: phone,
      role: role,
      domicile: domicile,
      bio: bio,
    );
    return (role == 'admin' || role == 'moderator')
        ? '/dashboard-moderasi-tab-aksi'
        : '/beranda';
  }

  static Future<bool> signIn(String email, String password) async {
    final auth = _auth;
    if (auth == null) return false;
    try {
      final cred = await auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user;
      if (user != null) {
        String name = user.displayName ?? 'Pengguna RuangAksi';
        String phone = '-';
        String role = 'user';
        String domicile = 'Indonesia';
        String bio = '';
        try {
          final doc = await _db?.collection('users').doc(user.uid).get();
          final data = doc?.data();
          if (data != null) {
            name = (data['nama'] ?? name).toString();
            phone = (data['no_wa'] ?? phone).toString();
            role = (data['role'] ?? role).toString();
            domicile = (data['domicile'] ?? domicile).toString();
            bio = (data['bio'] ?? bio).toString();
          }
        } catch (_) {}
        await _cacheRole(role);
        DemoSession.current = DemoAccount(
          name: name,
          email: user.email ?? email.trim(),
          phone: phone,
          role: role,
          domicile: domicile,
          bio: bio,
        );
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  static Future<String?> signUp({
    required String fullName,
    required String email,
    required String whatsapp,
    required String password,
  }) async {
    final auth = _auth;
    if (auth == null) {
      DemoSession.current = DemoAccount(
        name: fullName.trim(),
        email: email.trim(),
        phone: whatsapp.trim(),
        role: 'user',
      );
      return null;
    }
    try {
      final cred = await auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user;
      if (user != null) {
        await user.updateDisplayName(fullName.trim());
        await _db?.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'nama': fullName.trim(),
          'email': email.trim(),
          'no_wa': whatsapp.trim(),
          'role': 'user',
          'created_at': FieldValue.serverTimestamp(),
        });
        await _cacheRole('user');
      }
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Gagal mendaftar di Firebase Auth';
    } catch (e) {
      return 'Gagal mendaftar: $e';
    }
  }

  static Future<bool> resetPassword(String email) async {
    final trimmed = email.trim();
    if (trimmed.isEmpty) return false;
    final auth = _auth;
    if (auth == null) return true;
    try {
      await auth.sendPasswordResetEmail(email: trimmed);
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> signOut() async {
    DemoSession.logout();
    try {
      await _secureStorage.delete(key: _roleCacheKey);
      await _auth?.signOut();
    } catch (_) {}
  }

  static Future<String?> uploadFileBytes({
    required String bucket,
    required String fileName,
    required Uint8List bytes,
  }) async {
    if (bytes.lengthInBytes <= 350 * 1024) {
      return 'data:image/jpeg;base64,${base64Encode(bytes)}';
    }
    return '${DateTime.now().millisecondsSinceEpoch}_$fileName';
  }

  static Future<void> submitDonation({
    required String donationType,
    String actionId = 'default_action',
    int amount = 0,
    String? deliveryMethod,
    String? itemsSummary,
    String? proofUrl,
    bool isAnonymous = false,
  }) async {
    final refId = 'DON-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    final donorName = isAnonymous ? 'Hamba Allah' : DemoSession.current.name;
    DemoSession.localDonations.insert(0, {
      'id': refId,
      'donation_id': refId,
      'action_id': actionId,
      'title': 'Donasi RuangAksi',
      'amount': amount,
      'nominal': amount,
      'donation_type': donationType,
      'jenis': donationType == 'goods' ? 'barang' : 'dana',
      'delivery_method': deliveryMethod,
      'items_summary': itemsSummary,
      'status': 'menunggu_konfirmasi',
      'status_transaksi': 'menunggu_konfirmasi',
      'ref': refId,
      'time': 'Baru saja',
    });
    DemoSession.moderationDonations.insert(0, {
      'id': refId,
      'donor': donorName,
      'program': 'Donasi RuangAksi',
      'method': donationType == 'goods'
          ? (deliveryMethod ?? 'Donasi Barang')
          : 'Transfer Manual',
      'amount': donationType == 'goods'
          ? (itemsSummary ?? 'Paket Barang')
          : 'Rp $amount',
      'status_transaksi': 'menunggu_konfirmasi',
    });

    final db = _db;
    final uid = _auth?.currentUser?.uid;
    if (db == null || uid == null) return;
    try {
      await db.collection('donations').doc(refId).set({
        'donation_id': refId,
        'action_id': actionId,
        'donor_uid': uid,
        'donor': donorName,
        'jenis': donationType == 'goods' ? 'barang' : 'dana',
        'nominal': amount,
        'detail_barang': itemsSummary,
        'metode_penyerahan_barang': deliveryMethod,
        'bukti_url': proofUrl,
        'is_anonymous': isAnonymous,
        'status_transaksi': 'menunggu_konfirmasi',
        'created_at': FieldValue.serverTimestamp(),
      });
    } catch (_) {}
  }

  static Future<void> registerVolunteer({
    String actionId = 'default_volunteer',
    required String division,
    required String whatsapp,
    required String motivation,
  }) async {
    final uid = _auth?.currentUser?.uid ?? 'local';
    final regId = '${actionId}_$uid';
    DemoSession.localRegistrations.insert(0, {
      'reg_id': regId,
      'action_id': actionId,
      'title': 'Kegiatan Volunteer',
      'division': division,
      'divisi_pilihan': division,
      'status': 'menunggu_konfirmasi',
      'status_pendaftaran': 'menunggu_konfirmasi',
    });

    final db = _db;
    if (db == null || _auth?.currentUser == null) return;
    try {
      await db.collection('volunteerRegistrations').doc(regId).set({
        'reg_id': regId,
        'action_id': actionId,
        'user_uid': uid,
        'no_wa': whatsapp,
        'divisi_pilihan': division,
        'motivasi_singkat': motivation,
        'status_pendaftaran': 'menunggu_konfirmasi',
        'created_at': FieldValue.serverTimestamp(),
      });
    } catch (_) {}
  }

  static Future<String?> fetchPrivateGroupLink(String actionId) async {
    final db = _db;
    if (db == null) return null;
    try {
      final doc = await db
          .collection('actions')
          .doc(actionId)
          .collection('private')
          .doc('group')
          .get();
      final link = doc.data()?['link_grup_wa']?.toString();
      if (link != null && link.isNotEmpty) return link;
    } catch (_) {}
    return null;
  }

  static Future<void> updateProfile({
    required String fullName,
    required String whatsapp,
    required String domicile,
    required String bio,
    Uint8List? avatarBytes,
  }) async {
    DemoSession.current = DemoAccount(
      name: fullName,
      email: DemoSession.current.email,
      phone: whatsapp,
      role: DemoSession.current.role,
      domicile: domicile,
      bio: bio,
    );
    if (avatarBytes != null) DemoSession.avatarBytes = avatarBytes;

    final db = _db;
    final uid = _auth?.currentUser?.uid;
    if (db == null || uid == null) return;
    try {
      await db.collection('users').doc(uid).set({
        'uid': uid,
        'nama': fullName,
        'no_wa': whatsapp,
        'domicile': domicile,
        'bio': bio,
        'updated_at': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {}
  }

  static Future<String?> signInWithGoogle() async {
    final auth = _auth;
    if (auth == null) return 'Firebase belum terinisialisasi.';
    try {
      UserCredential cred;
      if (kIsWeb) {
        cred = await auth.signInWithPopup(GoogleAuthProvider());
      } else {
        final googleUser = await GoogleSignIn().signIn();
        if (googleUser == null) return 'Login Google dibatalkan.';
        final googleAuth = await googleUser.authentication;
        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        cred = await auth.signInWithCredential(credential);
      }
      final user = cred.user;
      if (user != null) {
        final name = user.displayName ?? 'Pengguna RuangAksi';
        final email = user.email ?? '';
        String role = 'user';
        try {
          final doc = await _db?.collection('users').doc(user.uid).get();
          if (doc?.exists == true) {
            role = (doc?.data()?['role'] ?? 'user').toString();
          } else {
            await _db?.collection('users').doc(user.uid).set({
              'uid': user.uid,
              'nama': name,
              'email': email,
              'no_wa': user.phoneNumber ?? '-',
              'role': 'user',
              'created_at': FieldValue.serverTimestamp(),
            });
          }
        } catch (_) {}
        await _cacheRole(role);
        DemoSession.current = DemoAccount(
          name: name,
          email: email,
          phone: user.phoneNumber ?? '-',
          role: role,
        );
      }
      return null;
    } catch (e) {
      return 'Login Google gagal: $e';
    }
  }

  static Future<List<Map<String, dynamic>>> fetchDonations() async {
    final db = _db;
    final uid = _auth?.currentUser?.uid;
    if (db != null && uid != null) {
      try {
        final snap = await db
            .collection('donations')
            .where('donor_uid', isEqualTo: uid)
            .get();
        if (snap.docs.isNotEmpty) {
          return snap.docs.map((d) => d.data()).toList();
        }
      } catch (_) {}
    }
    return DemoSession.localDonations;
  }

  static Future<List<Map<String, dynamic>>> fetchVolunteerRegistrations() async {
    final db = _db;
    final uid = _auth?.currentUser?.uid;
    if (db != null && uid != null) {
      try {
        final snap = await db
            .collection('volunteerRegistrations')
            .where('user_uid', isEqualTo: uid)
            .get();
        if (snap.docs.isNotEmpty) {
          return snap.docs.map((d) => d.data()).toList();
        }
      } catch (_) {}
    }
    return DemoSession.localRegistrations;
  }

  static Future<void> submitCommunity({
    required String name,
    required String category,
    required String description,
    required String whatsappAdmin,
    required String address,
    required String bankName,
    required String bankAccount,
    required String bankOwner,
    String ocrName = '',
    bool ocrMatch = false,
  }) async {
    final komId = 'KOM-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    DemoSession.moderationCommunities.insert(0, {
      'id': komId,
      'community_id': komId,
      'name': name,
      'nama_komunitas': name,
      'loc': address,
      'pic': '${DemoSession.current.name} • Baru saja',
      'desc': description,
      'docs': ['KTP Ketua', 'Selfie KYC', 'Rekening $bankName'],
      'ocr_nama_terbaca': ocrName,
      'ocr_match': ocrMatch,
      'status_verifikasi': 'pending',
    });

    final db = _db;
    final uid = _auth?.currentUser?.uid;
    if (db == null || uid == null) return;
    try {
      await db.collection('communities').doc(komId).set({
        'community_id': komId,
        'owner_uid': uid,
        'nama_komunitas': name,
        'kategori': category,
        'deskripsi': description,
        'no_wa_komunitas': whatsappAdmin,
        'alamat_posko': address,
        'bank_atau_ewallet': bankName,
        'nomor_rekening': bankAccount,
        'nama_pemilik_rekening': bankOwner,
        'status_verifikasi': 'pending',
        'created_at': FieldValue.serverTimestamp(),
      });
      await db.collection('communities').doc(komId).collection('kyc').doc('data').set({
        'ocr_nama_terbaca': ocrName,
        'ocr_match': ocrMatch,
        'created_at': FieldValue.serverTimestamp(),
      });
    } catch (_) {}
  }

  static Future<void> submitCampaign({
    required String type,
    required String title,
    required String description,
    int targetAmount = 0,
    int targetVolunteers = 0,
    String location = 'Indonesia',
    String eventDate = 'Segera',
    String? groupWaLink,
  }) async {
    final aksId = 'AKS-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    final tipeAksi = type == 'donation' ? 'donasi' : 'volunteer';
    final sdg = type == 'donation' ? 'SDG 1' : 'SDG 12';
    final payload = {
      'id': aksId,
      'action_id': aksId,
      'type': type,
      'tipe_aksi': tipeAksi,
      'tag': type == 'donation' ? 'Kampanye Donasi' : 'Volunteer + Lapangan',
      'title': title,
      'judul': title,
      'judul_lower': title.toLowerCase(),
      'organizer': DemoSession.current.name,
      'nama_komunitas': DemoSession.current.name,
      'komunitas_terverifikasi': true,
      'sdg_tags': [sdg],
      'kategori_sdg': [sdg],
      'target_amount': targetAmount,
      'target_dana': targetAmount,
      'collected_amount': 0,
      'dana_terkumpul': 0,
      'target_volunteers': targetVolunteers,
      'kuota_maksimal': targetVolunteers,
      'registered_volunteers': 0,
      'jumlah_terdaftar': 0,
      'event_date': eventDate,
      'tanggal_kegiatan': eventDate,
      'location': location,
      'lokasi_kegiatan': location,
      'deskripsi': description,
      'note': description,
      'status': 'pending',
    };
    DemoSession.moderationActions.insert(0, payload);

    final db = _db;
    if (db == null) return;
    try {
      await db.collection('actions').doc(aksId).set({
        ...payload,
        'created_at': FieldValue.serverTimestamp(),
      });
      if (groupWaLink != null && groupWaLink.isNotEmpty) {
        await db
            .collection('actions')
            .doc(aksId)
            .collection('private')
            .doc('group')
            .set({'link_grup_wa': groupWaLink});
      }
    } catch (_) {}
  }

  static Future<void> submitTransparencyReport({
    String actionId = 'default_action',
    required String title,
    required String summary,
    required String reportDate,
  }) async {
    final db = _db;
    if (db == null) return;
    try {
      await db.collection('actionReports').add({
        'action_id': actionId,
        'judul_laporan': title,
        'deskripsi_hasil': summary,
        'tanggal_laporan': reportDate,
        'created_at': FieldValue.serverTimestamp(),
      });
    } catch (_) {}
  }

  static Future<void> updateStatus(String collection, String id, String status) async {
    final mappedCollection = collection == 'campaigns' ? 'actions' : collection;
    DemoSession.resolveModeration(collection, id, status);
    final db = _db;
    if (db == null) return;
    try {
      final field = mappedCollection == 'communities'
          ? 'status_verifikasi'
          : (mappedCollection == 'donations' ? 'status_transaksi' : 'status');
      await db.collection(mappedCollection).doc(id).update({field: status});
    } catch (_) {}
  }

  static Future<List<Map<String, dynamic>>> fetchModerationQueue(String collection) async {
    final db = _db;
    if (db != null) {
      try {
        final colName = collection == 'campaigns' ? 'actions' : collection;
        final field = colName == 'communities'
            ? 'status_verifikasi'
            : (colName == 'donations' ? 'status_transaksi' : 'status');
        final val = colName == 'donations' ? 'menunggu_konfirmasi' : 'pending';
        final snap = await db.collection(colName).where(field, isEqualTo: val).get();
        if (snap.docs.isNotEmpty) {
          return snap.docs.map((d) => d.data()).toList();
        }
      } catch (_) {}
    }
    if (collection == 'campaigns') return List.from(DemoSession.moderationActions);
    if (collection == 'donations') return List.from(DemoSession.moderationDonations);
    if (collection == 'communities') return List.from(DemoSession.moderationCommunities);
    return [];
  }

  static List<Map<String, dynamic>> get defaultCampaigns =>
      List<Map<String, dynamic>>.from(DemoSession.localCampaigns);

  static Future<List<Map<String, dynamic>>> fetchCampaigns() async {
    final db = _db;
    if (db != null) {
      try {
        final snap = await db
            .collection('actions')
            .where('status', isEqualTo: 'approved')
            .get();
        if (snap.docs.isNotEmpty) {
          return snap.docs.map((d) => d.data()).toList();
        }
      } catch (_) {}
    }
    return defaultCampaigns;
  }

  static const String _geminiApiKey =
      String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');

  static Future<String?> generateProposalDraft(String keywords) async {
    if (_geminiApiKey.isEmpty) return null;
    try {
      final prompt =
          'Buatkan 1 paragraf deskripsi proposal aksi sosial (3-4 kalimat, bahasa Indonesia persuasif dan jelas) berdasarkan kata kunci berikut:\n$keywords';
      final res = await http.post(
        Uri.parse(
            'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=$_geminiApiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': prompt}
              ]
            }
          ],
        }),
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final candidates = data['candidates'] as List?;
        final text = candidates?.first?['content']?['parts']?.first?['text'];
        if (text is String && text.trim().isNotEmpty) {
          return text.trim();
        }
      }
    } catch (_) {}
    return null;
  }
}
