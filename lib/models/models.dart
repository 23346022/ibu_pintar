// lib/models/models.dart
import 'dart:convert';

// ─────────────────────────────────────────
// BELANJA ITEM
// ─────────────────────────────────────────
class BelanjaItem {
  final String id;
  String nama;
  String qty;
  double harga;
  String kategori;
  bool sudahDibeli;

  BelanjaItem({
    required this.id,
    required this.nama,
    required this.qty,
    required this.harga,
    required this.kategori,
    this.sudahDibeli = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'nama': nama,
        'qty': qty,
        'harga': harga,
        'kategori': kategori,
        'sudahDibeli': sudahDibeli,
      };

  factory BelanjaItem.fromJson(Map<String, dynamic> j) => BelanjaItem(
        id: j['id'],
        nama: j['nama'],
        qty: j['qty'],
        harga: (j['harga'] as num).toDouble(),
        kategori: j['kategori'],
        sudahDibeli: j['sudahDibeli'] ?? false,
      );
}

// ─────────────────────────────────────────
// TRANSAKSI
// ─────────────────────────────────────────
class Transaksi {
  final String id;
  String keterangan;
  double jumlah;
  String kategori;
  DateTime tanggal;

  Transaksi({
    required this.id,
    required this.keterangan,
    required this.jumlah,
    required this.kategori,
    required this.tanggal,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'keterangan': keterangan,
        'jumlah': jumlah,
        'kategori': kategori,
        'tanggal': tanggal.toIso8601String(),
      };

  factory Transaksi.fromJson(Map<String, dynamic> j) => Transaksi(
        id: j['id'],
        keterangan: j['keterangan'],
        jumlah: (j['jumlah'] as num).toDouble(),
        kategori: j['kategori'],
        tanggal: DateTime.parse(j['tanggal']),
      );
}

// ─────────────────────────────────────────
// STOK DAPUR
// ─────────────────────────────────────────
enum StatusStok { aman, hampirHabis, segeraBeli }

class StokItem {
  final String id;
  String nama;
  String emoji;
  String qty;
  double persentase; // 0.0 - 1.0
  DateTime? kadaluarsa;
  StatusStok status;

  StokItem({
    required this.id,
    required this.nama,
    required this.emoji,
    required this.qty,
    required this.persentase,
    this.kadaluarsa,
    required this.status,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'nama': nama,
        'emoji': emoji,
        'qty': qty,
        'persentase': persentase,
        'kadaluarsa': kadaluarsa?.toIso8601String(),
        'status': status.index,
      };

  factory StokItem.fromJson(Map<String, dynamic> j) => StokItem(
        id: j['id'],
        nama: j['nama'],
        emoji: j['emoji'],
        qty: j['qty'],
        persentase: (j['persentase'] as num).toDouble(),
        kadaluarsa: j['kadaluarsa'] != null ? DateTime.parse(j['kadaluarsa']) : null,
        status: StatusStok.values[j['status']],
      );
}

// ─────────────────────────────────────────
// RESEP
// ─────────────────────────────────────────
class Resep {
  final String id;
  String nama;
  String emoji;
  int menitMasak;
  int porsi;
  int estimasiHarga;
  String kategori;
  String tingkat; // Mudah / Sedang / Sulit
  List<String> bahan;
  List<String> bahanAda; // bahan yang tersedia di stok
  List<String> langkah;

  Resep({
    required this.id,
    required this.nama,
    required this.emoji,
    required this.menitMasak,
    required this.porsi,
    required this.estimasiHarga,
    required this.kategori,
    required this.tingkat,
    required this.bahan,
    required this.bahanAda,
    required this.langkah,
  });
}

// ─────────────────────────────────────────
// BUDGET KATEGORI
// ─────────────────────────────────────────
class BudgetKategori {
  String nama;
  double limit;
  double terpakai;
  String emoji;

  BudgetKategori({
    required this.nama,
    required this.limit,
    required this.terpakai,
    required this.emoji,
  });

  double get persentase => limit > 0 ? (terpakai / limit).clamp(0.0, 1.0) : 0.0;
  double get sisa => limit - terpakai;
  bool get overBudget => terpakai >= limit;

  Map<String, dynamic> toJson() =>
      {'nama': nama, 'limit': limit, 'terpakai': terpakai, 'emoji': emoji};

  factory BudgetKategori.fromJson(Map<String, dynamic> j) => BudgetKategori(
        nama: j['nama'],
        limit: (j['limit'] as num).toDouble(),
        terpakai: (j['terpakai'] as num).toDouble(),
        emoji: j['emoji'],
      );
}
