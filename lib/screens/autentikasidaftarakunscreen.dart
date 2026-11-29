/// <code-connect file="Figma" node-id="2601-393" />
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import '../design_tokens.dart';
import '../services/supabase_service.dart';
import '../widgets/ruang_aksi_components.dart';

class AutentikasiDaftarAkunScreen extends StatefulWidget {
  const AutentikasiDaftarAkunScreen({super.key});

  @override
  State<AutentikasiDaftarAkunScreen> createState() =>
      _AutentikasiDaftarAkunScreenState();
}

class _AutentikasiDaftarAkunScreenState
    extends State<AutentikasiDaftarAkunScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _agreed = true;
  bool _isSubmitting = false;

  Future<void> _submitRegister() async {
    if (!FormValidator.validate(context, [
      FormValidator.requiredText(_nameController.text, 'Nama lengkap', minLength: 3),
      FormValidator.email(_emailController.text),
      FormValidator.whatsapp(_whatsappController.text),
      FormValidator.requiredText(_passwordController.text, 'Kata sandi', minLength: 8),
      _passwordController.text != _confirmController.text
          ? 'Konfirmasi kata sandi tidak cocok'
          : null,
      !_agreed ? 'Anda harus menyetujui Syarat & Ketentuan RuangAksi' : null,
    ])) {
      return;
    }
    setState(() => _isSubmitting = true);
    final err = await SupabaseService.signUp(
      fullName: _nameController.text,
      email: _emailController.text,
      whatsapp: _whatsappController.text,
      password: _passwordController.text,
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Akun berhasil dibuat! Silakan masuk.')),
    );
    Navigator.of(context).pushReplacementNamed('/autentikasi-masuk-akun');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _whatsappController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  TextStyle _font(double size, FontWeight weight, Color color,
      {double? letterSpacing}) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignTokens.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
          child: Column(
            children: [
              _buildBrandHeader(),
              const SizedBox(height: 20),
              _buildSegmentedControl(),
              const SizedBox(height: 16),
              _buildFormCard(),
              const SizedBox(height: 20),
              _buildLoginPrompt(),
              const SizedBox(height: 14),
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
        Container(
          width: 56,
          height: 56,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(color: Color(0x0D000000), blurRadius: 1, offset: Offset(0, 1)),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset('assets/images/logo_ruangaksi.png', fit: BoxFit.cover),
          ),
        ),
        const SizedBox(height: 12),
        Text('RuangAksi',
            style: _font(17, FontWeight.w700, DesignTokens.textPrimary,
                letterSpacing: -0.425)),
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
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => pushTabReplacement(context, '/autentikasi-masuk-akun'),
              child: SizedBox(
                height: 44,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.asset('assets/icons/login_tab.svg',
                        width: 13.5,
                        height: 13.5,
                        colorFilter: const ColorFilter.mode(
                            DesignTokens.textSecondary, BlendMode.srcIn)),
                    const SizedBox(width: 6),
                    Text('Masuk',
                        style:
                            _font(13, FontWeight.w600, DesignTokens.textSecondary)),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFF356A3D),
                borderRadius: BorderRadius.circular(8),
                boxShadow: const [
                  BoxShadow(
                      color: Color(0x0D000000), blurRadius: 1, offset: Offset(0, 1)),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset('assets/icons/register_tab.svg',
                      width: 16.5,
                      height: 12,
                      colorFilter:
                          const ColorFilter.mode(Colors.white, BlendMode.srcIn)),
                  const SizedBox(width: 6),
                  Text('Daftar', style: _font(13, FontWeight.w600, Colors.white)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormCard() {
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
          _buildField(
            label: 'Nama Lengkap',
            hint: 'Nama lengkap sesuai KTP',
            icon: Icons.person_outline_rounded,
            controller: _nameController,
          ),
          const SizedBox(height: 14),
          _buildField(
            label: 'Email',
            hint: 'contoh@email.com',
            icon: Icons.mail_outline_rounded,
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 14),
          _buildField(
            label: 'Nomor WhatsApp',
            hint: '081234567890',
            icon: Icons.chat_bubble_outline_rounded,
            controller: _whatsappController,
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.info_outline, size: 13, color: Color(0xFFD97706)),
              const SizedBox(width: 6),
              Text(
                'Digunakan untuk koordinasi aksi relawan',
                style: _font(11, FontWeight.w500, DesignTokens.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildField(
            label: 'Kata Sandi',
            hint: 'Minimal 8 karakter',
            icon: Icons.lock_outline_rounded,
            controller: _passwordController,
            obscure: _obscurePassword,
            onToggleObscure: () =>
                setState(() => _obscurePassword = !_obscurePassword),
          ),
          const SizedBox(height: 14),
          _buildField(
            label: 'Konfirmasi Kata Sandi',
            hint: 'Ulangi kata sandi',
            icon: Icons.lock_reset_rounded,
            controller: _confirmController,
            obscure: _obscureConfirm,
            onToggleObscure: () =>
                setState(() => _obscureConfirm = !_obscureConfirm),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 22,
                height: 22,
                child: Checkbox(
                  value: _agreed,
                  activeColor: const Color(0xFF356A3D),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5)),
                  onChanged: (v) => setState(() => _agreed = v ?? false),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: _font(11.5, FontWeight.w400, DesignTokens.textSecondary),
                    children: [
                      const TextSpan(text: 'Saya menyetujui '),
                      TextSpan(
                        text: 'Ketentuan Layanan',
                        style: _font(11.5, FontWeight.w600, DesignTokens.textLink),
                      ),
                      const TextSpan(text: ' & '),
                      TextSpan(
                        text: 'Kebijakan Privasi',
                        style: _font(11.5, FontWeight.w600, DesignTokens.textLink),
                      ),
                      const TextSpan(text: ' RuangAksi'),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: (_agreed && !_isSubmitting) ? _submitRegister : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF356A3D),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Buat Akun', style: _font(13.5, FontWeight.w600, Colors.white)),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward, size: 16, color: Colors.white),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildField({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    TextInputType? keyboardType,
    bool? obscure,
    VoidCallback? onToggleObscure,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: _font(13, FontWeight.w600, DesignTokens.textPrimary),
            children: [
              TextSpan(
                text: ' *',
                style: _font(13, FontWeight.w600, DesignTokens.error),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 48,
          child: TextField(
            controller: controller,
            obscureText: obscure ?? false,
            keyboardType: keyboardType,
            style: _font(13.5, FontWeight.w500, DesignTokens.textPrimary),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: _font(13.5, FontWeight.w400, DesignTokens.textSecondary),
              filled: true,
              fillColor: DesignTokens.inputBg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              prefixIcon: Icon(icon, size: 18, color: DesignTokens.textSecondary),
              suffixIcon: onToggleObscure != null
                  ? IconButton(
                      onPressed: onToggleObscure,
                      icon: Icon(
                        (obscure ?? true)
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 18,
                        color: DesignTokens.textSecondary,
                      ),
                    )
                  : null,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoginPrompt() {
    return RichText(
      text: TextSpan(
        style: _font(13, FontWeight.w400, DesignTokens.textSecondary),
        children: [
          const TextSpan(text: 'Sudah punya akun? '),
          TextSpan(
            text: 'Masuk',
            style: _font(13, FontWeight.w700, const Color(0xFF356A3D)),
            recognizer: TapGestureRecognizer()
              ..onTap = () => Navigator.of(context)
                  .pushReplacementNamed('/autentikasi-masuk-akun'),
          ),
        ],
      ),
    );
  }

  Widget _buildTrustFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.verified_rounded, size: 14, color: DesignTokens.primary),
        const SizedBox(width: 5),
        Text('Tervalidasi ISO',
            style: _font(11, FontWeight.w500, DesignTokens.textSecondary)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text('•',
              style: _font(11, FontWeight.w500, DesignTokens.textSecondary)),
        ),
        const Icon(Icons.shield_outlined, size: 14, color: DesignTokens.textLink),
        const SizedBox(width: 5),
        Text('Enkripsi 256-bit',
            style: _font(11, FontWeight.w500, DesignTokens.textSecondary)),
      ],
    );
  }
}
