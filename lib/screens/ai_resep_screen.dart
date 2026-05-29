// lib/screens/ai_resep_screen.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../utils/theme.dart';

// ══════════════════════════════════════════════════════
// GANTI DENGAN API KEY GEMINI KAMU
// Daftar gratis di: https://aistudio.google.com/app/apikey
// ══════════════════════════════════════════════════════
const String _geminiApiKey = 'MASUKKAN_API_KEY_KAMU_DISINI';
const String _geminiUrl =
    'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash-latest:generateContent';

class ChatMessage {
  final String teks;
  final bool dariUser;
  final DateTime waktu;

  ChatMessage({required this.teks, required this.dariUser, required this.waktu});
}

class AiResepScreen extends StatefulWidget {
  const AiResepScreen({super.key});

  @override
  State<AiResepScreen> createState() => _AiResepScreenState();
}

class _AiResepScreenState extends State<AiResepScreen> {
  final List<ChatMessage> _messages = [];
  final TextEditingController _inputCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Pesan sambutan awal
    _messages.add(ChatMessage(
      teks: 'Halo Ibu! 👋 Saya adalah Asisten Resep AI IbuPintar.\n\nSaya bisa membantu:\n🍳 Carikan resep dari bahan yang ada\n💰 Sarankan menu sesuai budget\n👨‍🍳 Jelaskan cara memasak step by step\n🔄 Ganti bahan yang tidak tersedia\n\nMau masak apa hari ini, Bu?',
      dariUser: false,
      waktu: DateTime.now(),
    ));
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  // Ambil daftar stok untuk konteks AI
  String _getKonteksStok() {
    final stok = context.read<StokProvider>();
    if (stok.items.isEmpty) return 'stok dapur kosong';
    final daftarStok = stok.items.map((s) => '${s.nama} (${s.qty})').join(', ');
    return daftarStok;
  }

  // Kirim pesan ke Gemini API
  Future<void> _kirimPesan(String pesanUser) async {
    if (pesanUser.trim().isEmpty) return;

    final stokInfo = _getKonteksStok();

    setState(() {
      _messages.add(ChatMessage(teks: pesanUser, dariUser: true, waktu: DateTime.now()));
      _isLoading = true;
      _inputCtrl.clear();
    });

    _scrollKeBawah();

    // Cek apakah API key sudah diisi
    if (_geminiApiKey == 'MASUKKAN_API_KEY_KAMU_DISINI') {
      await Future.delayed(const Duration(milliseconds: 800));
      _simulasiRespon(pesanUser, stokInfo);
      return;
    }

    try {
      // System prompt untuk Gemini
      final systemPrompt = '''
Kamu adalah asisten resep masakan Indonesia yang ramah dan membantu ibu rumah tangga.
Stok dapur yang tersedia saat ini: $stokInfo

Aturan:
1. Selalu jawab dalam Bahasa Indonesia yang ramah dan mudah dipahami
2. Sarankan resep yang bisa dibuat dari bahan yang tersedia di stok
3. Kalau bahan kurang, sarankan alternatif pengganti yang mudah didapat
4. Format resep: Nama resep, Bahan-bahan, Langkah memasak yang jelas
5. Estimasi waktu dan biaya kalau memungkinkan
6. Jawab singkat dan to the point, tidak perlu terlalu panjang
7. Gunakan emoji untuk membuat jawaban lebih menarik
''';

      final response = await http.post(
        Uri.parse('$_geminiUrl?key=$_geminiApiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': '$systemPrompt\n\nPertanyaan user: $pesanUser'}
              ]
            }
          ],
          'generationConfig': {
            'temperature': 0.7,
            'maxOutputTokens': 1024,
          }
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final teksRespon = data['candidates'][0]['content']['parts'][0]['text'] as String;
        setState(() {
          _messages.add(ChatMessage(teks: teksRespon, dariUser: false, waktu: DateTime.now()));
          _isLoading = false;
        });
      } else {
        throw Exception('API Error: ${response.statusCode}');
      }
    } catch (e) {
      // Fallback ke simulasi kalau error
      _simulasiRespon(pesanUser, stokInfo);
    }

    _scrollKeBawah();
  }

  // Simulasi respon kalau belum ada API key
  void _simulasiRespon(String pesan, String stokInfo) {
    String respon;
    final pesanLower = pesan.toLowerCase();

    if (pesanLower.contains('telur') || pesanLower.contains('egg')) {
      respon = '🥚 **Resep dari Telur yang Ada di Stok!**\n\n**1. Telur Dadar Bumbu**\n⏱ 10 menit | 👨‍👩‍👧 2 porsi | 💰 Rp 8.000\n\nBahan:\n• 3 butir telur\n• 2 siung bawang merah iris\n• Garam & merica secukupnya\n\nCara membuat:\n1. Kocok telur dengan bumbu\n2. Panaskan minyak di wajan\n3. Tuang kocokan telur\n4. Masak hingga kecoklatan, balik\n5. Sajikan hangat ✅\n\nMau resep lain dari telur?';
    } else if (pesanLower.contains('nasi') || pesanLower.contains('goreng')) {
      respon = '🍳 **Nasi Goreng Spesial!**\n\n⏱ 20 menit | 👨‍👩‍👧 3 porsi | 💰 Rp 20.000\n\nBahan (dari stok kamu):\n• Nasi putih 2 piring ✅\n• 2 butir telur ✅\n• Bawang merah & putih ✅\n• Kecap manis ✅\n• Garam & merica\n\nCara membuat:\n1. Tumis bawang hingga harum\n2. Masukkan telur, orak-arik\n3. Tambahkan nasi, aduk rata\n4. Bumbui dengan kecap & garam\n5. Masak hingga matang\n6. Sajikan dengan kerupuk 🎉\n\nMau saya tambahkan bahan lain?';
    } else if (pesanLower.contains('hemat') || pesanLower.contains('murah') || pesanLower.contains('budget')) {
      respon = '💰 **Menu Hemat untuk Hari Ini!**\n\nBerdasarkan stok yang ada, ini menu paling hemat:\n\n**1. Tempe Orek** — Rp 10.000\n**2. Sayur Bening Bayam** — Rp 8.000\n**3. Telur Ceplok** — Rp 5.000\n\nTotal: ~Rp 23.000 untuk 4 porsi!\n\n💡 Tips: Beli tempe dan sayur di pasar pagi lebih murah 30% dari supermarket!\n\nMau resep salah satunya?';
    } else if (pesanLower.contains('stok') || pesanLower.contains('bahan') || pesanLower.contains('ada apa')) {
      respon = '📦 **Stok dapur kamu saat ini:**\n\n$stokInfo\n\nDari bahan ini saya bisa sarankan:\n🍳 Nasi Goreng\n🥚 Telur Dadar\n🥣 Sup Sederhana\n🫘 Tumis Tempe\n\nMau resep yang mana, Bu?';
    } else if (pesanLower.contains('selamat') || pesanLower.contains('halo') || pesanLower.contains('hai')) {
      respon = 'Halo juga, Bu! 😊\n\nSaya siap bantu carikan resep untuk hari ini!\n\nCoba tanya:\n💬 "Aku punya telur sama bawang, bisa masak apa?"\n💬 "Resep yang hemat budget dong"\n💬 "Cara masak ayam kecap gimana?"\n\nAda yang bisa saya bantu?';
    } else {
      respon = '👨‍🍳 Saya mengerti pertanyaan kamu!\n\nBerdasarkan stok dapur kamu:\n**$stokInfo**\n\nSaya sarankan untuk mencoba **Nasi Goreng Telur** — bahan sudah tersedia semua!\n\n⏱ 15 menit | 💰 Rp 15.000\n\nMau saya jelaskan cara membuatnya? Atau ada resep spesifik yang kamu inginkan?\n\n💡 *Catatan: Untuk jawaban AI yang lebih cerdas, tambahkan Gemini API Key di pengaturan.*';
    }

    setState(() {
      _messages.add(ChatMessage(teks: respon, dariUser: false, waktu: DateTime.now()));
      _isLoading = false;
    });
    _scrollKeBawah();
  }

  void _scrollKeBawah() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(color: AppColors.greenLight, borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.restaurant_menu_rounded, color: AppColors.green, size: 18),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Asisten Resep AI', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textDark)),
                Text('Powered by Gemini AI', style: TextStyle(fontSize: 10, color: AppColors.muted)),
              ],
            ),
          ],
        ),
        actions: [
          // Tombol saran cepat
          IconButton(
            icon: const Icon(Icons.tips_and_updates_rounded, color: AppColors.amber),
            onPressed: _showSaranCepat,
            tooltip: 'Saran Cepat',
          ),
        ],
      ),
      body: Column(
        children: [
          // Banner stok
          _BannerStok(),

          // Chat messages
          Expanded(
            child: ListView.builder(
              controller: _scrollCtrl,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length + (_isLoading ? 1 : 0),
              itemBuilder: (_, i) {
                if (i == _messages.length) return const _TypingIndicator();
                return _ChatBubble(message: _messages[i]);
              },
            ),
          ),

          // Quick suggestion chips
          if (_messages.length <= 2) _QuickSuggestions(onTap: _kirimPesan),

          // Input area
          _InputArea(
            ctrl: _inputCtrl,
            isLoading: _isLoading,
            onSend: () => _kirimPesan(_inputCtrl.text),
          ),
        ],
      ),
    );
  }

  void _showSaranCepat() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('💡 Pertanyaan Cepat', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8, runSpacing: 8,
              children: [
                'Masak apa dari stok saya?',
                'Resep hemat budget',
                'Menu sarapan cepat',
                'Masakan 15 menit',
                'Resep tanpa daging',
                'Menu anak-anak',
                'Masakan berkuah',
                'Camilan dari tepung',
              ].map((s) => GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                  _kirimPesan(s);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.greenLight,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.green.withOpacity(0.3)),
                  ),
                  child: Text(s, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.green)),
                ),
              )).toList(),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// ── Banner Stok ────────────────────────────────────────────────────────────────
class _BannerStok extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final stok = context.watch<StokProvider>();
    final namaStok = stok.items.take(4).map((s) => s.nama).join(', ');
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: AppColors.greenLight,
      child: Row(
        children: [
          const Icon(Icons.inventory_2_rounded, color: AppColors.green, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Stok dapur: $namaStok${stok.items.length > 4 ? '...' : ''}',
              style: const TextStyle(fontSize: 11, color: AppColors.green, fontWeight: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Chat Bubble ────────────────────────────────────────────────────────────────
class _ChatBubble extends StatelessWidget {
  final ChatMessage message;
  const _ChatBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.dariUser;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser) ...[
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                color: AppColors.greenLight,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.smart_toy_rounded, color: AppColors.green, size: 16),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: isUser ? AppColors.green : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isUser ? 16 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 16),
                ),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6, offset: const Offset(0, 2)),
                ],
              ),
              child: Text(
                message.teks,
                style: TextStyle(
                  fontSize: 13,
                  color: isUser ? Colors.white : AppColors.textDark,
                  height: 1.5,
                ),
              ),
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 8),
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                color: AppColors.green.withOpacity(0.15),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.person_rounded, color: AppColors.green, size: 16),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Typing Indicator ───────────────────────────────────────────────────────────
class _TypingIndicator extends StatefulWidget {
  const _TypingIndicator();
  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator> with TickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800))..repeat(reverse: true);
    _anim = Tween(begin: 0.4, end: 1.0).animate(_ctrl);
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32, height: 32,
          decoration: BoxDecoration(color: AppColors.greenLight, borderRadius: BorderRadius.circular(16)),
          child: const Icon(Icons.smart_toy_rounded, color: AppColors.green, size: 16),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16), bottomRight: Radius.circular(16), bottomLeft: Radius.circular(4)),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6)],
          ),
          child: FadeTransition(
            opacity: _anim,
            child: const Text('AI sedang mengetik...', style: TextStyle(fontSize: 12, color: AppColors.muted, fontStyle: FontStyle.italic)),
          ),
        ),
      ],
    );
  }
}

// ── Quick Suggestions ──────────────────────────────────────────────────────────
class _QuickSuggestions extends StatelessWidget {
  final Function(String) onTap;
  const _QuickSuggestions({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          'Masak dari stok saya 🥬',
          'Resep hemat 💰',
          'Sarapan cepat ⏱',
          'Menu anak 👶',
        ].map((s) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: GestureDetector(
            onTap: () => onTap(s),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(s, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textDark)),
            ),
          ),
        )).toList(),
      ),
    );
  }
}

// ── Input Area ─────────────────────────────────────────────────────────────────
class _InputArea extends StatelessWidget {
  final TextEditingController ctrl;
  final bool isLoading;
  final VoidCallback onSend;
  const _InputArea({required this.ctrl, required this.isLoading, required this.onSend});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(left: 16, right: 16, top: 10, bottom: MediaQuery.of(context).padding.bottom + 10),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: ctrl,
              maxLines: null,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => onSend(),
              decoration: InputDecoration(
                hintText: 'Tanya resep apa saja...',
                hintStyle: const TextStyle(color: AppColors.muted, fontSize: 13),
                filled: true,
                fillColor: AppColors.bg,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: const BorderSide(color: AppColors.green)),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: isLoading ? null : onSend,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: isLoading ? AppColors.muted : AppColors.green,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Icon(
                isLoading ? Icons.hourglass_empty_rounded : Icons.send_rounded,
                color: Colors.white, size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
