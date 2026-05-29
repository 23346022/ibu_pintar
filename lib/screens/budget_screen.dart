// lib/screens/budget_screen.dart
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../utils/theme.dart';
import '../widgets/bottom_sheet_form.dart';

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<BudgetProvider>();
    final over = prov.overBudgetList;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Budget Mei 2025'),
        actions: [
          TextButton(
            onPressed: () => _showTambahTransaksi(context, prov),
            child: const Text('+ Catat', style: TextStyle(color: AppColors.green, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Overview card
          _OverviewCard(prov: prov),
          if (over.isNotEmpty) ...[
            const SizedBox(height: 12),
            _AlertCard(overList: over),
          ],
          const SizedBox(height: 16),
          // Pie chart
          _PieChartCard(prov: prov),
          const SizedBox(height: 16),
          // Per kategori
          const _SectionTitle('Per Kategori'),
          const SizedBox(height: 10),
          ...prov.kategoris.map((k) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _KategoriCard(kategori: k, onEditLimit: () => _showEditLimit(context, prov, k)),
              )),
          const SizedBox(height: 8),
          const _SectionTitle('Transaksi Terbaru'),
          const SizedBox(height: 10),
          ...prov.transaksis.take(10).map((t) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _TransaksiCard(t: t),
              )),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  void _showTambahTransaksi(BuildContext context, BudgetProvider prov) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _TambahTransaksiSheet(prov: prov),
    );
  }

  void _showEditLimit(BuildContext context, BudgetProvider prov, BudgetKategori k) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditLimitSheet(prov: prov, kategori: k),
    );
  }
}

// ─── Overview Card ────────────────────────────────────────────────────────────
class _OverviewCard extends StatelessWidget {
  final BudgetProvider prov;
  const _OverviewCard({required this.prov});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [AppColors.greenDark, AppColors.green]),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _StatBox(val: Fmt.rupiah(prov.totalBudget), lbl: 'Total Budget'),
              const SizedBox(width: 8),
              _StatBox(val: Fmt.rupiah(prov.totalTerpakai), lbl: 'Terpakai', valColor: AppColors.greenMid),
              const SizedBox(width: 8),
              _StatBox(val: Fmt.rupiah(prov.totalSisa), lbl: 'Sisa'),
            ],
          ),
          const SizedBox(height: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${(prov.persentaseGlobal * 100).toStringAsFixed(0)}% terpakai',
                      style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 11)),
                  Text('Rp ${(prov.totalBudget - prov.totalTerpakai).toStringAsFixed(0)} sisa',
                      style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 11)),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: prov.persentaseGlobal,
                  backgroundColor: Colors.white.withOpacity(0.2),
                  valueColor: const AlwaysStoppedAnimation(Colors.white),
                  minHeight: 8,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String val, lbl;
  final Color valColor;
  const _StatBox({required this.val, required this.lbl, this.valColor = Colors.white});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.13),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.15)),
        ),
        child: Column(
          children: [
            Text(val, style: TextStyle(color: valColor, fontSize: 15, fontWeight: FontWeight.w900)),
            const SizedBox(height: 2),
            Text(lbl, style: TextStyle(color: Colors.white.withOpacity(0.75), fontSize: 9)),
          ],
        ),
      ),
    );
  }
}

// ─── Alert Card ───────────────────────────────────────────────────────────────
class _AlertCard extends StatelessWidget {
  final List<BudgetKategori> overList;
  const _AlertCard({required this.overList});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.redLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.red.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Text('⚠️', style: TextStyle(fontSize: 18)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '${overList.map((k) => k.nama).join(", ")} hampir/melebihi budget!',
              style: const TextStyle(fontSize: 12, color: AppColors.red, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Pie Chart Card ───────────────────────────────────────────────────────────
class _PieChartCard extends StatelessWidget {
  final BudgetProvider prov;
  const _PieChartCard({required this.prov});

  static const _colors = [AppColors.green, AppColors.amber, AppColors.purple, AppColors.coral];

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Distribusi Pengeluaran',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            Row(
              children: [
                SizedBox(
                  width: 130, height: 130,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 3,
                      centerSpaceRadius: 36,
                      sections: prov.kategoris.asMap().entries.map((e) {
                        final pct = prov.totalTerpakai > 0 ? (e.value.terpakai / prov.totalTerpakai) * 100 : 0.0;
                        return PieChartSectionData(
                          value: e.value.terpakai,
                          color: _colors[e.key % _colors.length],
                          radius: 30,
                          title: '${pct.toStringAsFixed(0)}%',
                          titleStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.white),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: prov.kategoris.asMap().entries.map((e) {
                      final pct = prov.totalTerpakai > 0 ? (e.value.terpakai / prov.totalTerpakai * 100).toStringAsFixed(0) : '0';
                      final color = _colors[e.key % _colors.length];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 9),
                        child: Row(
                          children: [
                            Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                            const SizedBox(width: 8),
                            Expanded(child: Text(e.value.nama, style: const TextStyle(fontSize: 11, color: AppColors.muted))),
                            Text('$pct%', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: color)),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Kategori Card ────────────────────────────────────────────────────────────
class _KategoriCard extends StatelessWidget {
  final BudgetKategori kategori;
  final VoidCallback onEditLimit;
  const _KategoriCard({required this.kategori, required this.onEditLimit});

  Color get _barColor {
    if (kategori.persentase >= 1.0) return AppColors.red;
    if (kategori.persentase >= 0.8) return AppColors.amber;
    return AppColors.green;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 38, height: 38,
                  decoration: BoxDecoration(
                    color: kategori.overBudget ? AppColors.redLight : AppColors.greenLight,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Center(child: Text(kategori.emoji, style: const TextStyle(fontSize: 17))),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(kategori.nama, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800))),
                Text(
                  '${(kategori.persentase * 100).toStringAsFixed(0)}%',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: _barColor),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: onEditLimit,
                  child: const Icon(Icons.edit_outlined, size: 16, color: AppColors.muted),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: kategori.persentase,
                backgroundColor: AppColors.bg,
                valueColor: AlwaysStoppedAnimation(_barColor),
                minHeight: 8,
              ),
            ),
            const SizedBox(height: 7),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  kategori.overBudget ? '⚠ Hampir/melebihi budget!' : '${Fmt.rupiahFull(kategori.terpakai)} terpakai',
                  style: TextStyle(
                    fontSize: 11,
                    color: kategori.overBudget ? AppColors.red : AppColors.muted,
                    fontWeight: kategori.overBudget ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
                Text('Limit: ${Fmt.rupiahFull(kategori.limit)}',
                    style: const TextStyle(fontSize: 11, color: AppColors.muted)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Transaksi Card ───────────────────────────────────────────────────────────
class _TransaksiCard extends StatelessWidget {
  final Transaksi t;
  const _TransaksiCard({required this.t});

  String get _emoji {
    if (t.kategori == 'Bahan Makanan') return '🥗';
    if (t.kategori == 'Kebutuhan RT') return '🧹';
    return '🎮';
  }

  Color get _bgColor {
    if (t.kategori == 'Bahan Makanan') return AppColors.greenLight;
    if (t.kategori == 'Kebutuhan RT') return AppColors.amberLight;
    return AppColors.purpleLight;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        child: Row(
          children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(color: _bgColor, borderRadius: BorderRadius.circular(10)),
              child: Center(child: Text(_emoji, style: const TextStyle(fontSize: 16))),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.keterangan, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  Text('${Fmt.tanggal(t.tanggal)} · ${t.kategori}',
                      style: const TextStyle(fontSize: 10, color: AppColors.muted)),
                ],
              ),
            ),
            Text('-${Fmt.rupiahFull(t.jumlah)}',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: AppColors.coral)),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);
  @override
  Widget build(BuildContext context) =>
      Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: AppColors.textDark, letterSpacing: 0.6));
}

// ─── Tambah Transaksi Sheet ───────────────────────────────────────────────────
class _TambahTransaksiSheet extends StatefulWidget {
  final BudgetProvider prov;
  const _TambahTransaksiSheet({required this.prov});
  @override
  State<_TambahTransaksiSheet> createState() => _TambahTransaksiSheetState();
}

class _TambahTransaksiSheetState extends State<_TambahTransaksiSheet> {
  final _namCtrl = TextEditingController();
  final _amtCtrl = TextEditingController();
  String _kat = 'Bahan Makanan';

  @override
  Widget build(BuildContext context) {
    return FormBottomSheet(
      title: 'Catat Pengeluaran',
      children: [
        AppFormField(label: 'Keterangan', ctrl: _namCtrl, hint: 'cth: Beli sayur pasar'),
        const SizedBox(height: 13),
        Row(children: [
          Expanded(child: AppFormField(label: 'Jumlah (Rp)', ctrl: _amtCtrl, hint: '50000', keyboard: TextInputType.number)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('KATEGORI', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.muted, letterSpacing: 0.5)),
                const SizedBox(height: 5),
                DropdownButtonFormField<String>(
                  value: _kat,
                  decoration: InputDecoration(
                    filled: true, fillColor: AppColors.bg,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                  ),
                  items: ['Bahan Makanan', 'Kebutuhan RT', 'Jajan & Hiburan']
                      .map((k) => DropdownMenuItem(value: k, child: Text(k, style: const TextStyle(fontSize: 12))))
                      .toList(),
                  onChanged: (v) => setState(() => _kat = v!),
                ),
              ],
            ),
          ),
        ]),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              if (_namCtrl.text.trim().isEmpty || _amtCtrl.text.isEmpty) return;
              widget.prov.tambahTransaksi(
                keterangan: _namCtrl.text.trim(),
                jumlah: double.tryParse(_amtCtrl.text) ?? 0,
                kategori: _kat,
              );
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('✓ Transaksi dicatat!'), backgroundColor: AppColors.green),
              );
            },
            child: const Text('Simpan Transaksi'),
          ),
        ),
      ],
    );
  }
}

// ─── Edit Limit Sheet ─────────────────────────────────────────────────────────
class _EditLimitSheet extends StatefulWidget {
  final BudgetProvider prov;
  final BudgetKategori kategori;
  const _EditLimitSheet({required this.prov, required this.kategori});
  @override
  State<_EditLimitSheet> createState() => _EditLimitSheetState();
}

class _EditLimitSheetState extends State<_EditLimitSheet> {
  late TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.kategori.limit.toStringAsFixed(0));
  }

  @override
  Widget build(BuildContext context) {
    return FormBottomSheet(
      title: 'Edit Limit ${widget.kategori.nama}',
      children: [
        AppFormField(label: 'Limit Budget (Rp)', ctrl: _ctrl, hint: '1200000', keyboard: TextInputType.number),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              widget.prov.updateLimit(widget.kategori.nama, double.tryParse(_ctrl.text) ?? widget.kategori.limit);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('✓ Budget diperbarui!'), backgroundColor: AppColors.green),
              );
            },
            child: const Text('Simpan Budget'),
          ),
        ),
      ],
    );
  }
}
