// lib/providers/auth_provider.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserModel {
  final String id;
  String nama;
  String email;
  String password;
  String kota;
  String noHp;

  UserModel({
    required this.id,
    required this.nama,
    required this.email,
    required this.password,
    required this.kota,
    required this.noHp,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'nama': nama,
        'email': email,
        'password': password,
        'kota': kota,
        'noHp': noHp,
      };

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
        id: j['id'],
        nama: j['nama'],
        email: j['email'],
        password: j['password'],
        kota: j['kota'] ?? '',
        noHp: j['noHp'] ?? '',
      );
}

class AuthProvider extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _currentUser != null;
  String? get errorMessage => _errorMessage;

  AuthProvider() {
    _loadSession();
  }

  Future<void> _loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('current_user');
    if (data != null) {
      _currentUser = UserModel.fromJson(jsonDecode(data));
      notifyListeners();
    }
  }

  Future<List<UserModel>> _getAllUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('all_users');
    if (data == null) return [];
    final list = jsonDecode(data) as List;
    return list.map((e) => UserModel.fromJson(e)).toList();
  }

  Future<void> _saveAllUsers(List<UserModel> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        'all_users', jsonEncode(users.map((u) => u.toJson()).toList()));
  }

  // ── REGISTER ──────────────────────────────────────────────
  Future<bool> register({
    required String nama,
    required String email,
    required String password,
    required String kota,
    required String noHp,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 800)); // simulasi loading

    final users = await _getAllUsers();

    // Cek email sudah terdaftar
    if (users.any((u) => u.email.toLowerCase() == email.toLowerCase())) {
      _errorMessage = 'Email sudah terdaftar. Silakan login.';
      _isLoading = false;
      notifyListeners();
      return false;
    }

    final newUser = UserModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      nama: nama,
      email: email,
      password: password,
      kota: kota,
      noHp: noHp,
    );

    users.add(newUser);
    await _saveAllUsers(users);

    // Auto login setelah register
    _currentUser = newUser;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('current_user', jsonEncode(newUser.toJson()));

    _isLoading = false;
    notifyListeners();
    return true;
  }

  // ── LOGIN ─────────────────────────────────────────────────
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 800));

    final users = await _getAllUsers();
    final user = users.where(
      (u) => u.email.toLowerCase() == email.toLowerCase() && u.password == password,
    );

    if (user.isEmpty) {
      _errorMessage = 'Email atau password salah.';
      _isLoading = false;
      notifyListeners();
      return false;
    }

    _currentUser = user.first;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('current_user', jsonEncode(_currentUser!.toJson()));

    _isLoading = false;
    notifyListeners();
    return true;
  }

  // ── LOGOUT ────────────────────────────────────────────────
  Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('current_user');
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
