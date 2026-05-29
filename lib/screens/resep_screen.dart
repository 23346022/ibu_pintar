// lib/screens/resep_screen.dart
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../utils/theme.dart';
import 'ai_resep_screen.dart';

class ResepScreen extends StatelessWidget {
  const ResepScreen({super.key});

  static final _resepList = [
    Resep(id: '1', nama: 'Nasi Goreng Spesial', emoji: '🍳', menitMasak: 20, porsi: 4, estimasiHarga: 25000, kategori: 'Sarapan', tingkat: 'Mudah', bahan: ['Nasi', 'Telur', 'Kecap Manis', 'Bawang Merah', 'Bawang Putih', 'Sosis'], bahanAda: ['Nasi', 'Telur', 'Kecap Manis', 'Bawang Merah', 'Bawang Putih'], langkah: ['Tumis bawang merah dan bawang putih hingga harum.', 'Masukkan telur, orak-arik hingga setengah matang.', 'Tambahkan nasi, aduk rata dengan bumbu.', 'Tuang kecap manis, aduk merata.', 'Tambahkan sosis, masak hingga matang.', 'Sajikan dengan acar dan kerupuk.']),
    Resep(id: '2', nama: 'Telur Dadar Bumbu', emoji: '🥚', menitMasak: 10, porsi: 2, estimasiHarga: 8000, kategori: 'Sarapan', tingkat: 'Sangat Mudah', bahan: ['Telur', 'Bawang Merah', 'Bawang Putih', 'Gula', 'Garam', 'Cabai'], bahanAda: ['Telur', 'Bawang Merah', 'Bawang Putih', 'Gula', 'Garam'], langkah: ['Kocok telur bersama irisan bawang merah.', 'Tambahkan garam, gula, dan cabai iris.', 'Panaskan minyak di wajan.', 'Tuang adonan telur, masak hingga kecoklatan.', 'Balik dan masak sisi lainnya.', 'Sajikan hangat.']),
    Resep(id: '3', nama: 'Ayam Kecap Manis', emoji: '🍗', menitMasak: 35, porsi: 4, estimasiHarga: 45000, kategori: 'Makan Siang', tingkat: 'Sedang', bahan: ['Ayam Potong', 'Kecap Manis', 'Bawang Putih', 'Bawang Merah', 'Gula', 'Jahe'], bahanAda: ['Kecap Manis', 'Bawang Putih', 'Bawang Merah', 'Gula'], langkah: ['Marinasi ayam dengan kecap, bawang, gula selama 15 menit.', 'Tumis bawang putih dan jahe hingga harum.', 'Masukkan ayam, masak hingga berubah warna.', 'Tuang sisa marinasi + air, masak hingga mendidih.', 'Kecilkan api, masak 20 menit hingga empuk.', 'Koreksi rasa, sajikan dengan nasi hangat.']),
    Resep(id: '4', nama: 'Sup Telur Bawang', emoji: '🥣', menitMasak: 15, porsi: 3, estimasiHarga: 12000, kategori: 'Makan Siang', tingkat: 'Mudah', bahan: ['Telur', 'Bawang Merah', 'Bawang Putih', 'Wortel', 'Daun Seledri'], bahanAda: ['Telur', 'Bawang Merah', 'Bawang Putih'], langkah: ['Rebus air hingga mendidih, tumis bawang.', 'Masukkan wortel, masak 5 menit.', 'Pecahkan telur langsung ke sup.', 'Bumbui dengan garam dan merica.', 'Taburi daun seledri, sajikan panas.']),
    Resep(id: '5', nama: 'Perkedel Jagung', emoji: '🌽', menitMasak: 25, porsi: 6, estimasiHarga: 18000, kategori: 'Camilan', tingkat: 'Mudah', bahan: ['Jagung', 'Telur', 'Bawang Putih', 'Bawang Merah', 'Garam', 'Tepung'], bahanAda: ['Telur', 'Bawang Putih', 'Bawang Merah', 'Garam', 'Tepung'], langkah: ['Parut jagung atau blender kasar.', 'Campur dengan telur, bawang, tepung, garam.', 'Bentuk bulat-pipih dengan tangan.', 'Goreng dengan minyak panas sedang.', 'Balik saat kecoklatan, masak sisi lain.', 'Tiriskan dan sajikan dengan sambal.']),
    Resep(id: '6', nama: 'Tumis Tahu Kecap', emoji: '🫘', menitMasak: 15, porsi: 3, estimasiHarga: 15000, kategori: 'Makan Malam', tingkat: 'Sangat Mudah', bahan: ['Tahu', 'Kecap Manis', 'Bawang Putih', 'Cabai', 'Tomat', 'Garam'], bahanAda: ['Kecap Manis', 'Bawang Putih', 'Garam'], langkah: ['Goreng tahu hingga kecoklatan, sisihkan.', 'Tumis bawang putih dan cabai.', 'Masukkan tomat, masak sebentar.', 'Tambahkan tahu goreng dan kecap.', 'Aduk rata, koreksi rasa.', 'Sajikan dengan nasi hangat.']),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: const Text('Resep Masakan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Banner AI Chat ─────────────────────────────────────
          GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AiResepScreen())),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1A73E8), Color(0xFF0D47A1)],
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 4))],
              ),
              child: Row(
                children: [
                  Container(
                    width: 52, height: 52,
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(14)),
                    child: const Icon(Icons.smart_toy_rounded, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Tanya AI Resep 🤖', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900)),
                        SizedBox(height: 3),
                        Text('Chat langsung dengan AI untuk tanya resep apa saja dari bahan yang kamu punya!', style: TextStyle(color: Colors.white70, fontSize: 11, height: 1.4)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                    child: const Text('Chat', style: TextStyle(color: Color(0xFF1A73E8), fontWeight: FontWeight.w800, fontSize: 12)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ── Resep dari Stok ────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.amberLight, Color(0xFFFFF3DC)]),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.amber.withOpacity(0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('📦 Resep dari Stok Dapur Kamu', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.amber)),
                const SizedBox(height: 4),
                const Text('Resep di bawah dibuat dari bahan yang tersedia di stok dapur kamu.', style: TextStyle(fontSize: 11, color: AppColors.muted, height: 1.4)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6, runSpacing: 6,
                  children: ['🥚 Telur', '🧄 Bawang', '🫙 Kecap', '🍚 Beras', '🧂 Gula'].map((b) =>
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.amber.withOpacity(0.25))),
                      child: Text(b, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.amber)),
                    )).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Daftar Resep ───────────────────────────────────────
          ..._resepList.map((r) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _ResepCard(resep: r),
          )),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _ResepCard extends StatefulWidget {
  final Resep resep;
  const _ResepCard({required this.resep});
  @override
  State<_ResepCard> createState() => _ResepCardState();
}

class _ResepCardState extends State<_ResepCard> {
  bool _expanded = false;

  Color get _bgColor {
    const colors = [AppColors.amberLight, AppColors.greenLight, AppColors.coralLight, AppColors.purpleLight];
    final idx = int.parse(widget.resep.id) % colors.length;
    return colors[idx];
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.resep;
    final pctBahan = r.bahan.isEmpty ? 0.0 : r.bahanAda.length / r.bahan.length;
    return Card(
      child: InkWell(
        onTap: () => setState(() => _expanded = !_expanded),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(width: 52, height: 52, decoration: BoxDecoration(color: _bgColor, borderRadius: BorderRadius.circular(13)), child: Center(child: Text(r.emoji, style: const TextStyle(fontSize: 26)))),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.nama, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 3),
                        Text('⏱ ${r.menitMasak} mnt · ${r.porsi} porsi · ${Fmt.rupiahFull(r.estimasiHarga.toDouble())}', style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                        const SizedBox(height: 5),
                        Row(children: [
                          _Tag(r.kategori, color: AppColors.greenLight, textColor: AppColors.green),
                          const SizedBox(width: 5),
                          _Tag(r.tingkat, color: AppColors.amberLight, textColor: AppColors.amber),
                        ]),
                      ],
                    ),
                  ),
                  Column(children: [
                    Text('${(pctBahan * 100).toStringAsFixed(0)}%', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: AppColors.green)),
                    const Text('ada', style: TextStyle(fontSize: 9, color: AppColors.muted)),
                    const SizedBox(height: 4),
                    Icon(_expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, color: AppColors.muted, size: 18),
                  ]),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 5, runSpacing: 5,
                children: r.bahan.map((b) {
                  final ada = r.bahanAda.contains(b);
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: ada ? AppColors.greenLight : AppColors.bg, borderRadius: BorderRadius.circular(6), border: Border.all(color: ada ? AppColors.green.withOpacity(0.3) : AppColors.border)),
                    child: Text(ada ? '✓ $b' : b, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: ada ? AppColors.green : AppColors.muted)),
                  );
                }).toList(),
              ),
              if (_expanded) ...[
                const SizedBox(height: 12),
                const Divider(color: AppColors.border),
                const SizedBox(height: 8),
                const Text('Cara Membuat:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                ...r.langkah.asMap().entries.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(width: 22, height: 22, decoration: const BoxDecoration(color: AppColors.greenLight, shape: BoxShape.circle), child: Center(child: Text('${e.key + 1}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: AppColors.green)))),
                      const SizedBox(width: 10),
                      Expanded(child: Text(e.value, style: const TextStyle(fontSize: 12, height: 1.5))),
                    ],
                  ),
                )),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${r.nama} ditambahkan ke list belanja!'), backgroundColor: AppColors.green),
                    ),
                    icon: const Icon(Icons.add_shopping_cart_rounded, size: 16),
                    label: const Text('Tambah Bahan ke List Belanja'),
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 11), textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String text;
  final Color color, textColor;
  const _Tag(this.text, {required this.color, required this.textColor});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(6)),
      child: Text(text, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: textColor)),
    );
  }
}
