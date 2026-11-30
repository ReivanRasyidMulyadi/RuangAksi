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

/// Layanan backend terpusat RuangAksi (Firebase Auth + Cloud Firestore).
class BackendService {
  static bool get _ready => Firebase.apps.isNotEmpty;
  static FirebaseAuth? get _auth => _ready ? FirebaseAuth.instance : null;
  static FirebaseFirestore? get _db =>
      _ready ? FirebaseFirestore.instance : null;
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();
  static const String _roleCacheKey = 'ruangaksi_cached_role';
  static const String _pinCacheKey = 'ruangaksi_security_pin';
  static const String _twoFaCacheKey = 'ruangaksi_security_2fa';

  static String formatNowLabel() {
    final now = DateTime.now();
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    return '${now.day} ${months[now.month - 1]} ${now.year} • $hh:$mm WIB';
  }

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

  static Future<void> _hydrateSessionFromUser(User user, {String? fallbackEmail}) async {
    String name = user.displayName ?? 'Pengguna RuangAksi';
    String phone = user.phoneNumber ?? '-';
    String role = await getCachedRole();
    String domicile = '';
    String address = '';
    String bio = '';
    String gender = '';
    List<String> interests = [];
    Uint8List? avatar;

    try {
      final doc = await _db?.collection('users').doc(user.uid).get();
      final data = doc?.data();
      if (data != null) {
        name = (data['nama'] ?? name).toString();
        phone = (data['no_wa'] ?? phone).toString();
        role = (data['role'] ?? role).toString();
        domicile = (data['domicile'] ?? domicile).toString();
        address = (data['address'] ?? address).toString();
        bio = (data['bio'] ?? bio).toString();
        gender = (data['gender'] ?? gender).toString();
        if (data['interests'] is List) {
          interests = (data['interests'] as List).map((e) => e.toString()).toList();
        }
        final b64 = data['avatar_base64']?.toString();
        if (b64 != null && b64.isNotEmpty) {
          avatar = base64Decode(b64);
        }
      }
    } catch (_) {}

    await _cacheRole(role);
    DemoSession.avatarBytes = avatar;
    DemoSession.current = DemoAccount(
      uid: user.uid,
      name: name,
      email: user.email ?? fallbackEmail ?? '',
      phone: phone,
      role: role,
      domicile: domicile,
      address: address,
      bio: bio,
      gender: gender,
      interests: interests,
    );

    await Future.wait([
      fetchUserCommunity(),
      fetchDonations(),
      fetchVolunteerRegistrations(),
    ]);
  }

  static Future<String?> restoreSessionRoute() async {
    final user = _auth?.currentUser;
    if (user == null) return null;
    await _hydrateSessionFromUser(user);
    final role = DemoSession.current.role;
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
        await _hydrateSessionFromUser(user, fallbackEmail: email.trim());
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
    if (trimmed.isEmpty || !trimmed.contains('@')) return false;
    final auth = _auth;
    if (auth == null) return false;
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
      if (!kIsWeb) {
        await GoogleSignIn().signOut();
      }
    } catch (_) {}
  }

  static Future<Map<String, dynamic>> getSecuritySettings() async {
    bool twoFa = false;
    bool hasPin = false;
    try {
      twoFa = (await _secureStorage.read(key: _twoFaCacheKey)) == 'true';
      hasPin = (await _secureStorage.read(key: _pinCacheKey) ?? '').length == 6;
    } catch (_) {}

    final uid = _auth?.currentUser?.uid;
    if (_db != null && uid != null) {
      try {
        final doc = await _db!.collection('users').doc(uid).get();
        final data = doc.data();
        if (data != null) {
          twoFa = data['two_factor_enabled'] == true || twoFa;
          hasPin = data['has_pin'] == true || hasPin;
        }
      } catch (_) {}
    }
    return {'twoFactor': twoFa, 'hasPin': hasPin};
  }

  static Future<void> saveSecuritySettings({
    String? pin,
    required bool twoFactor,
  }) async {
    try {
      if (pin != null && pin.length == 6) {
        await _secureStorage.write(key: _pinCacheKey, value: pin);
      }
      await _secureStorage.write(
        key: _twoFaCacheKey,
        value: twoFactor ? 'true' : 'false',
      );
    } catch (_) {}

    final uid = _auth?.currentUser?.uid;
    if (_db != null && uid != null) {
      try {
        await _db!.collection('users').doc(uid).set({
          'two_factor_enabled': twoFactor,
          if (pin != null && pin.length == 6) 'has_pin': true,
          'updated_at': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      } catch (_) {}
    }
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

  static Future<Map<String, dynamic>> submitDonation({
    required String donationType,
    String? actionId,
    String? campaignTitle,
    String? organizer,
    int amount = 0,
    String? deliveryMethod,
    String? itemsSummary,
    String? proofUrl,
    String? courierName,
    String? trackingNumber,
    String? note,
    bool isAnonymous = false,
  }) async {
    final active = DemoSession.activeCampaign;
    final resolvedActionId =
        actionId ?? (active?['action_id'] ?? active?['id'] ?? 'umum').toString();
    final resolvedTitle = campaignTitle ??
        (active?['title'] ?? active?['judul'] ?? 'Kampanye Donasi').toString();
    final resolvedOrg = organizer ??
        (active?['organizer'] ?? active?['nama_komunitas'] ?? '-').toString();

    final refId = 'DON-${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}';
    final donorName = isAnonymous ? 'Hamba Allah' : DemoSession.current.name;
    final nowLabel = formatNowLabel();

    final record = <String, dynamic>{
      'id': refId,
      'donation_id': refId,
      'action_id': resolvedActionId,
      'title': resolvedTitle,
      'judul_kampanye': resolvedTitle,
      'organizer': resolvedOrg,
      'donor_uid': _auth?.currentUser?.uid ?? '',
      'donor': donorName,
      'amount': amount,
      'nominal': amount,
      'donation_type': donationType,
      'jenis': donationType == 'goods' ? 'barang' : 'dana',
      'delivery_method': deliveryMethod,
      'metode_penyerahan_barang': deliveryMethod,
      'items_summary': itemsSummary,
      'detail_barang': itemsSummary,
      'courier': courierName,
      'resi': trackingNumber,
      'note': note,
      'bukti_url': proofUrl,
      'is_anonymous': isAnonymous,
      'status': 'menunggu_konfirmasi',
      'status_transaksi': 'menunggu_konfirmasi',
      'ref': refId,
      'time': nowLabel,
    };

    DemoSession.localDonations.insert(0, record);
    DemoSession.moderationDonations.insert(0, {
      'id': refId,
      'donation_id': refId,
      'action_id': resolvedActionId,
      'donor': donorName,
      'program': resolvedTitle,
      'organizer': resolvedOrg,
      'method': donationType == 'goods'
          ? (deliveryMethod ?? 'Donasi Barang')
          : 'Transfer Manual',
      'amount': donationType == 'goods'
          ? (itemsSummary ?? 'Paket Barang')
          : amount,
      'nominal': amount,
      'bukti_url': proofUrl,
      'time': nowLabel,
      'status_transaksi': 'menunggu_konfirmasi',
    });

    final db = _db;
    final uid = _auth?.currentUser?.uid;
    if (db != null && uid != null) {
      try {
        await db.collection('donations').doc(refId).set({
          ...record,
          'created_at': FieldValue.serverTimestamp(),
        });
      } catch (_) {}
    }
    return record;
  }

  static Future<Map<String, dynamic>> registerVolunteer({
    String? actionId,
    required String division,
    required String whatsapp,
    required String motivation,
  }) async {
    final active = DemoSession.activeCampaign;
    final resolvedActionId =
        actionId ?? (active?['action_id'] ?? active?['id'] ?? 'umum').toString();
    final resolvedTitle =
        (active?['title'] ?? active?['judul'] ?? 'Kegiatan Volunteer').toString();
    final resolvedOrg =
        (active?['organizer'] ?? active?['nama_komunitas'] ?? '-').toString();
    final resolvedLocation =
        (active?['location'] ?? active?['lokasi_kegiatan'] ?? '-').toString();
    final resolvedSchedule =
        (active?['event_date'] ?? active?['tanggal_kegiatan'] ?? '-').toString();

    final uid = _auth?.currentUser?.uid ?? 'local';
    final regId = '${resolvedActionId}_$uid';
    final nowLabel = formatNowLabel();

    final record = <String, dynamic>{
      'reg_id': regId,
      'action_id': resolvedActionId,
      'user_uid': uid,
      'volunteer_name': DemoSession.current.name,
      'no_wa': whatsapp.startsWith('+') ? whatsapp : '+62 $whatsapp',
      'title': resolvedTitle,
      'organizer': resolvedOrg,
      'location': resolvedLocation,
      'schedule': resolvedSchedule,
      'division': division,
      'divisi_pilihan': division,
      'motivasi_singkat': motivation,
      'status': 'menunggu_konfirmasi',
      'status_pendaftaran': 'menunggu_konfirmasi',
      'time': nowLabel,
    };

    DemoSession.localRegistrations.removeWhere((e) => e['reg_id'] == regId);
    DemoSession.localRegistrations.insert(0, record);

    final db = _db;
    if (db != null && _auth?.currentUser != null) {
      try {
        await db.collection('volunteerRegistrations').doc(regId).set({
          ...record,
          'created_at': FieldValue.serverTimestamp(),
        });
      } catch (_) {}
    }
    return record;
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
    required String address,
    required String bio,
    required String gender,
    required List<String> interests,
    Uint8List? avatarBytes,
  }) async {
    if (avatarBytes != null) DemoSession.avatarBytes = avatarBytes;
    final effectiveAvatar = avatarBytes ?? DemoSession.avatarBytes;

    DemoSession.current = DemoAccount(
      uid: DemoSession.current.uid,
      name: fullName,
      email: DemoSession.current.email,
      phone: whatsapp,
      role: DemoSession.current.role,
      domicile: domicile,
      address: address,
      bio: bio,
      gender: gender,
      interests: interests,
    );

    final db = _db;
    final user = _auth?.currentUser;
    if (user != null) {
      try {
        await user.updateDisplayName(fullName);
      } catch (_) {}
    }
    final uid = user?.uid;
    if (db == null || uid == null) return;
    try {
      final payload = <String, dynamic>{
        'uid': uid,
        'nama': fullName,
        'no_wa': whatsapp,
        'domicile': domicile,
        'address': address,
        'bio': bio,
        'gender': gender,
        'interests': interests,
        'updated_at': FieldValue.serverTimestamp(),
      };
      if (effectiveAvatar != null && effectiveAvatar.lengthInBytes <= 250 * 1024) {
        payload['avatar_base64'] = base64Encode(effectiveAvatar);
      }
      await db.collection('users').doc(uid).set(payload, SetOptions(merge: true));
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
        final doc = await _db?.collection('users').doc(user.uid).get();
        if (doc == null || !doc.exists) {
          await _db?.collection('users').doc(user.uid).set({
            'uid': user.uid,
            'nama': user.displayName ?? 'Pengguna RuangAksi',
            'email': user.email ?? '',
            'no_wa': user.phoneNumber ?? '-',
            'role': 'user',
            'created_at': FieldValue.serverTimestamp(),
          });
        }
        await _hydrateSessionFromUser(user);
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
        final list = snap.docs.map((d) => {...d.data(), 'id': d.id}).toList();
        DemoSession.localDonations
          ..clear()
          ..addAll(list);
        return list;
      } catch (_) {}
    }
    return List.from(DemoSession.localDonations);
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
        final list = snap.docs.map((d) => {...d.data(), 'id': d.id}).toList();
        DemoSession.localRegistrations
          ..clear()
          ..addAll(list);
        return list;
      } catch (_) {}
    }
    return List.from(DemoSession.localRegistrations);
  }

  static Future<Map<String, dynamic>?> fetchUserCommunity() async {
    final db = _db;
    final uid = _auth?.currentUser?.uid;
    if (db != null && uid != null) {
      try {
        final snap = await db
            .collection('communities')
            .where('owner_uid', isEqualTo: uid)
            .get();
        if (snap.docs.isNotEmpty) {
          final docs = snap.docs
              .map((d) => {...d.data(), 'id': d.id, 'community_id': d.id})
              .toList();
          DemoSession.myCommunity = docs.first;
          return DemoSession.myCommunity;
        }
      } catch (_) {}
    }
    return DemoSession.myCommunity;
  }

  static Future<Map<String, dynamic>> fetchCommunityStats() async {
    final db = _db;
    final uid = _auth?.currentUser?.uid;
    final community = DemoSession.myCommunity ?? await fetchUserCommunity();
    final commId = community?['community_id']?.toString();

    List<Map<String, dynamic>> actions = [];
    List<Map<String, dynamic>> donations = [];
    List<Map<String, dynamic>> volunteers = [];

    if (db != null && uid != null) {
      try {
        final actSnap = commId != null
            ? await db.collection('actions').where('community_id', isEqualTo: commId).get()
            : await db.collection('actions').where('owner_uid', isEqualTo: uid).get();
        actions = actSnap.docs.map((d) => {...d.data(), 'id': d.id}).toList();

        if (actions.isNotEmpty) {
          final actionIds = actions.map((a) => (a['action_id'] ?? a['id']).toString()).take(10).toList();
          final donSnap = await db.collection('donations').where('action_id', whereIn: actionIds).get();
          donations = donSnap.docs.map((d) => {...d.data(), 'id': d.id}).toList();

          final volSnap = await db.collection('volunteerRegistrations').where('action_id', whereIn: actionIds).get();
          volunteers = volSnap.docs.map((d) => {...d.data(), 'id': d.id}).toList();
        }
      } catch (_) {}
    }

    final totalFunds = actions.fold<int>(
      0,
      (sum, a) => sum + ((a['collected_amount'] ?? a['dana_terkumpul'] ?? 0) as num).toInt(),
    );
    final pendingGoods = donations.where((d) =>
        (d['jenis'] == 'barang' || d['donation_type'] == 'goods') &&
        (d['status_transaksi'] ?? d['status']) == 'menunggu_konfirmasi').length;
    final pendingVolunteers = volunteers.where((v) =>
        (v['status_pendaftaran'] ?? v['status']) == 'menunggu_konfirmasi').length;
    final acceptedVolunteers = volunteers.where((v) =>
        (v['status_pendaftaran'] ?? v['status']) == 'diterima').length;

    return {
      'community': community,
      'actions': actions,
      'donations': donations,
      'volunteers': volunteers,
      'totalFunds': totalFunds,
      'pendingGoods': pendingGoods,
      'pendingVolunteers': pendingVolunteers,
      'acceptedVolunteers': acceptedVolunteers,
    };
  }

  static Future<void> updateVolunteerStatus({
    required String regId,
    required String status,
    String? actionId,
    String? reason,
  }) async {
    final db = _db;
    if (db == null) return;
    try {
      await db.collection('volunteerRegistrations').doc(regId).update({
        'status_pendaftaran': status,
        'status': status,
        if (reason != null && reason.isNotEmpty) 'alasan_penolakan': reason,
        'updated_at': FieldValue.serverTimestamp(),
      });
      if (status == 'diterima' && actionId != null && actionId.isNotEmpty) {
        await db.collection('actions').doc(actionId).update({
          'registered_volunteers': FieldValue.increment(1),
          'jumlah_terdaftar': FieldValue.increment(1),
        });
      }
    } catch (_) {}
  }

  static Future<void> sendVolunteerBroadcast(String actionId, String message) async {
    final db = _db;
    if (db == null) return;
    try {
      await db.collection('actions').doc(actionId).collection('broadcasts').add({
        'message': message,
        'sender_uid': _auth?.currentUser?.uid ?? '',
        'created_at': FieldValue.serverTimestamp(),
      });
    } catch (_) {}
  }

  static Future<List<Map<String, dynamic>>> fetchActionDonors(String actionId) async {
    final db = _db;
    if (db == null || actionId.isEmpty) return [];
    try {
      final snap = await db
          .collection('donations')
          .where('action_id', isEqualTo: actionId)
          .get();
      return snap.docs.map((d) => {...d.data(), 'id': d.id}).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<List<Map<String, dynamic>>> fetchActionReports(String actionId) async {
    final db = _db;
    if (db == null || actionId.isEmpty) return [];
    try {
      final snap = await db
          .collection('actionReports')
          .where('action_id', isEqualTo: actionId)
          .get();
      return snap.docs.map((d) => {...d.data(), 'id': d.id}).toList();
    } catch (_) {
      return [];
    }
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
    final uid = _auth?.currentUser?.uid ?? '';
    final payload = <String, dynamic>{
      'id': komId,
      'community_id': komId,
      'owner_uid': uid,
      'name': name,
      'nama_komunitas': name,
      'kategori': category,
      'loc': address,
      'alamat_posko': address,
      'pic': '${DemoSession.current.name} • ${formatNowLabel()}',
      'pic_name': DemoSession.current.name,
      'no_wa_komunitas': whatsappAdmin,
      'desc': description,
      'deskripsi': description,
      'bank_atau_ewallet': bankName,
      'nomor_rekening': bankAccount,
      'nama_pemilik_rekening': bankOwner,
      'docs': ['KTP Ketua', 'Selfie KYC', 'Rekening $bankName'],
      'ocr_nama_terbaca': ocrName,
      'ocr_match': ocrMatch,
      'status_verifikasi': 'pending',
    };
    DemoSession.myCommunity = payload;
    DemoSession.moderationCommunities.insert(0, payload);

    final db = _db;
    if (db == null || uid.isEmpty) return;
    try {
      await db.collection('communities').doc(komId).set({
        ...payload,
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
    String location = '-',
    String eventDate = 'Segera',
    List<String>? sdgTags,
    String? groupWaLink,
  }) async {
    final aksId = 'AKS-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    final tipeAksi = type == 'donation' ? 'donasi' : 'volunteer';
    final resolvedSdg = (sdgTags != null && sdgTags.isNotEmpty)
        ? sdgTags
        : [type == 'donation' ? 'SDG 1' : 'SDG 12'];
    final comm = DemoSession.myCommunity;
    final orgName = (comm?['nama_komunitas'] ?? DemoSession.current.name).toString();
    final commId = (comm?['community_id'] ?? '').toString();
    final uid = _auth?.currentUser?.uid ?? '';

    final payload = <String, dynamic>{
      'id': aksId,
      'action_id': aksId,
      'owner_uid': uid,
      'community_id': commId,
      'type': type,
      'tipe_aksi': tipeAksi,
      'tag': type == 'donation' ? 'Kampanye Donasi' : 'Volunteer + Lapangan',
      'title': title,
      'judul': title,
      'judul_lower': title.toLowerCase(),
      'organizer': orgName,
      'nama_komunitas': orgName,
      'pic_name': DemoSession.current.name,
      'pic_phone': DemoSession.current.phone,
      'bank_info': comm != null
          ? '${comm['bank_atau_ewallet'] ?? ''} ${comm['nomor_rekening'] ?? ''} • a.n. ${comm['nama_pemilik_rekening'] ?? ''}'
          : '',
      'komunitas_terverifikasi': comm?['status_verifikasi'] == 'verified',
      'sdg_tags': resolvedSdg,
      'kategori_sdg': resolvedSdg,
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
    String? actionId,
    required String title,
    required String summary,
    required String reportDate,
    int photoCount = 0,
  }) async {
    final resolvedActionId = actionId ??
        (DemoSession.activeCampaign?['action_id'] ??
                DemoSession.activeCampaign?['id'] ??
                '')
            .toString();
    DemoSession.lastReport
      ..clear()
      ..addAll({
        'action_id': resolvedActionId,
        'judul_laporan': title,
        'deskripsi_hasil': summary,
        'tanggal_laporan': reportDate,
        'photo_count': photoCount,
      });

    final db = _db;
    if (db == null) return;
    try {
      await db.collection('actionReports').add({
        'action_id': resolvedActionId,
        'judul_laporan': title,
        'deskripsi_hasil': summary,
        'tanggal_laporan': reportDate,
        'photo_count': photoCount,
        'created_at': FieldValue.serverTimestamp(),
      });
    } catch (_) {}
  }

  static Future<void> updateStatus(
    String collection,
    String id,
    String status, {
    String? note,
    String? actionId,
    int? donationAmount,
  }) async {
    final mappedCollection = collection == 'campaigns' ? 'actions' : collection;
    DemoSession.resolveModeration(collection, id, status);
    final db = _db;
    if (db == null || id.isEmpty) return;
    try {
      final field = mappedCollection == 'communities'
          ? 'status_verifikasi'
          : (mappedCollection == 'donations' ? 'status_transaksi' : 'status');
      final updates = <String, dynamic>{
        field: status,
        'updated_at': FieldValue.serverTimestamp(),
      };
      if (mappedCollection == 'donations') updates['status'] = status;
      if (note != null && note.isNotEmpty) {
        updates['catatan_revisi'] = note;
      }
      await db.collection(mappedCollection).doc(id).update(updates);

      if (mappedCollection == 'donations' &&
          status == 'verified' &&
          actionId != null &&
          actionId.isNotEmpty &&
          donationAmount != null &&
          donationAmount > 0) {
        await db.collection('actions').doc(actionId).update({
          'collected_amount': FieldValue.increment(donationAmount),
          'dana_terkumpul': FieldValue.increment(donationAmount),
        });
      }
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
        final list = snap.docs.map((d) => {...d.data(), 'id': d.id}).toList();
        if (colName == 'actions') {
          DemoSession.moderationActions
            ..clear()
            ..addAll(list);
        } else if (colName == 'donations') {
          DemoSession.moderationDonations
            ..clear()
            ..addAll(list);
        } else if (colName == 'communities') {
          DemoSession.moderationCommunities
            ..clear()
            ..addAll(list);
        }
        return list;
      } catch (_) {}
    }
    if (collection == 'campaigns' || collection == 'actions') {
      return List.from(DemoSession.moderationActions);
    }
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
        final list = snap.docs.map((d) => {...d.data(), 'id': d.id}).toList();
        DemoSession.localCampaigns
          ..clear()
          ..addAll(list);
        return list;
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
