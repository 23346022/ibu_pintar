// lib/providers/app_provider.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';

const _uuid = Uuid();

// ═══════════════════════════════════════════════════════
// BELANJA PROVIDER
// ═══════════════════════════════════════════════════════
class BelanjaProvider extends ChangeNotifier {
  List<BelanjaItem> _items = [];
  String _filterKategori = 'Semua';

  List<BelanjaItem> get items => _items;
  String get filterKategori => _filterKategori;

  List<BelanjaItem> get filtered =>
      _filterKategori == 'Semua' ? _items : _items.where((i) => i.kategori == _filterKategori).toList();

  double get totalEstimasi =>
      _items.where((i) => !i.sudahDibeli).fold(0.0, (s, i) => s + i.harga);

  int get belumDibeli => _items.where((i) => !i.sudahDibeli).length;
  int get sudahDibeli => _items.where((i) => i.sudahDibeli).length;

  BelanjaProvider() {
    _loadDefault();
    _load();
  }

  void _loadDefault() {
    _items = [
      BelanjaItem(id: _uuid.v4(), nama: 'Beras 5kg', qty: '1 karung', harga: 75000, kategori: 'Makanan'),
      BelanjaItem(id: _uuid.v4(), nama: 'Minyak Goreng 2L', qty: '2 botol', harga: 36000, kategori: 'Makanan'),
      BelanjaItem(id: _uuid.v4(), nama: 'Telur Ayam 1kg', qty: '1 kg', harga: 28000, kategori: 'Makanan', sudahDibeli: true),
      BelanjaItem(id: _uuid.v4(), nama: 'Ayam Potong', qty: '1 kg', harga: 38000, kategori: 'Makanan'),
      BelanjaItem(id: _uuid.v4(), nama: 'Bawang Merah', qty: '500g', harga: 14000, kategori: 'Bumbu'),
      BelanjaItem(id: _uuid.v4(), nama: 'Tomat Segar', qty: '500g', harga: 8000, kategori: 'Makanan', sudahDibeli: true),
      BelanjaItem(id: _uuid.v4(), nama: 'Susu UHT Full Cream', qty: '4 kotak', harga: 42000, kategori: 'Minuman'),
      BelanjaItem(id: _uuid.v4(), nama: 'Sabun Mandi Cair', qty: '1 botol', harga: 18000, kategori: 'Rumah Tangga', sudahDibeli: true),
      BelanjaItem(id: _uuid.v4(), nama: 'Tahu & Tempe', qty: '5 potong', harga: 20000, kategori: 'Makanan'),
      BelanjaItem(id: _uuid.v4(), nama: 'Detergen Cair', qty: '1 sachet', harga: 12000, kategori: 'Rumah Tangga'),
    ];
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('belanja');
    if (data != null) {
      final list = jsonDecode(data) as List;
      _items = list.map((e) => BelanjaItem.fromJson(e)).toList();
      notifyListeners();
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('belanja', jsonEncode(_items.map((e) => e.toJson()).toList()));
  }

  void tambah({required String nama, required String qty, required double harga, required String kategori}) {
    _items.insert(0, BelanjaItem(id: _uuid.v4(), nama: nama, qty: qty, harga: harga, kategori: kategori));
    _save();
    notifyListeners();
  }

  void toggle(String id) {
    final idx = _items.indexWhere((i) => i.id == id);
    if (idx != -1) {
      _items[idx].sudahDibeli = !_items[idx].sudahDibeli;
      _save();
      notifyListeners();
    }
  }

  void hapus(String id) {
    _items.removeWhere((i) => i.id == id);
    _save();
    notifyListeners();
  }

  void setFilter(String kat) {
    _filterKategori = kat;
    notifyListeners();
  }

  void clearSudahDibeli() {
    _items.removeWhere((i) => i.sudahDibeli);
    _save();
    notifyListeners();
  }
}

// ═══════════════════════════════════════════════════════
// BUDGET PROVIDER
// ═══════════════════════════════════════════════════════
class BudgetProvider extends ChangeNotifier {
  List<BudgetKategori> _kategoris = [];
  List<Transaksi> _transaksis = [];

  List<BudgetKategori> get kategoris => _kategoris;
  List<Transaksi> get transaksis => _transaksis;

  double get totalBudget => _kategoris.fold(0.0, (s, k) => s + k.limit);
  double get totalTerpakai => _kategoris.fold(0.0, (s, k) => s + k.terpakai);
  double get totalSisa => totalBudget - totalTerpakai;
  double get persentaseGlobal => totalBudget > 0 ? (totalTerpakai / totalBudget).clamp(0.0, 1.0) : 0.0;

  List<BudgetKategori> get overBudgetList => _kategoris.where((k) => k.overBudget).toList();

  BudgetProvider() {
    _initDefault();
    _load();
  }

  void _initDefault() {
    _kategoris = [
      BudgetKategori(nama: 'Bahan Makanan', limit: 1200000, terpakai: 744000, emoji: '🥗'),
      BudgetKategori(nama: 'Kebutuhan RT', limit: 500000, terpakai: 480000, emoji: '🧹'),
      BudgetKategori(nama: 'Jajan & Hiburan', limit: 800000, terpakai: 306000, emoji: '🎮'),
    ];
    _transaksis = [
      Transaksi(id: _uuid.v4(), keterangan: 'Sayur & Buah Pasar', jumlah: 95000, kategori: 'Bahan Makanan', tanggal: DateTime.now()),
      Transaksi(id: _uuid.v4(), keterangan: 'Bayar Listrik PLN', jumlah: 350000, kategori: 'Kebutuhan RT', tanggal: DateTime.now().subtract(const Duration(days: 1))),
      Transaksi(id: _uuid.v4(), keterangan: 'Ayam Potong & Telur', jumlah: 112000, kategori: 'Bahan Makanan', tanggal: DateTime.now().subtract(const Duration(days: 2))),
      Transaksi(id: _uuid.v4(), keterangan: 'Game anak', jumlah: 50000, kategori: 'Jajan & Hiburan', tanggal: DateTime.now().subtract(const Duration(days: 3))),
      Transaksi(id: _uuid.v4(), keterangan: 'Bumbu dapur lengkap', jumlah: 67000, kategori: 'Bahan Makanan', tanggal: DateTime.now().subtract(const Duration(days: 4))),
    ];
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final kData = prefs.getString('budget_kategoris');
    final tData = prefs.getString('transaksis');
    if (kData != null) {
      final list = jsonDecode(kData) as List;
      _kategoris = list.map((e) => BudgetKategori.fromJson(e)).toList();
    }
    if (tData != null) {
      final list = jsonDecode(tData) as List;
      _transaksis = list.map((e) => Transaksi.fromJson(e)).toList();
    }
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('budget_kategoris', jsonEncode(_kategoris.map((e) => e.toJson()).toList()));
    await prefs.setString('transaksis', jsonEncode(_transaksis.map((e) => e.toJson()).toList()));
  }

  void tambahTransaksi({required String keterangan, required double jumlah, required String kategori}) {
    _transaksis.insert(0, Transaksi(
      id: _uuid.v4(),
      keterangan: keterangan,
      jumlah: jumlah,
      kategori: kategori,
      tanggal: DateTime.now(),
    ));
    final idx = _kategoris.indexWhere((k) => k.nama == kategori);
    if (idx != -1) _kategoris[idx].terpakai += jumlah;
    _save();
    notifyListeners();
  }

  void updateLimit(String kategori, double newLimit) {
    final idx = _kategoris.indexWhere((k) => k.nama == kategori);
    if (idx != -1) {
      _kategoris[idx].limit = newLimit;
      _save();
      notifyListeners();
    }
  }
}

// ═══════════════════════════════════════════════════════
// STOK PROVIDER
// ═══════════════════════════════════════════════════════
class StokProvider extends ChangeNotifier {
  List<StokItem> _items = [];

  List<StokItem> get items => _items;
  List<StokItem> get segeraBeli => _items.where((i) => i.status == StatusStok.segeraBeli).toList();
  List<StokItem> get hampirHabis => _items.where((i) => i.status == StatusStok.hampirHabis).toList();

  StokProvider() {
    _initDefault();
    _load();
  }

  void _initDefault() {
    _items = [
      StokItem(id: _uuid.v4(), nama: 'Beras', emoji: '🍚', qty: '5 kg tersisa', persentase: 0.5, kadaluarsa: DateTime(2025, 12, 31), status: StatusStok.hampirHabis),
      StokItem(id: _uuid.v4(), nama: 'Minyak Goreng', emoji: '🫙', qty: '0.5 L tersisa', persentase: 0.12, kadaluarsa: DateTime(2025, 8, 1), status: StatusStok.segeraBeli),
      StokItem(id: _uuid.v4(), nama: 'Gula Pasir', emoji: '🧂', qty: '2 kg tersisa', persentase: 0.8, kadaluarsa: DateTime(2026, 1, 15), status: StatusStok.aman),
      StokItem(id: _uuid.v4(), nama: 'Bawang Putih', emoji: '🧄', qty: '200g tersisa', persentase: 0.2, kadaluarsa: DateTime.now().add(const Duration(days: 3)), status: StatusStok.segeraBeli),
      StokItem(id: _uuid.v4(), nama: 'Telur Ayam', emoji: '🥚', qty: '12 butir', persentase: 0.6, kadaluarsa: DateTime(2025, 5, 20), status: StatusStok.aman),
      StokItem(id: _uuid.v4(), nama: 'Susu UHT', emoji: '🥛', qty: '1 kotak', persentase: 0.15, kadaluarsa: DateTime(2025, 5, 25), status: StatusStok.segeraBeli),
      StokItem(id: _uuid.v4(), nama: 'Bawang Merah', emoji: '🧅', qty: '300g tersisa', persentase: 0.35, status: StatusStok.hampirHabis),
      StokItem(id: _uuid.v4(), nama: 'Kecap Manis', emoji: '🫙', qty: '300ml', persentase: 0.75, kadaluarsa: DateTime(2026, 3, 1), status: StatusStok.aman),
      StokItem(id: _uuid.v4(), nama: 'Tepung Terigu', emoji: '🌾', qty: '1 kg', persentase: 0.9, kadaluarsa: DateTime(2025, 11, 1), status: StatusStok.aman),
      StokItem(id: _uuid.v4(), nama: 'Garam', emoji: '🧂', qty: '500g', persentase: 0.65, status: StatusStok.aman),
    ];
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('stok');
    if (data != null) {
      final list = jsonDecode(data) as List;
      _items = list.map((e) => StokItem.fromJson(e)).toList();
      notifyListeners();
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('stok', jsonEncode(_items.map((e) => e.toJson()).toList()));
  }

  void tambah({required String nama, required String emoji, required String qty, DateTime? kadaluarsa}) {
    _items.insert(0, StokItem(
      id: _uuid.v4(),
      nama: nama,
      emoji: emoji,
      qty: qty,
      persentase: 1.0,
      kadaluarsa: kadaluarsa,
      status: StatusStok.aman,
    ));
    _save();
    notifyListeners();
  }

  void hapus(String id) {
    _items.removeWhere((i) => i.id == id);
    _save();
    notifyListeners();
  }
}
