/// <code-connect file="Figma" node-id="2601-7211" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/supabase_service.dart';
import '../widgets/moderasi_shared.dart';
import '../widgets/ruang_aksi_components.dart';

class DashboardModerasiTabDonasiDanaScreen extends StatelessWidget {
  const DashboardModerasiTabDonasiDanaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignTokens.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const ModerasiHeader(activeTab: 2, title: 'Antrean Verifikasi Donasi'),
              const SizedBox(height: 14),
              _transferCard(
                context,
                donor: 'Rian Ardiansyah (Publik)',
                trxId: 'TRX-20250124-8891',
                program: 'Aksi Tanam 1.000 Mangrove & Konservasi',
                method: 'BCA Manual • Rek. 8820-192-11',
                amount: 'Rp 250.000',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _transferCard(
    BuildContext context, {
    required String donor,
    required String trxId,
    required String program,
    required String method,
    required String amount,
  }) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(donor, style: raFont(13, FontWeight.w700, DesignTokens.textPrimary)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF4E5),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text('Menunggu Validasi',
                    style: raFont(10, FontWeight.w700, const Color(0xFFB45309))),
              ),
            ],
          ),
          Text(trxId, style: raFont(10.5, FontWeight.w500, DesignTokens.textSecondary)),
          const SizedBox(height: 8),
          Text(program, style: raFont(12, FontWeight.w700, const Color(0xFF356A3D))),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: DesignTokens.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(method,
                        style: raFont(10.5, FontWeight.w500, DesignTokens.textSecondary)),
                    Text(amount,
                        style: raFont(16, FontWeight.w700, DesignTokens.textPrimary)),
                  ],
                ),
                const Icon(Icons.receipt_long, size: 28, color: Color(0xFF356A3D)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    await SupabaseService.updateStatus('donations', trxId, 'rejected');
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Bukti transfer ditandai tidak valid')),
                      );
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: DesignTokens.error,
                    side: const BorderSide(color: Color(0xFFFECACA)),
                  ),
                  child: const Text('✕ Tolak / Tidak Valid'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () =>
                      Navigator.of(context).pushNamed('/validasi-bukti-transfer'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF356A3D),
                    foregroundColor: Colors.white,
                    elevation: 0,
                  ),
                  child: const Text('✓ Validasi & Salurkan'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
