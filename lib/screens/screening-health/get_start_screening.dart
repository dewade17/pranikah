import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GetStartScreening extends StatefulWidget {
  const GetStartScreening({super.key});

  @override
  State<GetStartScreening> createState() => _GetStartScreeningState();
}

class _GetStartScreeningState extends State<GetStartScreening> {
  // Palet / token
  static const Color appbarPink = Color(0xFFFFE1E6);
  static const Color primary = Color(0xFFF18994); // pink utama tombol
  static const Color primaryDark = Color(0xFFEB5E6E);
  static const Color textDark = Color(0xFF1F2937);
  static const Color gray = Color(0xFF6B7280);
  static const Color cardBg = Color(0xFFFEFEFE);
  static const Color outline = Color(0xFFF3B7BE);
  static const Color panelBg = Color(0xFFFFEBEE);

  String? _userId; // diambil dari SharedPreferences (opsional)
  bool _loadingUser = true;

  @override
  void initState() {
    super.initState();
    _loadUserId();
  }

  Future<void> _loadUserId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // ganti key sesuai yang kamu simpan saat login (mis. 'userId')
      _userId = prefs.getString('userId');
    } catch (_) {
      _userId = null;
    } finally {
      if (mounted) setState(() => _loadingUser = false);
    }
  }

  void _startNow(String pasienId) {
    // Arahkan ke halaman Question via named route dan kirim argumen
    Navigator.pushNamed(
      context,
      '/question',
      arguments: {'pasienId': pasienId, if (_userId != null) 'userId': _userId},
    );
  }

  void _notNow() {
    Navigator.maybePop(context);
    // atau:
    // Navigator.pushReplacementNamed(context, '/home');
  }

  @override
  Widget build(BuildContext context) {
    // Ambil pasienId yang DIKIRIM dari Step3:
    // Navigator.pushReplacementNamed(context, '/get-start', arguments: created.id);
    final pasienIdArg = ModalRoute.of(context)?.settings.arguments;
    final pasienId = (pasienIdArg is String) ? pasienIdArg : null;

    return Scaffold(
      backgroundColor: const Color(0xFFFDF7F7),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: appbarPink,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.black87),
          onPressed: () {},
        ),
        title: const Text(
          'Daftar Skrining',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.account_circle_outlined,
              color: Colors.black87,
            ),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Container(
                padding: const EdgeInsets.fromLTRB(22, 26, 22, 26),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(.06),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                  border: Border.all(color: const Color(0xFFEED9DB)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Judul
                    Text(
                      'Apakah anda ingin memulai\nskrining sekarang?',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        height: 1.25,
                        fontWeight: FontWeight.w800,
                        color: primaryDark.withOpacity(.9),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Deskripsi
                    const Text(
                      'Skrining kesehatan pranikah akan membantu menilai status kesehatan '
                      'Anda dan memberikan wawasan penting untuk masa depan bersama.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: gray,
                        fontSize: 14.5,
                        height: 1.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Tombol "YA"
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: (_loadingUser || pasienId == null)
                            ? null
                            : () => _startNow(pasienId),
                        icon: const Icon(
                          Icons.check_circle,
                          color: Colors.white,
                        ),
                        label: const Text(
                          'Ya, mulai skrining sekarang',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primary,
                          foregroundColor: Colors.white,
                          elevation: 4,
                          shadowColor: primaryDark.withOpacity(.35),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Tombol "TIDAK"
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: OutlinedButton.icon(
                        onPressed: _notNow,
                        icon: Icon(Icons.cancel, color: primaryDark),
                        label: Text(
                          'Tidak, tidak sekarang',
                          style: TextStyle(
                            color: textDark,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: outline),
                          backgroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 28),

                    // Info banner bawah
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                      decoration: BoxDecoration(
                        color: panelBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: textDark.withOpacity(.75),
                          ),
                          RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                color: Colors.black87,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                height: 1.45,
                              ),
                              children: [
                                const TextSpan(
                                  text: 'Proses ini memakan waktu sekitar ',
                                ),
                                TextSpan(
                                  text: '10–15 menit',
                                  style: TextStyle(
                                    color: primaryDark,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const TextSpan(
                                  text: ' dan dapat disimpan kapan saja.',
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Hint kecil tentang id yang diterima (opsional)
                    if (pasienId == null)
                      const Text(
                        'Pasien ID tidak ditemukan. Kembali ke langkah sebelumnya.',
                        style: TextStyle(color: Colors.redAccent),
                        textAlign: TextAlign.center,
                      )
                    else
                      Text(
                        'ID pasien: $pasienId',
                        style: TextStyle(
                          color: Colors.black.withOpacity(.55),
                          fontSize: 12,
                        ),
                      ),
                    if (!_loadingUser && _userId != null)
                      Text(
                        'User ID: $_userId',
                        style: TextStyle(
                          color: Colors.black.withOpacity(.55),
                          fontSize: 12,
                        ),
                      ),
                    if (_loadingUser)
                      const Padding(
                        padding: EdgeInsets.only(top: 8.0),
                        child: SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
