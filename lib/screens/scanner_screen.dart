// lib/screens/scanner_screen.dart
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../utils/theme.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});
  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  MobileScannerController cameraController = MobileScannerController();
  bool _sudahScan = false;
  bool _torchOn = false;

  static const Map<String, Map<String, String>> _produkDatabase = {
    '8992695502006': {'nama': 'Beras Rose Brand 5kg', 'qty': '5 kg', 'emoji': '🍚'},
    '8993826000009': {'nama': 'Minyak Goreng Bimoli 2L', 'qty': '2 L', 'emoji': '🫙'},
    '8999999026012': {'nama': 'Indomie Goreng', 'qty': '1 bungkus', 'emoji': '🍜'},
    '8888888888881': {'nama': 'Susu Ultra Full Cream', 'qty': '1 kotak', 'emoji': '🥛'},
    '8993275000003': {'nama': 'Gula Pasir 1kg', 'qty': '1 kg', 'emoji': '🧂'},
    '8997111200013': {'nama': 'Tepung Terigu Segitiga', 'qty': '1 kg', 'emoji': '🌾'},
    '8999999016013': {'nama': 'Kecap Manis Bango', 'qty': '1 botol', 'emoji': '🫙'},
    '8997011310045': {'nama': 'Telur Ayam', 'qty': '10 butir', 'emoji': '🥚'},
    '8994380000018': {'nama': 'Mie Sedaap Goreng', 'qty': '1 bungkus', 'emoji': '🍜'},
    '8992388000013': {'nama': 'Teh Botol Sosro', 'qty': '1 botol', 'emoji': '🍵'},
    '8999999400016': {'nama': 'Sabun Lifebuoy', 'qty': '1 batang', 'emoji': '🧼'},
    '8999999100019': {'nama': 'Sampo Sunsilk', 'qty': '1 botol', 'emoji': '🧴'},
    '8997000400015': {'nama': 'Detergen Rinso', 'qty': '1 sachet', 'emoji': '🧹'},
    '8993001100016': {'nama': 'Minyak Kayu Putih', 'qty': '1 botol', 'emoji': '💊'},
    '8992715100018': {'nama': 'Susu Kental Manis', 'qty': '1 kaleng', 'emoji': '🥛'},
  };

  void _onDetect(BarcodeCapture capture) {
    if (_sudahScan) return;
    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;
    final kode = barcodes.first.rawValue;
    if (kode == null) return;

    setState(() => _sudahScan = true);
    cameraController.stop();

    final produk = _produkDatabase[kode];
    Navigator.pop(context, {
      'kode': kode,
      'nama': produk?['nama'] ?? 'Produk ($kode)',
      'qty': produk?['qty'] ?? '1 pcs',
      'emoji': produk?['emoji'] ?? '📦',
      'ditemukan': produk != null,
    });
  }

  @override
  void dispose() {
    cameraController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Scan Barcode Produk',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          // Tombol Flash
          IconButton(
            icon: Icon(
              _torchOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
              color: _torchOn ? Colors.yellow : Colors.white,
            ),
            onPressed: () {
              setState(() => _torchOn = !_torchOn);
              cameraController.toggleTorch();
            },
          ),
          // Tombol Flip Kamera
          IconButton(
            icon: const Icon(Icons.flip_camera_ios_rounded, color: Colors.white),
            onPressed: () => cameraController.switchCamera(),
          ),
        ],
      ),
      body: Stack(
        children: [
          // ── Kamera ──────────────────────────────────────────
          MobileScanner(
            controller: cameraController,
            onDetect: _onDetect,
          ),

          // ── Overlay gelap di sekitar area scan ──────────────
          ColorFiltered(
            colorFilter: ColorFilter.mode(Colors.black.withOpacity(0.5), BlendMode.srcOut),
            child: Stack(
              children: [
                Container(decoration: const BoxDecoration(color: Colors.black, backgroundBlendMode: BlendMode.dstOut)),
                Center(
                  child: Container(
                    width: 260, height: 160,
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Border kotak scan ────────────────────────────────
          Center(
            child: Container(
              width: 260, height: 160,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.green, width: 2.5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Stack(
                children: [
                  // Corner putih
                  _Corner(top: -1, left: -1, borderTop: true, borderLeft: true),
                  _Corner(top: -1, right: -1, borderTop: true, borderRight: true),
                  _Corner(bottom: -1, left: -1, borderBottom: true, borderLeft: true),
                  _Corner(bottom: -1, right: -1, borderBottom: true, borderRight: true),
                ],
              ),
            ),
          ),

          // ── Teks petunjuk ────────────────────────────────────
          Positioned(
            bottom: 120,
            left: 0, right: 0,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.65),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Arahkan kamera ke barcode produk',
                    style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.green.withOpacity(0.85),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text(
                    '📦 Pastikan barcode dalam kotak hijau',
                    style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),

          // ── Loading saat proses ──────────────────────────────
          if (_sudahScan)
            Container(
              color: Colors.black.withOpacity(0.7),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: AppColors.green),
                    SizedBox(height: 16),
                    Text('Mengidentifikasi produk...',
                        style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Corner extends StatelessWidget {
  final double? top, left, right, bottom;
  final bool borderTop, borderLeft, borderRight, borderBottom;
  const _Corner({this.top, this.left, this.right, this.bottom, this.borderTop = false, this.borderLeft = false, this.borderRight = false, this.borderBottom = false});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top, left: left, right: right, bottom: bottom,
      child: Container(
        width: 24, height: 24,
        decoration: BoxDecoration(
          border: Border(
            top: borderTop ? const BorderSide(color: Colors.white, width: 3) : BorderSide.none,
            left: borderLeft ? const BorderSide(color: Colors.white, width: 3) : BorderSide.none,
            right: borderRight ? const BorderSide(color: Colors.white, width: 3) : BorderSide.none,
            bottom: borderBottom ? const BorderSide(color: Colors.white, width: 3) : BorderSide.none,
          ),
        ),
      ),
    );
  }
}
