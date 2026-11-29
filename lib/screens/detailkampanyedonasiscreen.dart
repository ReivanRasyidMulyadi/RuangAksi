/// <code-connect file="Figma" node-id="2601-729" />
import 'package:flutter/material.dart';
import '../design_tokens.dart';
import '../widgets/ruang_aksi_components.dart';

class DetailKampanyeDonasiScreen extends StatefulWidget {
  const DetailKampanyeDonasiScreen({super.key});

  @override
  State<DetailKampanyeDonasiScreen> createState() =>
      _DetailKampanyeDonasiScreenState();
}

class _DetailKampanyeDonasiScreenState
    extends State<DetailKampanyeDonasiScreen> {
  int _activeTab = 0; // 0: Deskripsi, 1: Kabar
  bool _bookmarked = false;
  bool _faqExpanded = false;

  void _showDonateOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pilih Jenis Donasi',
                style: raFont(16, FontWeight.w700, DesignTokens.textPrimary)),
            const SizedBox(height: 14),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFECFDF3),
                child: Icon(Icons.payments_outlined, color: Color(0xFF356A3D)),
              ),
              title: Text('Donasi Dana',
                  style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
              subtitle: Text('Transfer via rekening resmi terverifikasi',
                  style: raFont(12, FontWeight.w400, DesignTokens.textSecondary)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.of(context).pushNamed('/donasi-dana-nominal-pembayaran');
              },
            ),
            const Divider(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFFFF4E5),
                child: Icon(Icons.inventory_2_outlined, color: Color(0xFFD97706)),
              ),
              title: Text('Donasi Barang / Sembako',
                  style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
              subtitle: Text('Drop-off, kurir mandiri, atau community pick-up',
                  style: raFont(12, FontWeight.w400, DesignTokens.textSecondary)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.of(context).pushNamed('/donasi-barang-layak-pakai');
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignTokens.background,
      appBar: const RuangAksiAppBar(title: 'Campaign Detail'),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFECEFF3))),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              InkWell(
                onTap: () => setState(() => _bookmarked = !_bookmarked),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: DesignTokens.inputBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _bookmarked ? Icons.bookmark : Icons.bookmark_border,
                    color: _bookmarked ? const Color(0xFF356A3D) : DesignTokens.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: _showDonateOptions,
                    icon: const Icon(Icons.volunteer_activism_rounded, size: 18),
                    label: Text('Donasi Sekarang',
                        style: raFont(14, FontWeight.w700, Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF356A3D),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeroBanner(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCampaignHeader(),
                  const SizedBox(height: 16),
                  _buildFundingProgressCard(),
                  const SizedBox(height: 16),
                  _buildTabSwitcher(),
                  const SizedBox(height: 16),
                  if (_activeTab == 0) ...[
                    _buildBackgroundNarrative(),
                    const SizedBox(height: 16),
                    _buildLogisticsNeedsCard(),
                    const SizedBox(height: 16),
                    _buildPoskoLocationCard(),
                    const SizedBox(height: 16),
                    _buildRecentDonorsCard(),
                    const SizedBox(height: 12),
                    _buildFaqCard(),
                  ] else
                    const SectionCard(
                      child: Text(
                        'Kabar Terbaru (1): Penyaluran tahap pertama 80 paket sembako telah tiba di Posko RW 04 Muara Gembong.',
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroBanner() {
    return Container(
      height: 190,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF497659), Color(0xFF234730)],
        ),
      ),
      child: Stack(
        children: [
          const Center(
            child: Icon(Icons.groups_rounded, size: 64, color: Colors.white38),
          ),
          Positioned(
            left: 14,
            bottom: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.verified, size: 14, color: Color(0xFF356A3D)),
                  const SizedBox(width: 5),
                  Text('Program Terverifikasi Lembaga',
                      style: raFont(11, FontWeight.w600, DesignTokens.textPrimary)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCampaignHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Bantu Paket Sembako Keluarga Prasejahtera Pesisir',
          style: raFont(18, FontWeight.w700, DesignTokens.textPrimary, height: 1.3),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const CircleAvatar(
              radius: 14,
              backgroundColor: Color(0xFFECFDF3),
              child: Icon(Icons.eco, size: 15, color: Color(0xFF356A3D)),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Yayasan Lentera Asa',
                        style: raFont(12.5, FontWeight.w700, DesignTokens.textPrimary)),
                    const SizedBox(width: 4),
                    const Icon(Icons.verified, size: 14, color: Color(0xFF0284C7)),
                  ],
                ),
                Text('Muara Gembong, Bekasi',
                    style: raFont(11, FontWeight.w400, DesignTokens.textSecondary)),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFundingProgressCard() {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Dana Terkumpul',
                      style: raFont(11, FontWeight.w500, DesignTokens.textSecondary)),
                  Text('Rp 3.500.000',
                      style: raFont(18, FontWeight.w700, const Color(0xFF356A3D))),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Target',
                      style: raFont(11, FontWeight.w500, DesignTokens.textSecondary)),
                  Text('Rp 10.000.000',
                      style: raFont(13, FontWeight.w600, DesignTokens.textPrimary)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: const LinearProgressIndicator(
              value: 0.35,
              minHeight: 8,
              backgroundColor: Color(0xFFE5E7EB),
              color: Color(0xFF356A3D),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _metricBox('35%', 'Tercapai'),
              const SizedBox(width: 8),
              _metricBox('142', 'Donatur'),
              const SizedBox(width: 8),
              _metricBox('14 Hari', 'Tersisa'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metricBox(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: DesignTokens.background,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(value, style: raFont(13, FontWeight.w700, DesignTokens.textPrimary)),
            Text(label, style: raFont(10.5, FontWeight.w500, DesignTokens.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _buildTabSwitcher() {
    return Row(
      children: [
        _tabBtn(0, 'Deskripsi'),
        const SizedBox(width: 8),
        _tabBtn(1, 'Kabar (1)'),
      ],
    );
  }

  Widget _tabBtn(int idx, String text) {
    final active = _activeTab == idx;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _activeTab = idx),
        child: Container(
          height: 38,
          decoration: BoxDecoration(
            color: active ? Colors.white : const Color(0xFFEFF1F4),
            borderRadius: BorderRadius.circular(10),
            border: active ? Border.all(color: const Color(0xFF356A3D)) : null,
          ),
          alignment: Alignment.center,
          child: Text(
            text,
            style: raFont(12.5, FontWeight.w700,
                active ? const Color(0xFF356A3D) : DesignTokens.textSecondary),
          ),
        ),
      ),
    );
  }

  Widget _buildBackgroundNarrative() {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Latar Belakang Kampanye',
              style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
          const SizedBox(height: 8),
          Text(
            'Masyarakat nelayan pesisir Muara Gembong sedang menghadapi masa paceklik akibat gelombang pasang tinggi dan anomali cuaca. RuangAksi bersama Yayasan Lentera Asa menggalang dana serta paket sembako untuk memastikan anak-anak dan lansia prasejahtera tetap menerima nutrisi yang layak.',
            style: raFont(12.5, FontWeight.w400, DesignTokens.textSecondary, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildLogisticsNeedsCard() {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.inventory_2_outlined, size: 18, color: Color(0xFF356A3D)),
              const SizedBox(width: 8),
              Text('Kebutuhan Logistik & Sembako',
                  style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
            ],
          ),
          const SizedBox(height: 12),
          _needBar('Beras Premium / Karung 5kg', '120 / 200 kg', 0.6),
          const SizedBox(height: 10),
          _needBar('Minyak Goreng Higienis', '85 / 150 liter', 0.56),
          const SizedBox(height: 10),
          _needBar('Paket Kebersihan Keluarga', '40 / 100 paket', 0.4),
        ],
      ),
    );
  }

  Widget _needBar(String name, String count, double ratio) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(name, style: raFont(12, FontWeight.w600, DesignTokens.textPrimary)),
            Text(count, style: raFont(11, FontWeight.w600, const Color(0xFF356A3D))),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 6,
            backgroundColor: const Color(0xFFE5E7EB),
            color: const Color(0xFF356A3D),
          ),
        ),
      ],
    );
  }

  Widget _buildPoskoLocationCard() {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Lokasi Posko Distribusi',
              style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
          const SizedBox(height: 6),
          Text(
            'Balai Warga RW 04, Desa Pantai Bahagia, Kec. Muara Gembong, Kab. Bekasi, Jawa Barat 17730',
            style: raFont(12, FontWeight.w400, DesignTokens.textSecondary),
          ),
          const SizedBox(height: 10),
          Container(
            height: 92,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFFE6F2EC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFC7E2D2)),
            ),
            child: const Center(
              child: Icon(Icons.map_outlined, size: 34, color: Color(0xFF356A3D)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentDonorsCard() {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Donatur Terbaru (142)',
                  style: raFont(14, FontWeight.w700, DesignTokens.textPrimary)),
              Text('Lihat Semua',
                  style: raFont(11.5, FontWeight.w600, const Color(0xFF356A3D))),
            ],
          ),
          const SizedBox(height: 10),
          _donorRow('HA', 'Hamba Allah', 'Rp 150.000', '"Semoga lekas pulih!"'),
          const Divider(height: 16),
          _donorRow('DR', 'Dimas & Rina', 'Rp 500.000', '"Untuk warga pesisir."'),
        ],
      ),
    );
  }

  Widget _donorRow(String init, String name, String amount, String msg) {
    return Row(
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: const Color(0xFFECFDF3),
          child: Text(init, style: raFont(11, FontWeight.w700, const Color(0xFF356A3D))),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: raFont(12.5, FontWeight.w600, DesignTokens.textPrimary)),
              Text(msg, style: raFont(11, FontWeight.w400, DesignTokens.textSecondary)),
            ],
          ),
        ),
        Text(amount, style: raFont(12.5, FontWeight.w700, const Color(0xFF356A3D))),
      ],
    );
  }

  Widget _buildFaqCard() {
    return SectionCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _faqExpanded = !_faqExpanded),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Bagaimana cara mengirim donasi sembako langsung?',
                    style: raFont(12.5, FontWeight.w600, DesignTokens.textPrimary),
                  ),
                ),
                Icon(
                  _faqExpanded ? Icons.expand_less : Icons.expand_more,
                  color: DesignTokens.textSecondary,
                ),
              ],
            ),
          ),
          if (_faqExpanded) ...[
            const SizedBox(height: 8),
            Text(
              'Klik "Donasi Sekarang" lalu pilih Donasi Barang untuk mengisi formulir drop-off, kurir mandiri, atau penjemputan komunitas.',
              style: raFont(12, FontWeight.w400, DesignTokens.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}
