/// <code-connect file="Figma" node-id="2601-5832" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../services/backend_service.dart';
import '../widgets/ruang_aksi_components.dart';

class KelolaKontribusiTabDonasiBarangScreen extends StatefulWidget {
  const KelolaKontribusiTabDonasiBarangScreen({super.key});

  @override
  State<KelolaKontribusiTabDonasiBarangScreen> createState() =>
      _KelolaKontribusiTabDonasiBarangScreenState();
}

class _KelolaKontribusiTabDonasiBarangScreenState
    extends State<KelolaKontribusiTabDonasiBarangScreen> {
  int _filterIdx = 0;
  final _filters = const ['Semua', 'Menunggu Verifikasi', 'Diterima'];
  List<Map<String, dynamic>> _goods = [];
  List<Map<String, dynamic>> _actions = [];
  int _volCount = 0;
  String? _selectedActionId;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final stats = await BackendService.fetchCommunityStats();
    final allDonations = (stats['donations'] as List?)
            ?.map((e) => Map<String, dynamic>.from(e as Map))
            .toList() ??
        [];
    final goods = allDonations
        .where((d) => d['jenis'] == 'barang' || d['donation_type'] == 'goods')
        .toList();
    final acts = (stats['actions'] as List?)
            ?.map((e) => Map<String, dynamic>.from(e as Map))
            .toList() ??
        [];
    final vols = (stats['volunteers'] as List?)?.length ?? 0;

    if (mounted) {
      setState(() {
        _goods = goods;
        _actions = acts;
        _volCount = vols;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _goods.where((d) {
      if (_selectedActionId != null &&
          d['action_id']?.toString() != _selectedActionId) {
        return false;
      }
      final st = (d['status_transaksi'] ?? d['status'] ?? 'menunggu_konfirmasi').toString();
      if (_filterIdx == 1) return st == 'menunggu_konfirmasi' || st == 'pending';
      if (_filterIdx == 2) return st == 'verified' || st == 'diterima';
      return true;
    }).toList();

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildActionSelector(),
              const SizedBox(height: 12),
              _buildTabSwitcher(context),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(_filters.length, (i) {
                    final active = _filterIdx == i;
                    return GestureDetector(
                      onTap: () => setState(() => _filterIdx = i),
                      child: Container(
                        margin: const EdgeInsets.only(right: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: active ? const Color(0xFF356A3D) : Colors.white,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(_filters[i],
                            style: raFont(11, FontWeight.w600,
                                active ? Colors.white : DesignTokens.textSecondary)),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 12),
              if (_loading && _goods.isEmpty)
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
                        'Belum ada donasi barang masuk.',
                        style: raFont(12.5, FontWeight.w500, DesignTokens.textSecondary),
                      ),
                    ),
                  ),
                )
              else
                ...filtered.map((d) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _donorGoodsCard(d),
                    )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionSelector() {
    String label = 'Semua Aksi Komunitas';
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
                        title: const Text('Semua Aksi Komunitas'),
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

  Widget _buildTabSwitcher(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 38,
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0xFF356A3D), width: 2.5)),
            ),
            alignment: Alignment.center,
            child: Text('Donasi Barang (${_goods.length})',
                style: raFont(12.5, FontWeight.w700, const Color(0xFF356A3D))),
          ),
        ),
        Expanded(
          child: GestureDetector(
            onTap: () => Navigator.of(context)
                .pushReplacementNamed('/kelola-kontribusi-tab-pendaftar-relawan'),
            child: Container(
              height: 38,
              alignment: Alignment.center,
              child: Text('Pendaftar Relawan ($_volCount)',
                  style: raFont(12.5, FontWeight.w600, DesignTokens.textSecondary)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _donorGoodsCard(Map<String, dynamic> d) {
    final id = (d['donation_id'] ?? d['id'] ?? '').toString();
    final name = (d['donor'] ?? 'Donatur').toString();
    final initials = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'D';
    final time = (d['time'] ?? '-').toString();
    final method =
        (d['metode_penyerahan_barang'] ?? d['delivery_method'] ?? 'Donasi Barang').toString();
    final items = (d['detail_barang'] ?? d['items_summary'] ?? '-').toString();
    final note = (d['note'] ?? '').toString();
    final st = (d['status_transaksi'] ?? d['status'] ?? 'menunggu_konfirmasi').toString();
    final isVerified = st == 'verified' || st == 'diterima';

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: const Color(0xFFECFDF3),
                child: Text(initials,
                    style: raFont(11, FontWeight.w700, const Color(0xFF356A3D))),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: raFont(12.5, FontWeight.w700, DesignTokens.textPrimary)),
                    Text(time, style: raFont(10.5, FontWeight.w400, DesignTokens.textSecondary)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF3),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  method,
                  style: raFont(10, FontWeight.w700, const Color(0xFF356A3D)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(items, style: raFont(13, FontWeight.w700, DesignTokens.textPrimary)),
          if (note.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: DesignTokens.background,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(note, style: raFont(10.5, FontWeight.w600, DesignTokens.textPrimary)),
            ),
          ],
          const SizedBox(height: 10),
          if (isVerified)
            Text('✓ Sudah dikonfirmasi diterima',
                style: raFont(11.5, FontWeight.w700, const Color(0xFF356A3D)))
          else
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      await BackendService.updateStatus('donations', id, 'rejected');
                      await _load();
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Donasi barang ditolak')),
                        );
                      }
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
                      await BackendService.updateStatus('donations', id, 'verified');
                      await _load();
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Donasi barang dikonfirmasi diterima!')),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF356A3D),
                      foregroundColor: Colors.white,
                      elevation: 0,
                    ),
                    child: const Text('✓ Konfirmasi Diterima'),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
