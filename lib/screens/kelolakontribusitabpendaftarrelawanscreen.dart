/// <code-connect file="Figma" node-id="2601-6061" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/backend_service.dart';
import '../services/demo_session.dart';
import '../widgets/ruang_aksi_components.dart';

class KelolaKontribusiTabPendaftarRelawanScreen extends StatefulWidget {
  const KelolaKontribusiTabPendaftarRelawanScreen({super.key});

  @override
  State<KelolaKontribusiTabPendaftarRelawanScreen> createState() =>
      _KelolaKontribusiTabPendaftarRelawanScreenState();
}

class _KelolaKontribusiTabPendaftarRelawanScreenState
    extends State<KelolaKontribusiTabPendaftarRelawanScreen> {
  List<Map<String, dynamic>> _volunteers = [];
  List<Map<String, dynamic>> _actions = [];
  int _goodsCount = 0;
  String? _selectedActionId;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final stats = await BackendService.fetchCommunityStats();
    final vols = (stats['volunteers'] as List?)
            ?.map((e) => Map<String, dynamic>.from(e as Map))
            .toList() ??
        [];
    final acts = (stats['actions'] as List?)
            ?.map((e) => Map<String, dynamic>.from(e as Map))
            .toList() ??
        [];
    final allDon = (stats['donations'] as List?) ?? [];
    final goodsCount = allDon
        .where((d) => d['jenis'] == 'barang' || d['donation_type'] == 'goods')
        .length;

    if (mounted) {
      setState(() {
        _volunteers = vols;
        _actions = acts;
        _goodsCount = goodsCount;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _selectedActionId == null
        ? _volunteers
        : _volunteers
            .where((v) => v['action_id']?.toString() == _selectedActionId)
            .toList();
    final acceptedCount = filtered
        .where((v) => (v['status_pendaftaran'] ?? v['status']) == 'diterima')
        .length;
    final maxQuota = _actions.fold<int>(
      0,
      (sum, a) => sum + ((a['kuota_maksimal'] ?? a['target_volunteers'] ?? 0) as num).toInt(),
    );
    final ratio = maxQuota > 0 ? (acceptedCount / maxQuota).clamp(0.0, 1.0) : 0.0;

    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: const RuangAksiAppBar(title: 'Kelola Kontribusi'),
      body: RefreshIndicator(
        onRefresh: _load,
        color: const Color(0xFF356A3D),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildActionSelector(),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.of(context)
                          .pushReplacementNamed('/kelola-kontribusi-tab-donasi-barang'),
                      child: Container(
                        height: 38,
                        alignment: Alignment.center,
                        child: Text('Donasi Barang ($_goodsCount)',
                            style: raFont(12.5, FontWeight.w600, DesignTokens.textSecondary)),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      height: 38,
                      decoration: const BoxDecoration(
                        border: Border(
                            bottom: BorderSide(color: Color(0xFF356A3D), width: 2.5)),
                      ),
                      alignment: Alignment.center,
                      child: Text('Pendaftar Relawan (${_volunteers.length})',
                          style: raFont(12.5, FontWeight.w700, const Color(0xFF356A3D))),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SectionCard(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Progres Kuota Relawan',
                            style: raFont(12, FontWeight.w700, DesignTokens.textPrimary)),
                        Text('$acceptedCount / $maxQuota Diterima',
                            style: raFont(12, FontWeight.w700, const Color(0xFF356A3D))),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: ratio,
                        minHeight: 7,
                        backgroundColor: const Color(0xFFE5E7EB),
                        color: const Color(0xFF356A3D),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (_loading && _volunteers.isEmpty)
                const SectionCard(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                )
              else if (filtered.isEmpty)
                SectionCard(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        'Belum ada pendaftar relawan.',
                        style: raFont(12.5, FontWeight.w500, DesignTokens.textSecondary),
                      ),
                    ),
                  ),
                )
              else
                ...filtered.map((v) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _applicantCard(context, v, acceptedCount, maxQuota),
                    )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionSelector() {
    String label = 'Semua Aksi Relawan';
    if (_selectedActionId != null) {
      final found = _actions.where((a) => (a['action_id'] ?? a['id']).toString() == _selectedActionId);
      if (found.isNotEmpty) {
        label = (found.first['title'] ?? found.first['judul'] ?? label).toString();
      }
    }
    return InkWell(
      onTap: _actions.isEmpty
          ? null
          : () async {
              final chosen = await showModalBottomSheet<String?>(
                context: context,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                builder: (ctx) => SafeArea(
                  child: ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    children: [
                      ListTile(
                        title: const Text('Semua Aksi Relawan'),
                        onTap: () => Navigator.of(ctx).pop('__ALL__'),
                      ),
                      ..._actions.map((a) => ListTile(
                            title: Text((a['title'] ?? a['judul'] ?? '-').toString()),
                            onTap: () => Navigator.of(ctx)
                                .pop((a['action_id'] ?? a['id']).toString()),
                          )),
                    ],
                  ),
                ),
              );
              if (chosen != null && mounted) {
                setState(() => _selectedActionId = chosen == '__ALL__' ? null : chosen);
              }
            },
      borderRadius: BorderRadius.circular(16),
      child: SectionCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(label,
                  overflow: TextOverflow.ellipsis,
                  style: raFont(12.5, FontWeight.w700, DesignTokens.textPrimary)),
            ),
            const Icon(Icons.keyboard_arrow_down, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _applicantCard(
      BuildContext context, Map<String, dynamic> v, int acceptedCount, int maxQuota) {
    final name = (v['volunteer_name'] ?? 'Calon Relawan').toString();
    final time = (v['time'] ?? '-').toString();
    final phone = (v['no_wa'] ?? '-').toString();
    final division = (v['divisi_pilihan'] ?? v['division'] ?? '-').toString();
    final motivation = (v['motivasi_singkat'] ?? '-').toString();
    final status = (v['status_pendaftaran'] ?? v['status'] ?? 'menunggu_konfirmasi').toString();

    final itemPayload = {
      ...v,
      'acceptedCount': acceptedCount,
      'maxQuota': maxQuota,
    };

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 16,
                backgroundColor: Color(0xFFECFDF3),
                child: Icon(Icons.person, size: 17, color: Color(0xFF356A3D)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: raFont(13, FontWeight.w700, DesignTokens.textPrimary)),
                    Text(time, style: raFont(10.5, FontWeight.w400, DesignTokens.textSecondary)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: status == 'diterima'
                      ? const Color(0xFFECFDF3)
                      : (status == 'ditolak'
                          ? const Color(0xFFFEF2F2)
                          : const Color(0xFFFFF4E5)),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  status == 'diterima'
                      ? 'Diterima'
                      : (status == 'ditolak' ? 'Ditolak' : 'Menunggu'),
                  style: raFont(
                    10,
                    FontWeight.w700,
                    status == 'diterima'
                        ? const Color(0xFF356A3D)
                        : (status == 'ditolak'
                            ? DesignTokens.error
                            : const Color(0xFFB45309)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('Kontak WhatsApp: $phone',
              style: raFont(11.5, FontWeight.w600, DesignTokens.textPrimary)),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFECFDF3),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(division,
                style: raFont(10.5, FontWeight.w700, const Color(0xFF356A3D))),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: DesignTokens.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(motivation,
                style: raFont(11, FontWeight.w400, DesignTokens.textSecondary)),
          ),
          if (status != 'diterima' && status != 'ditolak') ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      DemoSession.activeModerationItem = itemPayload;
                      await Navigator.of(context).pushNamed(
                        '/kelola-kontribusi-dialog-penolakan-relawan',
                        arguments: itemPayload,
                      );
                      _load();
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: DesignTokens.error,
                      side: const BorderSide(color: Color(0xFFFECACA)),
                    ),
                    child: const Text('✕ Tolak'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      DemoSession.activeModerationItem = itemPayload;
                      await Navigator.of(context).pushNamed(
                        '/kelola-kontribusi-konfirmasi-penerimaan-relawan',
                        arguments: itemPayload,
                      );
                      _load();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF356A3D),
                      foregroundColor: Colors.white,
                      elevation: 0,
                    ),
                    child: const Text('✓ Terima'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
