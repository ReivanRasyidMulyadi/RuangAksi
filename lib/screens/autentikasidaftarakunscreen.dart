/// <code-connect file="Figma" node-id="2601-393" />
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../design_tokens.dart';
import '../services/supabase_service.dart';
import '../widgets/ruang_aksi_components.dart';
import 'login_screen.dart';

class AutentikasiDaftarAkunScreen extends StatelessWidget {
  const AutentikasiDaftarAkunScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const LoginScreen(initialRegister: true);
  }
}

class RegisterFormCard extends StatefulWidget {
  final VoidCallback onSwitchToLogin;

  const RegisterFormCard({super.key, required this.onSwitchToLogin});

  @override
  State<RegisterFormCard> createState() => _RegisterFormCardState();
}

class _RegisterFormCardState extends State<RegisterFormCard> {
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
    widget.onSwitchToLogin();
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
    return Column(
      children: [
        _buildFormCard(),
        const SizedBox(height: 20),
        _buildLoginPrompt(),
      ],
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
            recognizer: TapGestureRecognizer()..onTap = widget.onSwitchToLogin,
          ),
        ],
      ),
    );
  }
}
