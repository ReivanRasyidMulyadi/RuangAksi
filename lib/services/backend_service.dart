import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'demo_session.dart';

/// Layanan backend terpusat RuangAksi menggunakan Firebase Auth & Cloud Firestore
/// dengan fallback ke DemoSession untuk mode demo/offline/unit test.
class BackendService {
  static bool get _ready => Firebase.apps.isNotEmpty;
  static FirebaseAuth? get _auth => _ready ? FirebaseAuth.instance : null;
  static FirebaseFirestore? get _db =>
      _ready ? FirebaseFirestore.instance : null;

  static Future<bool> signIn(String email, String password) async {
    final normalized = email.trim().toLowerCase();
    if (DemoSession.login(normalized, password)) {
      return true;
    }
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
        String bio = 'Relawan & Donatur RuangAksi';
        try {
          final doc = await _db?.collection('profiles').doc(user.uid).get();
          final data = doc?.data();
          if (data != null) {
            name = (data['full_name'] ?? name).toString();
            phone = (data['whatsapp'] ?? phone).toString();
            role = (data['role'] ?? role).toString();
            domicile = (data['domicile'] ?? domicile).toString();
            bio = (data['bio'] ?? bio).toString();
          }
        } catch (_) {}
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
        await _db?.collection('profiles').doc(user.uid).set({
          'full_name': fullName.trim(),
          'email': email.trim(),
          'whatsapp': whatsapp.trim(),
          'role': 'user',
          'domicile': 'Indonesia',
          'bio': 'Relawan & Donatur RuangAksi',
          'created_at': FieldValue.serverTimestamp(),
        });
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
      await _auth?.signOut();
    } catch (_) {}
  }

  /// Tanpa Firebase Storage (Spark Plan), gambar disimpan sebagai data Base64 ringan
  /// atau referensi nama file jika ukurannya melebihi batas dokumen Firestore.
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
    int amount = 0,
    String? deliveryMethod,
    String? itemsSummary,
    String? proofUrl,
    bool isAnonymous = false,
  }) async {
    final refId = 'RA-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
    final donorName = isAnonymous ? 'Hamba Allah' : DemoSession.current.name;
    DemoSession.localDonations.insert(0, {
      'id': refId,
      'title': 'Bantu Paket Sembako Keluarga Prasejahtera Pesisir',
      'organizer': 'Yayasan Lentera Asa',
      'amount': amount,
      'donation_type': donationType,
      'delivery_method': deliveryMethod,
      'items_summary': itemsSummary,
      'status': 'pending',
      'ref': refId,
      'time': 'Baru saja',
    });
    DemoSession.moderationDonations.insert(0, {
      'id': refId,
      'donor': donorName,
      'program': 'Bantu Paket Sembako Keluarga Prasejahtera Pesisir',
      'method': donationType == 'goods'
          ? (deliveryMethod ?? 'Donasi Barang')
          : 'Transfer Manual',
      'amount': donationType == 'goods'
          ? (itemsSummary ?? 'Paket Barang')
          : 'Rp $amount',
      'status': 'pending',
    });

    final db = _db;
    final uid = _auth?.currentUser?.uid;
    if (db == null || uid == null) return;
    try {
      await db.collection('donations').doc(refId).set({
        'id': refId,
        'donor_id': uid,
        'donor': donorName,
        'title': 'Bantu Paket Sembako Keluarga Prasejahtera Pesisir',
        'program': 'Bantu Paket Sembako Keluarga Prasejahtera Pesisir',
        'organizer': 'Yayasan Lentera Asa',
        'donation_type': donationType,
        'amount': amount,
        'delivery_method': deliveryMethod,
        'items_summary': itemsSummary,
        'proof_url': proofUrl,
        'is_anonymous': isAnonymous,
        'status': 'pending',
        'ref': refId,
        'created_at': FieldValue.serverTimestamp(),
      });
    } catch (_) {}
  }

  static Future<void> registerVolunteer({
    required String division,
    required String whatsapp,
    required String motivation,
  }) async {
    DemoSession.localRegistrations.insert(0, {
      'title': 'Aksi Tanam 1.000 Mangrove & Bersih Pantai Muara',
      'organizer': 'Komunitas Hijau Lestari',
      'division': division,
      'schedule': 'Minggu, 18 Mei 2025 • 07.30 - 13.00 WIB',
      'location': 'Kawasan Ekowisata Mangrove PIK, Jakarta Utara',
      'status': 'pending',
    });

    final db = _db;
    final uid = _auth?.currentUser?.uid;
    if (db == null || uid == null) return;
    try {
      await db.collection('volunteer_registrations').add({
        'user_id': uid,
        'title': 'Aksi Tanam 1.000 Mangrove & Bersih Pantai Muara',
        'organizer': 'Komunitas Hijau Lestari',
        'division': division,
        'whatsapp': whatsapp,
        'motivation': motivation,
        'schedule': 'Minggu, 18 Mei 2025 • 07.30 - 13.00 WIB',
        'location': 'Kawasan Ekowisata Mangrove PIK, Jakarta Utara',
        'status': 'pending',
        'created_at': FieldValue.serverTimestamp(),
      });
    } catch (_) {}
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
      await db.collection('profiles').doc(uid).set({
        'full_name': fullName,
        'email': DemoSession.current.email,
        'whatsapp': whatsapp,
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
        await _db?.collection('profiles').doc(user.uid).set({
          'full_name': name,
          'email': email,
          'role': 'user',
          'updated_at': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        DemoSession.current = DemoAccount(
          name: name,
          email: email,
          phone: user.phoneNumber ?? '-',
          role: 'user',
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
            .where('donor_id', isEqualTo: uid)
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
            .collection('volunteer_registrations')
            .where('user_id', isEqualTo: uid)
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
  }) async {
    final komId = 'KOM-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
    DemoSession.moderationCommunities.insert(0, {
      'id': komId,
      'name': name,
      'loc': address,
      'pic': '${DemoSession.current.name} • Baru saja',
      'desc': description,
      'docs': ['KTP Ketua', 'Selfie KYC', 'Rekening $bankName'],
      'status': 'pending',
    });

    final db = _db;
    final uid = _auth?.currentUser?.uid;
    if (db == null || uid == null) return;
    try {
      await db.collection('communities').doc(komId).set({
        'id': komId,
        'owner_id': uid,
        'name': name,
        'category': category,
        'description': description,
        'desc': description,
        'whatsapp_admin': whatsappAdmin,
        'address': address,
        'loc': address,
        'bank_name': bankName,
        'bank_account': bankAccount,
        'bank_owner': bankOwner,
        'status': 'pending',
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
  }) async {
    final aksId = 'AKS-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
    final payload = {
      'id': aksId,
      'type': type,
      'tag': type == 'donation' ? 'Kampanye Donasi' : 'Volunteer + Lapangan',
      'title': title,
      'organizer': DemoSession.current.name,
      'meta': type == 'donation'
          ? 'Target: Rp $targetAmount • $location'
          : 'Target: $targetVolunteers relawan • $location',
      'note': description,
      'description': description,
      'sdg_tags': [type == 'donation' ? 'SDG 1' : 'SDG 13'],
      'target_amount': targetAmount,
      'collected_amount': 0,
      'target_volunteers': targetVolunteers,
      'registered_volunteers': 0,
      'event_date': eventDate,
      'location': location,
      'status': 'pending',
    };
    DemoSession.moderationActions.insert(0, payload);

    final db = _db;
    if (db == null) return;
    try {
      await db.collection('campaigns').doc(aksId).set({
        ...payload,
        'created_at': FieldValue.serverTimestamp(),
      });
    } catch (_) {}
  }

  static Future<void> submitTransparencyReport({
    required String title,
    required String summary,
    required String reportDate,
  }) async {
    final db = _db;
    if (db == null) return;
    try {
      await db.collection('transparency_reports').add({
        'title': title,
        'summary': summary,
        'report_date': reportDate,
        'created_at': FieldValue.serverTimestamp(),
      });
    } catch (_) {}
  }

  static Future<void> updateStatus(String collection, String id, String status) async {
    DemoSession.resolveModeration(collection, id, status);
    final db = _db;
    if (db == null) return;
    try {
      await db.collection(collection).doc(id).update({'status': status});
    } catch (_) {}
  }

  static Future<List<Map<String, dynamic>>> fetchModerationQueue(String collection) async {
    final db = _db;
    if (db != null) {
      try {
        final snap = await db
            .collection(collection)
            .where('status', isEqualTo: 'pending')
            .get();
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
            .collection('campaigns')
            .where('status', isEqualTo: 'active')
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
