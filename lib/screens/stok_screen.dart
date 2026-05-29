// lib/screens/stok_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../utils/theme.dart';
import '../widgets/bottom_sheet_form.dart';
import 'scanner_screen.dart';

class StokScreen extends StatefulWidget {
  const StokScreen({super.key});
  @override
  State<StokScreen> createState() => _StokScreenState();
}

class _StokScreenState extends State<StokScreen> {
  String _filter = 'Semua';

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<StokProvider>();
    final filtered = _filter == 'Semua'
        ? prov.items
        : _filter == 'Hampir Habis'
            ? prov.hampirHabis
            : prov.segeraBeli;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Stok Dapur'),
        actions: [
          TextButton(
            onPressed: () => _showTambah(context, prov),
            child: const Text('+ Tambah', style: TextStyle(color: AppColors.green, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Tombol Scan Barcode ──────────────────────────────
          _ScanButton(onScan: (hasil) => _prosesHasilScan(context, prov, hasil)),
          const SizedBox(height: 12),

          // ── Alert segera beli ────────────────────────────────
          if (prov.segeraBeli.isNotEmpty) ...[
            _AlertBox(items: prov.segeraBeli),
            const SizedBox(height: 12),
          ],

          // ── Filter chips ─────────────────────────────────────
          _FilterRow(selected: _filter, onChanged: (v) => setState(() => _filter = v)),
          const SizedBox(height: 12),

          // ── Grid stok ────────────────────────────────────────
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.0,
            ),
            itemCount: filtered.length,
            itemBuilder: (_, i) => _StokCard(item: filtered[i], onHapus: () => prov.hapus(filtered[i].id)),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // Proses hasil scan barcode
  void _prosesHasilScan(BuildContext context, StokProvider prov, Map<String, dynamic> hasil) {
    final ditemukan = hasil['ditemukan'] as bool;

    if (ditemukan) {
      // Produk ditemukan di database lokal → langsung tambah ke stok
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(children: [
            const Text('✅ ', style: TextStyle(fontSize: 20)),
            const Text('Produk Ditemukan!', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          ]),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: AppColors.greenLight, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  children: [
                    Text(hasil['emoji'], style: const TextStyle(fontSize: 28)),
                    const SizedBox(width: 12),
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(hasil['nama'], style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                        Text(hasil['qty'], style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                        Text('Kode: ${hasil['kode']}', style: const TextStyle(fontSize: 10, color: AppColors.muted)),
                      ],
                    )),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const Text('Tambahkan ke stok dapur?', style: TextStyle(fontSize: 13)),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () {
                prov.tambah(nama: hasil['nama'], emoji: hasil['emoji'], qty: hasil['qty']);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('✓ ${hasil['nama']} ditambahkan ke stok!'), backgroundColor: AppColors.green),
                );
              },
              child: const Text('Tambah ke Stok'),
            ),
          ],
        ),
      );
    } else {
      // Produk tidak dikenal → buka form manual dengan kode sudah terisi
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => _TambahStokSheet(prov: prov, namaAwal: hasil['nama']),
      );
    }
  }

  void _showTambah(BuildContext context, StokProvider prov) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _TambahStokSheet(prov: prov),
    );
  }
}

// ── Scan Button ───────────────────────────────────────────────────────────────
class _ScanButton extends StatelessWidget {
  final Function(Map<String, dynamic>) onScan;
  const _ScanButton({required this.onScan});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () async {
        final hasil = await Navigator.push<Map<String, dynamic>>(
          context,
          MaterialPageRoute(builder: (_) => const ScannerScreen()),
        );
        if (hasil != null && context.mounted) {
          onScan(hasil);
        }
      },
      icon: const Icon(Icons.qr_code_scanner_rounded),
      label: const Text('Scan Barcode Produk'),
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(double.infinity, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}

// ── Alert Box ─────────────────────────────────────────────────────────────────
class _AlertBox extends StatelessWidget {
  final List<StokItem> items;
  const _AlertBox({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.amberLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.amber.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('⚠ Perlu Dibeli Segera', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: AppColors.amber)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6, runSpacing: 6,
            children: items.map((i) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.amber.withOpacity(0.3))),
              child: Text('${i.emoji} ${i.nama}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.amber)),
            )).toList(),
          ),
        ],
      ),
    );
  }
}

// ── Filter Row ────────────────────────────────────────────────────────────────
class _FilterRow extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;
  const _FilterRow({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: ['Semua', 'Hampir Habis', 'Segera Beli'].map((f) {
        final isActive = selected == f;
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: GestureDetector(
            onTap: () => onChanged(f),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isActive ? AppColors.green : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: isActive ? AppColors.green : AppColors.border),
              ),
              child: Text(f, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: isActive ? Colors.white : AppColors.muted)),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ── Stok Card ─────────────────────────────────────────────────────────────────
class _StokCard extends StatelessWidget {
  final StokItem item;
  final VoidCallback onHapus;
  const _StokCard({required this.item, required this.onHapus});

  Color get _barColor {
    if (item.status == StatusStok.segeraBeli) return AppColors.red;
    if (item.status == StatusStok.hampirHabis) return AppColors.amber;
    return AppColors.green;
  }

  Color get _badgeBg {
    if (item.status == StatusStok.segeraBeli) return AppColors.redLight;
    if (item.status == StatusStok.hampirHabis) return AppColors.amberLight;
    return AppColors.greenLight;
  }

  Color get _badgeText {
    if (item.status == StatusStok.segeraBeli) return AppColors.red;
    if (item.status == StatusStok.hampirHabis) return AppColors.amber;
    return AppColors.green;
  }

  String get _badgeLabel {
    if (item.status == StatusStok.segeraBeli) return 'Segera Beli!';
    if (item.status == StatusStok.hampirHabis) return 'Hampir Habis';
    return 'Aman';
  }

  String get _expStr {
    if (item.kadaluarsa == null) return '';
    final d = item.kadaluarsa!;
    const bulan = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    return 'Exp: ${d.day} ${bulan[d.month]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: () => showDialog(
        context: context,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('Hapus ${item.nama}?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () { onHapus(); Navigator.pop(context); },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.red),
              child: const Text('Hapus'),
            ),
          ],
        ),
      ),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.emoji, style: const TextStyle(fontSize: 26)),
              const SizedBox(height: 6),
              Text(item.nama, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800), maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(item.qty, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
              const Spacer(),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(value: item.persentase, backgroundColor: AppColors.bg, valueColor: AlwaysStoppedAnimation(_barColor), minHeight: 5),
              ),
              const SizedBox(height: 5),
              if (_expStr.isNotEmpty)
                Text(_expStr, style: const TextStyle(fontSize: 9, color: AppColors.muted)),
              const SizedBox(height: 3),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(color: _badgeBg, borderRadius: BorderRadius.circular(6)),
                child: Text(_badgeLabel, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: _badgeText)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Tambah Stok Sheet ─────────────────────────────────────────────────────────
class _TambahStokSheet extends StatefulWidget {
  final StokProvider prov;
  final String? namaAwal;
  const _TambahStokSheet({required this.prov, this.namaAwal});
  @override
  State<_TambahStokSheet> createState() => _TambahStokSheetState();
}

class _TambahStokSheetState extends State<_TambahStokSheet> {
  late TextEditingController _namaCtrl;
  final _qtyCtrl = TextEditingController();
  String _emoji = '🥬';
  DateTime? _exp;

  final _emojis = ['🥬', '🍗', '🥚', '🍚', '🫙', '🧄', '🧅', '🥛', '🍖', '🌿', '🫑', '🥦', '🌽', '🍠', '🫘'];

  @override
  void initState() {
    super.initState();
    _namaCtrl = TextEditingController(text: widget.namaAwal ?? '');
  }

  @override
  Widget build(BuildContext context) {
    return FormBottomSheet(
      title: 'Tambah Stok Dapur',
      children: [
        const Text('PILIH EMOJI', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.muted, letterSpacing: 0.5)),
        const SizedBox(height: 8),
        SizedBox(
          height: 44,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _emojis.length,
            itemBuilder: (_, i) => GestureDetector(
              onTap: () => setState(() => _emoji = _emojis[i]),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _emoji == _emojis[i] ? AppColors.greenLight : AppColors.bg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _emoji == _emojis[i] ? AppColors.green : AppColors.border),
                ),
                child: Text(_emojis[i], style: const TextStyle(fontSize: 20)),
              ),
            ),
          ),
        ),
        const SizedBox(height: 13),
        Row(children: [
          Expanded(child: AppFormField(label: 'Nama Bahan', ctrl: _namaCtrl, hint: 'cth: Tepung Terigu')),
          const SizedBox(width: 10),
          Expanded(child: AppFormField(label: 'Jumlah', ctrl: _qtyCtrl, hint: '1 kg')),
        ]),
        const SizedBox(height: 13),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('TANGGAL KADALUARSA', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.muted, letterSpacing: 0.5)),
            const SizedBox(height: 5),
            GestureDetector(
              onTap: () async {
                final picked = await showDatePicker(context: context, initialDate: DateTime.now().add(const Duration(days: 30)), firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 365 * 3)));
                if (picked != null) setState(() => _exp = picked);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_month_outlined, size: 16, color: AppColors.muted),
                    const SizedBox(width: 8),
                    Text(
                      _exp != null ? '${_exp!.day}/${_exp!.month}/${_exp!.year}' : 'Pilih tanggal kadaluarsa',
                      style: TextStyle(fontSize: 14, color: _exp != null ? AppColors.textDark : AppColors.muted),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              if (_namaCtrl.text.trim().isEmpty) return;
              widget.prov.tambah(nama: _namaCtrl.text.trim(), emoji: _emoji, qty: _qtyCtrl.text.isNotEmpty ? _qtyCtrl.text : '1 pcs', kadaluarsa: _exp);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('✓ ${_namaCtrl.text} ditambahkan ke stok!'), backgroundColor: AppColors.green),
              );
            },
            child: const Text('Simpan Stok'),
          ),
        ),
      ],
    );
  }
}
