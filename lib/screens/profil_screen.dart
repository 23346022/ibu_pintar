// lib/screens/profil_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../providers/auth_provider.dart';
import '../utils/theme.dart';
import '../widgets/bottom_sheet_form.dart';
import 'login_screen.dart';

class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final budget = context.watch<BudgetProvider>();
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    String inisial = 'IP';
    if (user != null && user.nama.isNotEmpty) {
      final parts = user.nama.trim().split(' ');
      inisial = parts.length >= 2
          ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
          : user.nama.substring(0, user.nama.length >= 2 ? 2 : 1).toUpperCase();
    }

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: ListView(
        children: [
          // ── Header ──────────────────────────────────────────
          Container(
            padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 24, bottom: 24, left: 20, right: 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [AppColors.greenDark, AppColors.green]),
            ),
            child: Column(
              children: [
                Container(
                  width: 72, height: 72,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withOpacity(0.35), width: 3),
                  ),
                  child: Center(child: Text(inisial, style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900))),
                ),
                const SizedBox(height: 10),
                Text(user?.nama ?? 'Ibu Pintar',
                    style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                    textAlign: TextAlign.center),
                const SizedBox(height: 3),
                Text(user?.email ?? '', style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12)),
                if ((user?.kota ?? '').isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.location_on_rounded, color: Colors.white.withOpacity(0.75), size: 12),
                      const SizedBox(width: 3),
                      Text(user!.kota, style: TextStyle(color: Colors.white.withOpacity(0.75), fontSize: 11)),
                    ],
                  ),
                ],
              ],
            ),
          ),

          // ── Stats ────────────────────────────────────────────
          Row(
            children: const [
              _StatTile('Rp 480rb', 'Dihemat\nBulan Ini', AppColors.green),
              _StatTile('23', 'Belanja\nDicatat', AppColors.amber),
              _StatTile('18', 'Resep\nDibuat', AppColors.purple),
            ],
          ),

          const SizedBox(height: 16),

          // ── Achievement ──────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: AppColors.greenLight,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.green.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(color: AppColors.green.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.emoji_events_rounded, color: AppColors.green, size: 22),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Bulan ini kamu hemat Rp 480.000!',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.green)),
                        SizedBox(height: 3),
                        Text('Lebih hemat 24% dari bulan lalu. Luar biasa! 💪',
                            style: TextStyle(fontSize: 11, color: AppColors.muted)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ── Menu ─────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(bottom: 10, left: 2),
                  child: Text('PENGATURAN', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppColors.muted, letterSpacing: 0.8)),
                ),

                _MenuItem(
                  icon: Icons.account_balance_wallet_rounded,
                  iconBg: AppColors.greenLight,
                  iconColor: AppColors.green,
                  title: 'Atur Budget Bulanan',
                  sub: 'Set limit per kategori pengeluaran',
                  onTap: () => _showBudgetSettings(context, budget),
                ),
                const SizedBox(height: 8),
                _MenuItem(
                  icon: Icons.notifications_rounded,
                  iconBg: AppColors.amberLight,
                  iconColor: AppColors.amber,
                  title: 'Pengaturan Notifikasi',
                  sub: 'Reminder stok habis & budget limit',
                  onTap: () => _showNotifikasiSettings(context),
                ),
                const SizedBox(height: 8),
                _MenuItem(
                  icon: Icons.download_rounded,
                  iconBg: AppColors.purpleLight,
                  iconColor: AppColors.purple,
                  title: 'Export Laporan',
                  sub: 'Download rekap bulanan ke Excel/PDF',
                  onTap: () => _showExportDialog(context),
                ),
                const SizedBox(height: 8),
                _MenuItem(
                  icon: Icons.cloud_sync_rounded,
                  iconBg: AppColors.greenLight,
                  iconColor: AppColors.green,
                  title: 'Sinkronisasi Cloud',
                  sub: 'Firebase · Terakhir sync 2 menit lalu',
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: AppColors.greenLight, borderRadius: BorderRadius.circular(8)),
                    child: const Text('Aktif', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.green)),
                  ),
                  onTap: () => _showSyncDialog(context),
                ),
                const SizedBox(height: 8),
                _MenuItem(
                  icon: Icons.family_restroom_rounded,
                  iconBg: AppColors.coralLight,
                  iconColor: AppColors.coral,
                  title: 'Akun Keluarga',
                  sub: 'Bagikan akses ke anggota keluarga',
                  onTap: () => _showAkunKeluarga(context),
                ),

                const SizedBox(height: 16),
                const Padding(
                  padding: EdgeInsets.only(bottom: 10, left: 2),
                  child: Text('LAINNYA', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppColors.muted, letterSpacing: 0.8)),
                ),

                _MenuItem(
                  icon: Icons.info_rounded,
                  iconBg: AppColors.bg,
                  iconColor: AppColors.muted,
                  title: 'Tentang Aplikasi',
                  sub: 'IbuPintar v1.0.0 · Flutter + Provider',
                  onTap: () => _showAbout(context),
                ),
                const SizedBox(height: 8),
                _MenuItem(
                  icon: Icons.help_rounded,
                  iconBg: AppColors.bg,
                  iconColor: AppColors.muted,
                  title: 'Bantuan & FAQ',
                  sub: 'Panduan penggunaan aplikasi',
                  onTap: () => _showBantuan(context),
                ),

                const SizedBox(height: 20),

                // ── Logout Button ──────────────────────────────
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _konfirmasiLogout(context, auth),
                    icon: const Icon(Icons.logout_rounded, color: AppColors.red, size: 18),
                    label: const Text('Keluar dari Akun',
                        style: TextStyle(color: AppColors.red, fontWeight: FontWeight.w800, fontSize: 14)),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: AppColors.red),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Center(
                  child: Text('IbuPintar v1.0.0 · Dibuat dengan ❤️ Flutter',
                      style: TextStyle(fontSize: 11, color: AppColors.muted)),
                ),
                const SizedBox(height: 28),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Dialog & Sheet Handlers ──────────────────────────────────────────────────

  void _showBudgetSettings(BuildContext context, BudgetProvider prov) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _BudgetSettingsSheet(prov: prov),
    );
  }

  void _showNotifikasiSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _NotifikasiSheet(),
    );
  }

  void _showExportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(children: [
          Icon(Icons.download_rounded, color: AppColors.purple),
          SizedBox(width: 10),
          Text('Export Laporan', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        ]),
        content: const Text('Pilih format laporan yang ingin kamu download:'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          OutlinedButton.icon(
            onPressed: () { Navigator.pop(context); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Export Excel segera tersedia di versi Pro!'), backgroundColor: AppColors.amber)); },
            icon: const Icon(Icons.table_chart_rounded, size: 16),
            label: const Text('Excel'),
          ),
          ElevatedButton.icon(
            onPressed: () { Navigator.pop(context); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Export PDF segera tersedia di versi Pro!'), backgroundColor: AppColors.amber)); },
            icon: const Icon(Icons.picture_as_pdf_rounded, size: 16),
            label: const Text('PDF'),
          ),
        ],
      ),
    );
  }

  void _showSyncDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(children: [
          Icon(Icons.cloud_sync_rounded, color: AppColors.green),
          SizedBox(width: 10),
          Text('Sinkronisasi Cloud', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        ]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SyncRow(Icons.check_circle_rounded, 'Data Belanja', 'Tersinkronisasi', AppColors.green),
            const SizedBox(height: 8),
            _SyncRow(Icons.check_circle_rounded, 'Data Budget', 'Tersinkronisasi', AppColors.green),
            const SizedBox(height: 8),
            _SyncRow(Icons.check_circle_rounded, 'Stok Dapur', 'Tersinkronisasi', AppColors.green),
            const SizedBox(height: 12),
            Text('Terakhir sync: 2 menit lalu', style: TextStyle(fontSize: 12, color: AppColors.muted)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup')),
          ElevatedButton.icon(
            onPressed: () { Navigator.pop(context); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✓ Sinkronisasi berhasil!'), backgroundColor: AppColors.green)); },
            icon: const Icon(Icons.sync_rounded, size: 16),
            label: const Text('Sync Sekarang'),
          ),
        ],
      ),
    );
  }

  void _showAkunKeluarga(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FormBottomSheet(
        title: 'Akun Keluarga',
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.greenLight, borderRadius: BorderRadius.circular(12)),
            child: const Row(
              children: [
                Icon(Icons.info_outline_rounded, color: AppColors.green, size: 18),
                SizedBox(width: 10),
                Expanded(child: Text('Bagikan akses ke suami atau anggota keluarga lain untuk kelola keuangan bersama.', style: TextStyle(fontSize: 12, color: AppColors.green))),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text('ANGGOTA SAAT INI', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.muted, letterSpacing: 0.5)),
          const SizedBox(height: 10),
          _AnggotaTile('Kamu (Admin)', Icons.star_rounded, AppColors.amber),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () { Navigator.pop(context); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Link undangan disalin! Bagikan ke keluarga.'), backgroundColor: AppColors.green)); },
              icon: const Icon(Icons.share_rounded, size: 16),
              label: const Text('Undang Anggota Keluarga'),
            ),
          ),
        ],
      ),
    );
  }

  void _showAbout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: AppColors.greenLight, borderRadius: BorderRadius.circular(11)),
            child: const Icon(Icons.shopping_bag_rounded, color: AppColors.green, size: 22),
          ),
          const SizedBox(width: 12),
          const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('IbuPintar', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
            Text('Versi 1.0.0', style: TextStyle(fontSize: 12, color: AppColors.muted)),
          ]),
        ]),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Aplikasi manajemen belanja dan budget rumah tangga untuk ibu pintar Indonesia.', style: TextStyle(fontSize: 13, height: 1.5)),
            SizedBox(height: 12),
            Text('Tech Stack:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
            SizedBox(height: 4),
            Text('• Flutter + Dart\n• Provider (State Management)\n• SharedPreferences (Local DB)\n• fl_chart (Grafik)\n• Firebase (Cloud - coming soon)', style: TextStyle(fontSize: 12, color: AppColors.muted, height: 1.6)),
            SizedBox(height: 10),
            Text('© 2025 IbuPintar. All rights reserved.', style: TextStyle(fontSize: 11, color: AppColors.muted)),
          ],
        ),
        actions: [
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup')),
        ],
      ),
    );
  }

  void _showBantuan(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FormBottomSheet(
        title: 'Bantuan & FAQ',
        children: [
          _FaqItem('Bagaimana cara tambah item belanja?', 'Buka tab Belanja → tekan tombol + di pojok kanan bawah → isi nama, qty, harga, dan kategori.'),
          const SizedBox(height: 10),
          _FaqItem('Cara mencatat pengeluaran?', 'Buka tab Budget → tekan "+ Catat" di kanan atas → isi keterangan, jumlah, dan pilih kategori.'),
          const SizedBox(height: 10),
          _FaqItem('Bagaimana cara ubah limit budget?', 'Di tab Budget, tekan ikon ✏️ di sebelah kanan nama kategori → ubah nominal limit.'),
          const SizedBox(height: 10),
          _FaqItem('Cara tambah stok dapur baru?', 'Buka tab Stok → tekan "+ Tambah" → pilih emoji, isi nama bahan, jumlah, dan tanggal kadaluarsa.'),
          const SizedBox(height: 10),
          _FaqItem('Kenapa nama di beranda tidak sesuai?', 'Nama diambil dari data akun saat daftar. Pastikan kamu login dengan akun yang benar.'),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Mengerti'),
            ),
          ),
        ],
      ),
    );
  }

  void _konfirmasiLogout(BuildContext context, AuthProvider auth) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Keluar dari Akun?', style: TextStyle(fontWeight: FontWeight.w800)),
        content: const Text('Kamu akan keluar dari IbuPintar. Data lokal tetap tersimpan di perangkat.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal', style: TextStyle(color: AppColors.muted))),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await auth.logout();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.red),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }
}

// ── Helpers ──────────────────────────────────────────────────────────────────

Widget _SyncRow(IconData icon, String label, String status, Color color) {
  return Row(
    children: [
      Icon(icon, color: color, size: 16),
      const SizedBox(width: 8),
      Expanded(child: Text(label, style: const TextStyle(fontSize: 12))),
      Text(status, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w700)),
    ],
  );
}

Widget _AnggotaTile(String nama, IconData icon, Color color) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
    child: Row(
      children: [
        Container(width: 36, height: 36, decoration: BoxDecoration(color: AppColors.greenLight, shape: BoxShape.circle), child: const Icon(Icons.person_rounded, color: AppColors.green, size: 18)),
        const SizedBox(width: 12),
        Expanded(child: Text(nama, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700))),
        Icon(icon, color: color, size: 16),
      ],
    ),
  );
}

Widget _FaqItem(String q, String a) {
  return Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.help_rounded, color: AppColors.green, size: 15),
          const SizedBox(width: 6),
          Expanded(child: Text(q, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800))),
        ]),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: 21),
          child: Text(a, style: const TextStyle(fontSize: 12, color: AppColors.muted, height: 1.5)),
        ),
      ],
    ),
  );
}

// ── Widgets ───────────────────────────────────────────────────────────────────

class _StatTile extends StatelessWidget {
  final String value, label;
  final Color color;
  const _StatTile(this.value, this.label, this.color);
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: const BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: AppColors.border))),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: color)),
            const SizedBox(height: 3),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, color: AppColors.muted, height: 1.3)),
          ],
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final Color iconBg, iconColor;
  final String title, sub;
  final VoidCallback onTap;
  final Widget? trailing;
  const _MenuItem({required this.icon, required this.iconBg, required this.iconColor, required this.title, required this.sub, required this.onTap, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 40, height: 40,
          decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        title: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
        subtitle: Text(sub, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
        trailing: trailing ?? const Icon(Icons.chevron_right_rounded, color: AppColors.muted, size: 20),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}

class _NotifikasiSheet extends StatefulWidget {
  const _NotifikasiSheet();
  @override
  State<_NotifikasiSheet> createState() => _NotifikasiSheetState();
}

class _NotifikasiSheetState extends State<_NotifikasiSheet> {
  bool _stokHabis = true;
  bool _budgetLimit = true;
  bool _kadaluarsa = true;
  bool _tipsHarian = false;

  @override
  Widget build(BuildContext context) {
    return FormBottomSheet(
      title: 'Pengaturan Notifikasi',
      children: [
        _NotifTile('Reminder Stok Hampir Habis', 'Notifikasi saat stok dapur menipis', _stokHabis, (v) => setState(() => _stokHabis = v)),
        const Divider(color: AppColors.border),
        _NotifTile('Peringatan Budget Limit', 'Notifikasi saat pengeluaran mendekati limit', _budgetLimit, (v) => setState(() => _budgetLimit = v)),
        const Divider(color: AppColors.border),
        _NotifTile('Reminder Kadaluarsa', 'Notifikasi 3 hari sebelum bahan kadaluarsa', _kadaluarsa, (v) => setState(() => _kadaluarsa = v)),
        const Divider(color: AppColors.border),
        _NotifTile('Tips Hemat Harian', 'Kirim tips hemat setiap pagi', _tipsHarian, (v) => setState(() => _tipsHarian = v)),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✓ Pengaturan notifikasi disimpan!'), backgroundColor: AppColors.green));
            },
            child: const Text('Simpan Pengaturan'),
          ),
        ),
      ],
    );
  }

  Widget _NotifTile(String title, String sub, bool value, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                Text(sub, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged, activeColor: AppColors.green),
        ],
      ),
    );
  }
}

class _BudgetSettingsSheet extends StatefulWidget {
  final BudgetProvider prov;
  const _BudgetSettingsSheet({required this.prov});
  @override
  State<_BudgetSettingsSheet> createState() => _BudgetSettingsSheetState();
}

class _BudgetSettingsSheetState extends State<_BudgetSettingsSheet> {
  late List<TextEditingController> _ctrls;

  @override
  void initState() {
    super.initState();
    _ctrls = widget.prov.kategoris.map((k) => TextEditingController(text: k.limit.toStringAsFixed(0))).toList();
  }

  @override
  void dispose() {
    for (final c in _ctrls) c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FormBottomSheet(
      title: 'Atur Budget Bulanan',
      children: [
        ...widget.prov.kategoris.asMap().entries.map((e) => Padding(
              padding: const EdgeInsets.only(bottom: 13),
              child: AppFormField(label: '${e.value.emoji} ${e.value.nama} (Rp)', ctrl: _ctrls[e.key], hint: '1200000', keyboard: TextInputType.number),
            )),
        const SizedBox(height: 5),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              for (int i = 0; i < widget.prov.kategoris.length; i++) {
                widget.prov.updateLimit(widget.prov.kategoris[i].nama, double.tryParse(_ctrls[i].text) ?? widget.prov.kategoris[i].limit);
              }
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✓ Budget berhasil disimpan!'), backgroundColor: AppColors.green));
            },
            child: const Text('Simpan Budget'),
          ),
        ),
      ],
    );
  }
}
