/// <code-connect file="Figma" node-id="2601-294" />
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import '../design_tokens.dart';
import '../services/demo_session.dart';
import '../services/backend_service.dart';
import '../widgets/ruang_aksi_components.dart';
import 'autentikasidaftarakunscreen.dart';

class LoginScreen extends StatefulWidget {
  final bool initialRegister;

  const LoginScreen({Key? key, this.initialRegister = false}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  late bool _isRegister = widget.initialRegister;
  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _login() async {
    if (!FormValidator.validate(context, [
      FormValidator.email(_emailController.text),
      FormValidator.requiredText(_passwordController.text, 'Kata sandi', minLength: 6),
    ])) {
      return;
    }
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    final ok = await BackendService.signIn(
      _emailController.text,
      _passwordController.text,
    );
    if (!mounted) return;
    if (!ok) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Email atau kata sandi salah (Demo: demo@ruangaksi.id / demo1234)';
      });
      return;
    }
    setState(() => _isLoading = false);
    final targetRoute = DemoSession.current.role == 'moderator'
        ? '/dashboard-moderasi-tab-aksi'
        : '/beranda';
    Navigator.of(context).pushReplacementNamed(targetRoute);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  TextStyle _font(double size, FontWeight weight, Color color, {double? letterSpacing, double? height}) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignTokens.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 40),
          child: Column(
            children: [
              _buildBrandHeader(),
              const SizedBox(height: 24),
              _buildSegmentedControl(),
              const SizedBox(height: 16),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: child,
                ),
                child: _isRegister
                    ? RegisterFormCard(
                        key: const ValueKey('register_card'),
                        onSwitchToLogin: () => setState(() => _isRegister = false),
                      )
                    : KeyedSubtree(
                        key: const ValueKey('login_card'),
                        child: _buildAuthCard(),
                      ),
              ),
              const SizedBox(height: 24),
              _buildTrustFooter(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBrandHeader() {
    return Column(
      children: [
        const SizedBox(height: 8),
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(color: Color(0x0D000000), blurRadius: 1, offset: Offset(0, 1)),
            ],
          ),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset('assets/images/logo_ruangaksi.png', fit: BoxFit.cover),
                ),
              ),
              Positioned(
                right: -4,
                bottom: -4,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: const BoxDecoration(
                    color: DesignTokens.primaryDark,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: SvgPicture.asset('assets/icons/check_badge.svg', width: 10, height: 10),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text('RuangAksi', style: _font(17, FontWeight.w700, DesignTokens.textPrimary, letterSpacing: -0.425)),
        const SizedBox(height: 4),
        Text('Aksi sosial yang transparan & terpercaya',
            style: _font(12, FontWeight.w400, DesignTokens.textSecondary)),
      ],
    );
  }

  Widget _buildSegmentedControl() {
    return Container(
      height: 52,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: DesignTokens.inputBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            alignment: _isRegister ? Alignment.centerRight : Alignment.centerLeft,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  color: DesignTokens.primary,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: const [
                    BoxShadow(color: Color(0x0D000000), blurRadius: 1, offset: Offset(0, 1)),
                  ],
                ),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _isRegister = false),
                  child: SizedBox(
                    height: 44,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          'assets/icons/login_tab.svg',
                          width: 13.5,
                          height: 13.5,
                          colorFilter: ColorFilter.mode(
                            _isRegister ? DesignTokens.textSecondary : Colors.white,
                            BlendMode.srcIn,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Masuk',
                          style: _font(
                            13,
                            FontWeight.w600,
                            _isRegister ? DesignTokens.textSecondary : Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _isRegister = true),
                  child: SizedBox(
                    height: 44,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          'assets/icons/register_tab.svg',
                          width: 16.5,
                          height: 12,
                          colorFilter: ColorFilter.mode(
                            _isRegister ? Colors.white : DesignTokens.textSecondary,
                            BlendMode.srcIn,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Daftar',
                          style: _font(
                            13,
                            FontWeight.w600,
                            _isRegister ? Colors.white : DesignTokens.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAuthCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Color(0x0D000000), blurRadius: 1, offset: Offset(0, 1)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildEmailField(),
          const SizedBox(height: 16),
          _buildPasswordField(),
          const SizedBox(height: 4),
          _buildForgotPassword(),
          const SizedBox(height: 8),
          _buildLoginButton(),
          const SizedBox(height: 8),
          _buildDivider(),
          const SizedBox(height: 8),
          _buildGoogleButton(),
        ],
      ),
    );
  }

  Widget _buildEmailField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Email', style: _font(13, FontWeight.w600, DesignTokens.textPrimary)),
            Text('Akun Terdaftar', style: _font(11, FontWeight.w500, DesignTokens.textSecondary)),
          ],
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 48,
          child: TextField(
            controller: _emailController,
            style: _font(14, FontWeight.w600, DesignTokens.textPrimary),
            decoration: InputDecoration(
              hintText: 'contoh@email.com',
              hintStyle: _font(13.5, FontWeight.w400, DesignTokens.textSecondary),
              filled: true,
              fillColor: DesignTokens.inputBg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.only(left: 44, right: 16, top: 15, bottom: 15),
              prefixIcon: Padding(
                padding: const EdgeInsets.only(left: 16, right: 12),
                child: SvgPicture.asset('assets/icons/email_icon.svg', width: 17, height: 13),
              ),
              prefixIconConstraints: const BoxConstraints(minWidth: 44),
            ),
            keyboardType: TextInputType.emailAddress,
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordField() {
    final hasError = _errorMessage != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Kata Sandi', style: _font(13, FontWeight.w600, DesignTokens.textPrimary)),
        const SizedBox(height: 6),
        SizedBox(
          height: 48,
          child: TextField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            style: _font(14, FontWeight.w600, DesignTokens.textPrimary),
            decoration: InputDecoration(
              hintText: 'Masukkan kata sandi',
              hintStyle: _font(13.5, FontWeight.w400, DesignTokens.textSecondary),
              filled: true,
              fillColor: hasError ? DesignTokens.errorBgLight : DesignTokens.inputBg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.only(left: 44, right: 48, top: 15, bottom: 15),
              prefixIcon: Padding(
                padding: const EdgeInsets.only(left: 17, right: 14),
                child: SvgPicture.asset('assets/icons/lock_icon.svg', width: 13, height: 18),
              ),
              prefixIconConstraints: const BoxConstraints(minWidth: 44),
              suffixIcon: GestureDetector(
                onTap: () => setState(() => _obscurePassword = !_obscurePassword),
                child: Padding(
                  padding: const EdgeInsets.all(13),
                  child: SvgPicture.asset('assets/icons/eye_icon.svg', width: 18, height: 13),
                ),
              ),
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 2),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Row(
              children: [
                SvgPicture.asset('assets/icons/error_icon.svg', width: 13, height: 13),
                const SizedBox(width: 6),
                Text(_errorMessage!, style: _font(11, FontWeight.w600, DesignTokens.error)),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildForgotPassword() {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton(
        onPressed: () async {
          final email = _emailController.text.trim();
          final ok = await BackendService.resetPassword(email);
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(ok
                  ? 'Tautan reset kata sandi dikirim ke $email'
                  : 'Masukkan email terdaftar terlebih dahulu'),
            ),
          );
        },
        style: TextButton.styleFrom(padding: const EdgeInsets.all(4)),
        child: Text('Lupa kata sandi?', style: _font(13, FontWeight.w600, DesignTokens.textLink)),
      ),
    );
  }

  Widget _buildLoginButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _login,
        style: ElevatedButton.styleFrom(
          backgroundColor: DesignTokens.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isLoading) ...[
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 10),
            ],
            Text(_isLoading ? 'Masuk...' : 'Masuk',
                style: _font(13, FontWeight.w600, Colors.white, letterSpacing: 0.325)),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Divider(color: DesignTokens.divider, height: 1),
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text('atau masuk dengan', style: _font(11, FontWeight.w500, DesignTokens.textSecondary)),
          ),
        ],
      ),
    );
  }

  Widget _buildGoogleButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton(
        onPressed: () async {
          setState(() => _isLoading = true);
          final err = await BackendService.signInWithGoogle();
          if (!mounted) return;
          setState(() => _isLoading = false);
          if (err != null) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(err)));
            return;
          }
          Navigator.of(context).pushReplacementNamed('/beranda');
        },
        style: OutlinedButton.styleFrom(
          backgroundColor: DesignTokens.inputBg,
          side: BorderSide.none,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset('assets/icons/google_icon.svg', width: 20, height: 20),
            const SizedBox(width: 12),
            Text('Lanjutkan dengan Google', style: _font(13, FontWeight.w600, DesignTokens.textPrimary)),
          ],
        ),
      ),
    );
  }

  Widget _buildTrustFooter() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset('assets/icons/shield_icon.svg', width: 10, height: 13),
            const SizedBox(width: 6),
            Text('Dilindungi verifikasi sistem RuangAksi',
                style: _font(11, FontWeight.w500, DesignTokens.textSecondary)),
          ],
        ),
        const SizedBox(height: 6),
        Text('Gotong Royong Digital • v2.4.0',
            style: _font(11, FontWeight.w500, DesignTokens.textSecondary.withOpacity(0.7))),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: _showModeratorPortalDialog,
          icon: const Icon(Icons.admin_panel_settings_outlined, size: 15),
          label: Text('Portal Moderator',
              style: _font(11.5, FontWeight.w600, DesignTokens.textSecondary)),
        ),
      ],
    );
  }

  void _showModeratorPortalDialog() {
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    final codeCtrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Portal Moderator',
            style: _font(15, FontWeight.w700, DesignTokens.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Masuk dengan akun Firebase ber-role moderator atau masukkan kode akses moderator.',
              style: _font(11.5, FontWeight.w400, DesignTokens.textSecondary),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email Moderator',
                hintText: 'moderator@ruangaksi.id',
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: passCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Kata Sandi'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: codeCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Kode Akses (Opsional)',
                hintText: 'Kosongkan jika role sudah diset di Firestore',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (!FormValidator.validate(ctx, [
                FormValidator.email(emailCtrl.text),
                FormValidator.requiredText(passCtrl.text, 'Kata sandi', minLength: 6),
              ])) {
                return;
              }
              final ok = await BackendService.signIn(emailCtrl.text, passCtrl.text);
              if (!ctx.mounted) return;
              if (!ok) {
                FormValidator.validate(ctx, ['Email atau kata sandi moderator salah']);
                return;
              }
              final isMod = DemoSession.current.role == 'moderator' ||
                  codeCtrl.text.trim() == 'RA-MOD-2025';
              if (!isMod) {
                FormValidator.validate(
                    ctx, ['Akun ini tidak memiliki akses moderator']);
                return;
              }
              Navigator.of(ctx).pop();
              if (mounted) {
                Navigator.of(context)
                    .pushReplacementNamed('/dashboard-moderasi-tab-aksi');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: DesignTokens.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Masuk Moderator'),
          ),
        ],
      ),
    );
  }
}
