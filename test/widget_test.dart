import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ruangaksi/main.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Splash -> Onboarding -> Login flow renders cleanly',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('RuangAksi'), findsOneWidget);
    expect(find.text('GOTONG ROYONG DIGITAL'), findsOneWidget);

    // Advance splash timer (2s) to Onboarding Slide 1
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Berbagi Kebaikan Lebih Mudah'), findsOneWidget);

    // Slide 1 -> Slide 2
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
    expect(find.text('Jadi Relawan Tanpa Ribet'), findsOneWidget);

    // Slide 2 -> Slide 3
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
    expect(find.text('Aman, Terverifikasi, & Transparan'), findsOneWidget);

    // Slide 3 -> Masuk Akun
    await tester.tap(find.text('Mulai'));
    await tester.pumpAndSettle();
    expect(find.text('Lanjutkan dengan Google'), findsOneWidget);
  });

  testWidgets('Beranda -> Detail Kampanye Donasi navigation works',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump(const Duration(seconds: 2));
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.pushReplacementNamed('/beranda');
    await tester.pumpAndSettle();

    expect(find.text('Halo, Nadya 👋'), findsOneWidget);
    expect(find.text('Aksi Donasi Mendesak'), findsOneWidget);

    await tester.tap(
        find.text('Bantu Paket Sembako Keluarga Prasejahtera Pesisir'));
    await tester.pumpAndSettle();
    expect(find.text('Campaign Detail'), findsOneWidget);
    expect(find.text('Donasi Sekarang'), findsOneWidget);
  });

  testWidgets('Profil -> Kelola Komunitas navigation works',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump(const Duration(seconds: 2));
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.pushReplacementNamed('/profil-komunitas-terverifikasi');
    await tester.pumpAndSettle();

    expect(find.text('Nadya Putri (Demo)'), findsOneWidget);
    expect(find.text('Komunitas Hijau Lestari'), findsOneWidget);

    await tester.ensureVisible(find.text('Kelola Komunitas Saya →'));
    await tester.tap(find.text('Kelola Komunitas Saya →'));
    await tester.pumpAndSettle();
    expect(find.text('Operasional Komunitas'), findsOneWidget);
  });

  testWidgets('Demo account login works for User and Moderator',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump(const Duration(seconds: 2));
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.pushReplacementNamed('/autentikasi-masuk-akun');
    await tester.pumpAndSettle();

    expect(find.text('Akun Demo Siap Pakai'), findsOneWidget);
    await tester.ensureVisible(find.text('Masuk User Demo'));
    await tester.tap(find.text('Masuk User Demo'));
    await tester.pumpAndSettle();
    expect(find.text('Halo, Nadya 👋'), findsOneWidget);
  });

  testWidgets('Dashboard Moderasi & Unggah Laporan routes render cleanly',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump(const Duration(seconds: 2));
    final nav = tester.state<NavigatorState>(find.byType(Navigator));

    nav.pushReplacementNamed('/dashboard-moderasi-tab-aksi');
    await tester.pumpAndSettle();
    expect(find.text('Antrean Moderasi Aksi'), findsOneWidget);

    nav.pushReplacementNamed('/validasi-bukti-transfer');
    await tester.pumpAndSettle();
    expect(find.text('Validasi Bukti Transfer'), findsOneWidget);

    nav.pushReplacementNamed('/unggah-laporan-transparansi');
    await tester.pumpAndSettle();
    expect(find.text('Unggah Laporan Transparansi'), findsOneWidget);
  });

  testWidgets('Beranda interactive search & empty state reset works',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump(const Duration(seconds: 2));
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.pushReplacementNamed('/beranda');
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'xyz_tidak_ada');
    await tester.pumpAndSettle();
    expect(find.text('Belum ada aksi yang sesuai'), findsOneWidget);

    await tester.tap(find.text('Reset Filter'));
    await tester.pumpAndSettle();
    expect(find.text('Aksi Donasi Mendesak'), findsOneWidget);
  });

  testWidgets('Form validation blocks invalid submission',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump(const Duration(seconds: 2));
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.pushReplacementNamed('/autentikasi-masuk-akun');
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'bukan-email');
    await tester.tap(find.byType(ElevatedButton).first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Format email tidak valid'), findsOneWidget);
    expect(find.text('Aksi Donasi Mendesak'), findsNothing);
  });
}
