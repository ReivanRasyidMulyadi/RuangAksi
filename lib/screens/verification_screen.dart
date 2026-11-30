/// <code-connect file="Figma" node-id="1669-162202" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';

class VerificationScreen extends StatefulWidget {
  const VerificationScreen({Key? key}) : super(key: key);

  @override
  _VerificationScreenState createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  final _codeController = TextEditingController();

  void _verify() {
    if (_codeController.text.trim().length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan kode verifikasi yang valid')),
      );
      return;
    }
    Navigator.of(context).pushReplacementNamed('/beranda');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: AppBar(
        backgroundColor: DesignTokens.primary,
        title: const Text('Masukkan Kode Verifikasi'),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: DesignTokens.spacingLg),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Kami telah mengirim kode verifikasi ke email Anda.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: DesignTokens.textSecondary,
              ),
            ),
            const SizedBox(height: DesignTokens.spacingMd),
            TextField(
              controller: _codeController,
              decoration: InputDecoration(
                labelText: 'Kode',
                labelStyle: TextStyle(color: DesignTokens.textSecondary),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: DesignTokens.textSecondary),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: DesignTokens.primary),
                ),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: DesignTokens.spacingLg),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: DesignTokens.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(fontSize: 16),
              ),
              onPressed: _verify,
              child: const Text('Verifikasi'),
            ),
          ],
        ),
      ),
    );
  }
}
