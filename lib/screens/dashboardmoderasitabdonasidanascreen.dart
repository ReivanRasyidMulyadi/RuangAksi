/// <code-connect file="Figma" node-id="2601-7211" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/demo_session.dart';
import '../services/supabase_service.dart';
import '../widgets/moderasi_shared.dart';
import '../widgets/ruang_aksi_components.dart';

class DashboardModerasiTabDonasiDanaScreen extends StatefulWidget {
  const DashboardModerasiTabDonasiDanaScreen({super.key});

  @override
  State<DashboardModerasiTabDonasiDanaScreen> createState() =>
      _DashboardModerasiTabDonasiDanaScreenState();
}

class _DashboardModerasiTabDonasiDanaScreenState
    extends State<DashboardModerasiTabDonasiDanaScreen> {
  List<Map<String, dynamic>> _items = List.from(DemoSession.moderationDonations);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rows = await SupabaseService.fetchModerationQueue('donations');
    if (mounted) setState(() => _items = rows);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignTokens.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          color: const Color(0xFF356A3D),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const ModerasiHeader(activeTab: 2, title: 'Antrean Verifikasi Donasi'),
                const SizedBox(height: 14),
                if (_items.isEmpty)
                  SectionCard(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Text(
                          'Semua bukti donasi sudah diverifikasi ✓',
                          style: raFont(13, FontWeight.w600, DesignTokens.textSecondary),
                        ),
                      ),
                    ),
                  )
                else
                  ..._items.map((item) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _transferCard(
                          context,
                          donor: (item['donor'] ?? 'Donatur RuangAksi').toString(),
                          trxId: (item['id'] ?? '').toString(),
                          program: (item['program'] ?? 'Kampanye Donasi').toString(),
                          method: (item['method'] ?? item['delivery_method'] ?? 'Transfer Manual')
                              .toString(),
                          amount: (item['amount'] is int)
                              ? 'Rp ${item['amount']}'
                              : (item['amount'] ?? 'Rp 0').toString(),
                        ),
                      )),
              ],
            ),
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
                    await _load();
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
                  onPressed: () async {
                    DemoSession.activeModerationId = trxId;
                    await Navigator.of(context).pushNamed('/validasi-bukti-transfer');
                    _load();
                  },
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
