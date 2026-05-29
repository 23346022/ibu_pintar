// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../providers/auth_provider.dart';
import '../utils/theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final budget = context.watch<BudgetProvider>();
    final belanja = context.watch<BelanjaProvider>();
    final stok = context.watch<StokProvider>();
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    final jam = DateTime.now().hour;
    String sapa = 'Selamat pagi';
    if (jam >= 11 && jam < 15) sapa = 'Selamat siang';
    else if (jam >= 15 && jam < 18) sapa = 'Selamat sore';
    else if (jam >= 18) sapa = 'Selamat malam';

    String inisial = 'IP';
    String namaUser = 'Ibu Pintar';
    if (user != null && user.nama.isNotEmpty) {
      namaUser = user.nama;
      final parts = user.nama.trim().split(' ');
      inisial = parts.length >= 2
          ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
          : user.nama.substring(0, user.nama.length >= 2 ? 2 : 1).toUpperCase();
    }

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _HomeHeader(budget: budget, sapa: sapa, namaUser: namaUser, inisial: inisial),
          ),
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(18, 20, 18, 0),
            sliver: SliverToBoxAdapter(child: _SectionTitle('Menu Cepat')),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
            sliver: SliverToBoxAdapter(
              child: _QuickGrid(belanja: belanja, stok: stok, budget: budget),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 22, 18, 10),
            sliver: SliverToBoxAdapter(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const _SectionTitle('Aktivitas Terbaru'),
                  GestureDetector(
                    onTap: () {},
                    child: const Text('Lihat semua',
                        style: TextStyle(fontSize: 12, color: AppColors.green, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const _ActivityItem(icon: Icons.eco_rounded, title: 'Sayur & Buah Pasar', date: 'Hari ini, 07:30', amount: '-Rp 95.000', bgColor: AppColors.greenLight, iconColor: AppColors.green),
                const SizedBox(height: 8),
                const _ActivityItem(icon: Icons.bolt_rounded, title: 'Bayar Listrik PLN', date: 'Kemarin, 15:00', amount: '-Rp 350.000', bgColor: AppColors.amberLight, iconColor: AppColors.amber),
                const SizedBox(height: 8),
                const _ActivityItem(icon: Icons.set_meal_rounded, title: 'Ayam Potong & Telur', date: '2 hari lalu', amount: '-Rp 112.000', bgColor: AppColors.greenLight, iconColor: AppColors.green),
                const SizedBox(height: 20),
              ]),
            ),
          ),
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(18, 0, 18, 28),
            sliver: SliverToBoxAdapter(child: _TipCard()),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);
  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: AppColors.textDark, letterSpacing: 0.4));
}

class _HomeHeader extends StatelessWidget {
  final BudgetProvider budget;
  final String sapa, namaUser, inisial;
  const _HomeHeader({required this.budget, required this.sapa, required this.namaUser, required this.inisial});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppColors.greenDark, AppColors.green]),
      ),
      padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 16, left: 20, right: 20, bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$sapa, 👋', style: TextStyle(color: Colors.white.withOpacity(0.82), fontSize: 12)),
                    const SizedBox(height: 3),
                    Text(namaUser,
                        style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
                        overflow: TextOverflow.ellipsis, maxLines: 1),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 42, height: 42,
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(21), border: Border.all(color: Colors.white.withOpacity(0.3))),
                child: Center(child: Text(inisial, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14))),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.14), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white.withOpacity(0.2))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Budget Bulan Ini', style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 11)),
                        const SizedBox(height: 4),
                        Text(Fmt.rupiahFull(budget.totalTerpakai), style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
                      child: Text('${(budget.persentaseGlobal * 100).toStringAsFixed(0)}%', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(value: budget.persentaseGlobal, backgroundColor: Colors.white.withOpacity(0.2), valueColor: const AlwaysStoppedAnimation(Colors.white), minHeight: 7),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Terpakai: ${Fmt.rupiah(budget.totalTerpakai)}', style: TextStyle(color: Colors.white.withOpacity(0.75), fontSize: 10)),
                    Text('Sisa: ${Fmt.rupiah(budget.totalSisa)}', style: TextStyle(color: Colors.white.withOpacity(0.75), fontSize: 10)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickGrid extends StatelessWidget {
  final BelanjaProvider belanja;
  final StokProvider stok;
  final BudgetProvider budget;
  const _QuickGrid({required this.belanja, required this.stok, required this.budget});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 2.2,
      children: [
        _QCard(icon: Icons.shopping_cart_rounded, iconColor: AppColors.green, bgColor: AppColors.greenLight, title: 'List Belanja', sub: '${belanja.items.length} item'),
        _QCard(icon: Icons.bar_chart_rounded, iconColor: AppColors.amber, bgColor: AppColors.amberLight, title: 'Budget', sub: '${(budget.persentaseGlobal * 100).toStringAsFixed(0)}% terpakai'),
        _QCard(icon: Icons.inventory_2_rounded, iconColor: AppColors.coral, bgColor: AppColors.coralLight, title: 'Stok Dapur', sub: '${stok.items.length} bahan'),
        _QCard(icon: Icons.restaurant_menu_rounded, iconColor: AppColors.purple, bgColor: AppColors.purpleLight, title: 'Saran Resep', sub: '5 resep tersedia'),
      ],
    );
  }
}

class _QCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor, bgColor;
  final String title, sub;
  const _QCard({required this.icon, required this.iconColor, required this.bgColor, required this.title, required this.sub});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 38, height: 38,
              decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(11)),
              child: Icon(icon, color: iconColor, size: 19),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.textDark),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 3),
                  Text(sub,
                      style: const TextStyle(fontSize: 11, color: AppColors.muted),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivityItem extends StatelessWidget {
  final IconData icon;
  final String title, date, amount;
  final Color bgColor, iconColor;
  const _ActivityItem({required this.icon, required this.title, required this.date, required this.amount, required this.bgColor, required this.iconColor});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(11)),
              child: Icon(icon, color: iconColor, size: 19),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(date, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(amount, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: AppColors.coral)),
          ],
        ),
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard();
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [AppColors.purpleLight, Color(0xFFE8E6FC)]),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.purple.withOpacity(0.15)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(color: AppColors.purple.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.lightbulb_rounded, color: AppColors.purple, size: 18),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Tips Hemat Hari Ini', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: AppColors.purple, letterSpacing: 0.3)),
                SizedBox(height: 5),
                Text('Harga bawang putih sedang turun di pasar tradisional. Beli sekarang dan simpan hingga 2 minggu untuk hemat hingga Rp 12.000!',
                    style: TextStyle(fontSize: 12, color: Color(0xFF3C3489), fontWeight: FontWeight.w600, height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
