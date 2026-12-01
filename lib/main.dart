import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'widgets/ruang_aksi_components.dart';
import 'screens/splashscreenscreen.dart';
import 'screens/onboardingslide1screen.dart';
import 'screens/onboardingslide2screen.dart';
import 'screens/onboardingslide3screen.dart';
import 'screens/login_screen.dart';
import 'screens/autentikasidaftarakunscreen.dart';
import 'screens/berandascreen.dart';
import 'screens/detailkampanyedonasiscreen.dart';
import 'screens/donasidananominalpembayaranscreen.dart';
import 'screens/donasibaranglayakpakaiscreen.dart';
import 'screens/donasibarangkurirmandiriscreen.dart';
import 'screens/donasibarangcomunitypickupscreen.dart';
import 'screens/konfirmasidonasibarangscreen.dart';
import 'screens/detailkegiatanvolunteerscreen.dart';
import 'screens/daftarrelawanscreen.dart';
import 'screens/konfirmasipendaftaranrelawanscreen.dart';
import 'screens/aksisayatabdonasiscreen.dart';
import 'screens/aksisayatabvolunteerscreen.dart';
import 'screens/profilscreen.dart';
import 'screens/editprofillengkapscreen.dart';
import 'screens/profilsetelahdisimpanscreen.dart';
import 'screens/profilkomunitasterverifikasiscreen.dart';
import 'screens/daftarkankomunitaslangkah1profilscreen.dart';
import 'screens/daftarkankomunitaslangkah2rekeningscreen.dart';
import 'screens/daftarkankomunitaslangkah3verifikasiidentitasscreen.dart';
import 'screens/daftarkankomunitaslangkah4tinjaudanpengajuanscreen.dart';
import 'screens/kelolakomunitassayatampilanrapiscreen.dart';
import 'screens/buatpengajuanaksikegiatanvolunteerscreen.dart';
import 'screens/buatpengajuanaksikampanyedonasiscreen.dart';
import 'screens/buatpengajuanaksimodalasistensigeminiaiscreen.dart';
import 'screens/kelolakontribusitabdonasibarangscreen.dart';
import 'screens/kelolakontribusitabpendaftarrelawanscreen.dart';
import 'screens/kelolakontribusikonfirmasipenerimaanrelawanscreen.dart';
import 'screens/kelolakontribusidialogpenolakanrelawanscreen.dart';
import 'screens/unggahlaporantransparansiscreen.dart';
import 'screens/laporantransparansiterbitscreen.dart';
import 'screens/dashboardmoderasitabaksiscreen.dart';
import 'screens/dashboardmoderasitabkomunitasscreen.dart';
import 'screens/dashboardmoderasitabdonasidanascreen.dart';
import 'screens/tinjaupengajuanaksiscreen.dart';
import 'screens/tinjaupengajuanaksimodalkonfirmasipersetujuanscreen.dart';
import 'screens/tinjaukomunitasverifikasikycscreen.dart';
import 'screens/tinjaukomunitasmodalcatatanrevisiscreen.dart';
import 'screens/validasibuktitransferscreen.dart';
import 'screens/verification_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: kIsWeb ? DefaultFirebaseOptions.web : null,
    );
  } catch (_) {}
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appRoutes = <String, WidgetBuilder>{
      '/splash-screen': (_) => const SplashScreenScreen(),
      '/onboarding-slide1': (_) => const OnboardingSlide1Screen(),
      '/onboarding-slide2': (_) => const OnboardingSlide2Screen(),
      '/onboarding-slide3': (_) => const OnboardingSlide3Screen(),
      '/autentikasi-masuk-akun': (_) => const LoginScreen(),
      '/autentikasi-daftar-akun': (_) => const AutentikasiDaftarAkunScreen(),
      '/beranda': (_) => const BerandaScreen(),
      '/detail-kampanye-donasi': (_) => const DetailKampanyeDonasiScreen(),
      '/donasi-dana-nominal-pembayaran': (_) => const DonasiDanaNominalPembayaranScreen(),
      '/donasi-barang-layak-pakai': (_) => const DonasiBarangLayakPakaiScreen(),
      '/donasi-barang-kurir-mandiri': (_) => const DonasiBarangKurirMandiriScreen(),
      '/donasi-barang-comunity-pick-up': (_) => const DonasiBarangComunityPickUpScreen(),
      '/konfirmasi-donasi-barang': (_) => const KonfirmasiDonasiBarangScreen(),
      '/detail-kegiatan-volunteer': (_) => const DetailKegiatanVolunteerScreen(),
      '/daftar-relawan': (_) => const DaftarRelawanScreen(),
      '/konfirmasi-pendaftaran-relawan': (_) => const KonfirmasiPendaftaranRelawanScreen(),
      '/aksi-saya-tab-donasi': (_) => const AksiSayaTabDonasiScreen(),
      '/aksi-saya-tab-volunteer': (_) => const AksiSayaTabVolunteerScreen(),
      '/profil': (_) => const ProfilScreen(),
      '/edit-profil-lengkap': (_) => const EditProfilLengkapScreen(),
      '/profil-setelah-disimpan': (_) => const ProfilSetelahDisimpanScreen(),
      '/profil-komunitas-terverifikasi': (_) => const ProfilKomunitasTerverifikasiScreen(),
      '/daftarkan-komunitas-langkah1-profil': (_) => const DaftarkanKomunitasLangkah1ProfilScreen(),
      '/daftarkan-komunitas-langkah2-rekening': (_) => const DaftarkanKomunitasLangkah2RekeningScreen(),
      '/daftarkan-komunitas-langkah3-verifikasi-identitas': (_) => const DaftarkanKomunitasLangkah3VerifikasiIdentitasScreen(),
      '/daftarkan-komunitas-langkah4-tinjau-dan-pengajuan': (_) => const DaftarkanKomunitasLangkah4TinjauDanPengajuanScreen(),
      '/kelola-komunitas-saya-tampilan-rapi': (_) => const KelolaKomunitasSayaTampilanRapiScreen(),
      '/buat-pengajuan-aksi-kegiatan-volunteer': (_) => const BuatPengajuanAksiKegiatanVolunteerScreen(),
      '/buat-pengajuan-aksi-kampanye-donasi': (_) => const BuatPengajuanAksiKampanyeDonasiScreen(),
      '/buat-pengajuan-aksi-modal-asistensi-gemini-ai': (_) => const BuatPengajuanAksiModalAsistensiGeminiAiScreen(),
      '/kelola-kontribusi-tab-donasi-barang': (_) => const KelolaKontribusiTabDonasiBarangScreen(),
      '/kelola-kontribusi-tab-pendaftar-relawan': (_) => const KelolaKontribusiTabPendaftarRelawanScreen(),
      '/kelola-kontribusi-konfirmasi-penerimaan-relawan': (_) => const KelolaKontribusiKonfirmasiPenerimaanRelawanScreen(),
      '/kelola-kontribusi-dialog-penolakan-relawan': (_) => const KelolaKontribusiDialogPenolakanRelawanScreen(),
      '/unggah-laporan-transparansi': (_) => const UnggahLaporanTransparansiScreen(),
      '/laporan-transparansi-terbit': (_) => const LaporanTransparansiTerbitScreen(),
      '/dashboard-moderasi-tab-aksi': (_) => const DashboardModerasiTabAksiScreen(),
      '/dashboard-moderasi-tab-komunitas': (_) => const DashboardModerasiTabKomunitasScreen(),
      '/dashboard-moderasi-tab-donasi-dana': (_) => const DashboardModerasiTabDonasiDanaScreen(),
      '/tinjau-pengajuan-aksi': (_) => const TinjauPengajuanAksiScreen(),
      '/tinjau-pengajuan-aksi-modal-konfirmasi-persetujuan': (_) => const TinjauPengajuanAksiModalKonfirmasiPersetujuanScreen(),
      '/tinjau-komunitas-verifikasi-kyc': (_) => const TinjauKomunitasVerifikasiKycScreen(),
      '/tinjau-komunitas-modal-catatan-revisi': (_) => const TinjauKomunitasModalCatatanRevisiScreen(),
      '/validasi-bukti-transfer': (_) => const ValidasiBuktiTransferScreen(),
      '/login': (_) => const LoginScreen(),
      '/verify': (_) => const VerificationScreen(),
    };
    registerTabRoutes(appRoutes);

    return MaterialApp(
      title: 'RuangAksi',
      debugShowCheckedModeBanner: false,
      navigatorObservers: [appRouteObserver],
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF006A3C)),
        useMaterial3: true,
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: _SmoothSlideFadeBuilder(),
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
            TargetPlatform.windows: _SmoothSlideFadeBuilder(),
          },
        ),
      ),
      initialRoute: '/splash-screen',
      routes: appRoutes,
    );
  }
}

class _SmoothSlideFadeBuilder extends PageTransitionsBuilder {
  const _SmoothSlideFadeBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0.06, 0),
        end: Offset.zero,
      ).animate(curved),
      child: FadeTransition(
        opacity: curved,
        child: child,
      ),
    );
  }
}
