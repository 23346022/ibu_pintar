// lib/screens/belanja_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../utils/theme.dart';
import '../widgets/bottom_sheet_form.dart';

class BelanjaScreen extends StatelessWidget {
  const BelanjaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<BelanjaProvider>();

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('List Belanja'),
        actions: [
          if (prov.sudahDibeli > 0)
            TextButton(
              onPressed: () => _confirmClear(context, prov),
              child: const Text('Bersihkan', style: TextStyle(color: AppColors.coral, fontWeight: FontWeight.w700)),
            ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(44),
          child: _KategoriFilter(selected: prov.filterKategori, onChanged: prov.setFilter),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: prov.filtered.isEmpty
                ? _EmptyState()
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: prov.filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (ctx, i) => _BelanjaCard(item: prov.filtered[i]),
                  ),
          ),
          _SummaryBar(prov: prov),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showTambahForm(context, prov),
        backgroundColor: AppColors.green,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Tambah Item', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
      ),
    );
  }

  void _confirmClear(BuildContext context, BelanjaProvider prov) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Bersihkan List?', style: TextStyle(fontWeight: FontWeight.w800)),
        content: Text('Hapus ${prov.sudahDibeli} item yang sudah dibeli?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () { prov.clearSudahDibeli(); Navigator.pop(context); },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _showTambahForm(BuildContext context, BelanjaProvider prov) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _TambahBelanjaSheet(prov: prov),
    );
  }
}

// ─── Kategori Filter ──────────────────────────────────────────────────────────
class _KategoriFilter extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;
  const _KategoriFilter({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    const cats = ['Semua', 'Makanan', 'Minuman', 'Bumbu', 'Rumah Tangga'];
    return Container(
      color: Colors.white,
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        itemCount: cats.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final isActive = selected == cats[i];
          return GestureDetector(
            onTap: () => onChanged(cats[i]),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: isActive ? AppColors.green : AppColors.bg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: isActive ? AppColors.green : AppColors.border),
              ),
              child: Text(
                cats[i],
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isActive ? Colors.white : AppColors.muted,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─── Belanja Card ─────────────────────────────────────────────────────────────
class _BelanjaCard extends StatelessWidget {
  final BelanjaItem item;
  const _BelanjaCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final prov = context.read<BelanjaProvider>();
    return Dismissible(
      key: Key(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(color: AppColors.red, borderRadius: BorderRadius.circular(14)),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white, size: 22),
      ),
      onDismissed: (_) => prov.hapus(item.id),
      child: AnimatedOpacity(
        opacity: item.sudahDibeli ? 0.45 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => prov.toggle(item.id),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 26, height: 26,
                    decoration: BoxDecoration(
                      color: item.sudahDibeli ? AppColors.green : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.green, width: 2),
                    ),
                    child: item.sudahDibeli
                        ? const Icon(Icons.check_rounded, color: Colors.white, size: 15)
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.nama,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          decoration: item.sudahDibeli ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.greenLight,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(item.kategori, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.green)),
                          ),
                          const SizedBox(width: 8),
                          Text(item.qty, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                        ],
                      ),
                    ],
                  ),
                ),
                Text(
                  item.harga > 0 ? Fmt.rupiahFull(item.harga) : '-',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.green),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Summary Bar ─────────────────────────────────────────────────────────────
class _SummaryBar extends StatelessWidget {
  final BelanjaProvider prov;
  const _SummaryBar({required this.prov});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total Estimasi Belanja',
                      style: TextStyle(fontSize: 12, color: AppColors.green, fontWeight: FontWeight.w700)),
                  Text('${prov.belumDibeli} item belum dibeli',
                      style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                ],
              ),
              Text(
                Fmt.rupiahFull(prov.totalEstimasi),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.greenDark),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('List belanja siap! Selamat berbelanja 🛒'), backgroundColor: AppColors.green),
              ),
              icon: const Icon(Icons.shopping_cart_checkout_rounded),
              label: const Text('Mulai Belanja'),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Empty State ─────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('🛒', style: TextStyle(fontSize: 56)),
          const SizedBox(height: 16),
          const Text('List belanja kosong', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textDark)),
          const SizedBox(height: 6),
          const Text('Tap tombol + untuk tambah item', style: TextStyle(fontSize: 13, color: AppColors.muted)),
        ],
      ),
    );
  }
}

// ─── Tambah Belanja Sheet ─────────────────────────────────────────────────────
class _TambahBelanjaSheet extends StatefulWidget {
  final BelanjaProvider prov;
  const _TambahBelanjaSheet({required this.prov});
  @override
  State<_TambahBelanjaSheet> createState() => _TambahBelanjaSheetState();
}

class _TambahBelanjaSheetState extends State<_TambahBelanjaSheet> {
  final _namaCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController();
  final _hargaCtrl = TextEditingController();
  String _kategori = 'Makanan';

  @override
  Widget build(BuildContext context) {
    return FormBottomSheet(
      title: 'Tambah Item Belanja',
      children: [
        AppFormField(label: 'Nama Produk', ctrl: _namaCtrl, hint: 'cth: Beras 5kg'),
        const SizedBox(height: 13),
        Row(children: [
          Expanded(child: AppFormField(label: 'Qty', ctrl: _qtyCtrl, hint: '1 kg')),
          const SizedBox(width: 10),
          Expanded(child: AppFormField(label: 'Harga Estimasi (Rp)', ctrl: _hargaCtrl, hint: '75000', keyboard: TextInputType.number)),
        ]),
        const SizedBox(height: 13),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('KATEGORI', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.muted, letterSpacing: 0.5)),
            const SizedBox(height: 5),
            DropdownButtonFormField<String>(
              value: _kategori,
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.bg,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
              ),
              items: ['Makanan', 'Minuman', 'Bumbu', 'Rumah Tangga']
                  .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                  .toList(),
              onChanged: (v) => setState(() => _kategori = v!),
            ),
          ],
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              if (_namaCtrl.text.trim().isEmpty) return;
              widget.prov.tambah(
                nama: _namaCtrl.text.trim(),
                qty: _qtyCtrl.text.isNotEmpty ? _qtyCtrl.text : '1 pcs',
                harga: double.tryParse(_hargaCtrl.text) ?? 0,
                kategori: _kategori,
              );
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('✓ ${_namaCtrl.text} ditambahkan!'), backgroundColor: AppColors.green),
              );
            },
            child: const Text('Tambah ke List'),
          ),
        ),
      ],
    );
  }
}
