import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pranikah/dto/answer-session.dart';

class DetailRiwayatScreen extends StatelessWidget {
  const DetailRiwayatScreen({super.key});

  // ---------- helpers ----------
  String _fmtDate(String? iso) {
    if (iso == null || iso.isEmpty) return '-';
    final d = DateTime.tryParse(iso);
    if (d == null) return '-';
    return DateFormat('dd/MM/yyyy').format(d.toLocal());
  }

  ({String label, Color color, Color bg}) _risk(int? percentage) {
    final p = percentage ?? 0;
    if (p >= 80) {
      return (
        label: 'Risiko Rendah',
        color: const Color(0xFF1F9D2F),
        bg: const Color(0xFFF2FBF3),
      );
    } else if (p >= 50) {
      return (
        label: 'Risiko Sedang',
        color: const Color(0xFFB97900),
        bg: const Color(0xFFFFF6E8),
      );
    } else {
      return (
        label: 'Risiko Tinggi',
        color: const Color(0xFFD33535),
        bg: const Color(0xFFFFEEF0),
      );
    }
  }

  static String _prettyGender(String? g) {
    switch ((g ?? '').toUpperCase()) {
      case 'LAKI_LAKI':
      case 'LAKI-LAKI':
        return 'Laki-laki';
      case 'PEREMPUAN':
        return 'Perempuan';
      default:
        return '—';
    }
  }

  @override
  Widget build(BuildContext context) {
    // ===== ambil argumen dari route =====
    final args = ModalRoute.of(context)?.settings.arguments;
    final session = (args is AnswerSessionDTO) ? args : null;

    // Jika argumen tidak ada/tipe salah → tampilkan info & tombol kembali
    if (session == null) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFFFFE1E6),
          elevation: 0,
          title: const Text(
            'Riwayat Skrining',
            style: TextStyle(color: Colors.black87),
          ),
          iconTheme: const IconThemeData(color: Colors.black87),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 42, color: Colors.red),
                const SizedBox(height: 12),
                const Text(
                  'Data sesi tidak ditemukan.\nBuka dari daftar riwayat lagi.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Kembali'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // ===== tampilan normal =====
    const appbarPink = Color(0xFFFFE1E6);
    final risk = _risk(session.percentage);
    final dateLabel = _fmtDate(session.submittedAt ?? session.startedAt);
    final score = session.percentage ?? 0;

    return Scaffold(
      backgroundColor: const Color(0xFFFDF7F7),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: appbarPink,
        iconTheme: const IconThemeData(color: Colors.black87),
        title: const Text(
          'Riwayat Skrining',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w700),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header & tanggal
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _iconTile(
                  icon: Icons.assignment_outlined,
                  bg: const Color(0xFFFFE1E6),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Detail Hasil Skrining',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            size: 16,
                            color: Colors.black54,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            dateLabel,
                            style: const TextStyle(
                              color: Colors.black54,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Kartu ringkasan risiko
            _RiskCard(
              score: score,
              riskLabel: risk.label,
              riskColor: risk.color,
              riskBg: risk.bg,
              summary:
                  session.summary ??
                  'Ringkasan belum tersedia. Silakan lihat detail jawaban atau coba lagi nanti.',
            ),

            const SizedBox(height: 16),

            // Informasi pasien
            _PatientInfoCard(
              name: session.pasien?.name ?? '—',
              gender: _prettyGender(session.pasien?.gender.toString()),
              phone: session.pasien?.phone ?? '—',
              address: session.pasien?.address ?? '—',
            ),

            // Daftar jawaban (opsional)
            // if ((session.answers ?? []).isNotEmpty) ...[
            //   const SizedBox(height: 18),
            //   const Text(
            //     'Jawaban Anda',
            //     style: TextStyle(
            //       fontWeight: FontWeight.w900,
            //       color: Colors.black87,
            //       fontSize: 16,
            //     ),
            //   ),
            //   const SizedBox(height: 8),
            //   ...session.answers!.map(
            //     (a) => Container(
            //       margin: const EdgeInsets.only(bottom: 8),
            //       padding: const EdgeInsets.symmetric(
            //         horizontal: 12,
            //         vertical: 12,
            //       ),
            //       decoration: BoxDecoration(
            //         color: const Color(0xFFFFFBFB),
            //         borderRadius: BorderRadius.circular(10),
            //         border: Border.all(color: const Color(0xFFF1D9DD)),
            //       ),
            //       child: Column(
            //         crossAxisAlignment: CrossAxisAlignment.start,
            //         children: [
            //           Text(
            //             a.question?.question ?? '—',
            //             style: const TextStyle(
            //               fontWeight: FontWeight.w700,
            //               color: Colors.black87,
            //             ),
            //           ),
            //           const SizedBox(height: 6),
            //           Text(
            //             'Pilihan: ${a.selectedOptionId}', // ganti ke value jika backend ikut mengirim selectedOption.value
            //             style: const TextStyle(
            //               color: Colors.black54,
            //               fontWeight: FontWeight.w600,
            //             ),
            //           ),
            //         ],
            //       ),
            //     ),
            //   ),
            // ],
          ],
        ),
      ),
    );
  }

  // --------- small widgets ----------
  Widget _iconTile({required IconData icon, required Color bg}) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.06),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Icon(icon, color: Colors.black87, size: 18),
    );
  }
}

/* ================= Risk summary card ================= */

class _RiskCard extends StatelessWidget {
  final int score; // 0..100
  final String riskLabel;
  final Color riskColor;
  final Color riskBg;
  final String summary;

  const _RiskCard({
    required this.score,
    required this.riskLabel,
    required this.riskColor,
    required this.riskBg,
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    const border = Color(0xFFE7E4D9);

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8F3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Row(
        children: [
          _ScoreRing(
            value: (score.clamp(0, 100)) / 100,
            scoreText: '$score',
            color: riskColor,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: riskBg,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: riskColor.withOpacity(.35)),
                  ),
                  child: Text(
                    riskLabel,
                    style: TextStyle(
                      color: riskColor,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  summary,
                  style: const TextStyle(
                    color: Colors.black87,
                    height: 1.35,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/* ================= Patient info card ================= */

class _PatientInfoCard extends StatelessWidget {
  final String name;
  final String gender;
  final String phone;
  final String address;

  const _PatientInfoCard({
    required this.name,
    required this.gender,
    required this.phone,
    required this.address,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.06),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              _SquareIcon(),
              SizedBox(width: 10),
              Text(
                'Informasi Pribadi Anda',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1),
          _row('Nama', name),
          const Divider(height: 1),
          _row('Jenis Kelamin', gender),
          const Divider(height: 1),
          _row('No. Telepon', phone),
          const Divider(height: 1),
          _row('Alamat', address),
        ],
      ),
    );
  }

  Widget _row(String left, String right) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      child: Row(
        children: [
          const SizedBox(width: 2),
          Expanded(
            flex: 4,
            child: Text(
              left,
              style: const TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const Text(
            ':  ',
            style: TextStyle(
              color: Colors.black54,
              fontWeight: FontWeight.w800,
            ),
          ),
          Expanded(
            flex: 6,
            child: Text(
              right,
              style: const TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SquareIcon extends StatelessWidget {
  const _SquareIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2FF),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.06),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Icon(Icons.person_outline, color: Color(0xFF6B90FF)),
    );
  }
}

/* =================== Score Ring =================== */

class _ScoreRing extends StatelessWidget {
  final double value; // 0..1
  final String scoreText; // contoh: '95'
  final Color color;

  const _ScoreRing({
    required this.value,
    required this.scoreText,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    const base = 86.0;

    return SizedBox(
      width: base,
      height: base,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: base,
            height: base,
            child: CircularProgressIndicator(
              value: 1,
              strokeWidth: 10,
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFFE5E7EB),
              ),
            ),
          ),
          Transform.rotate(
            angle: -math.pi / 2,
            child: SizedBox(
              width: base,
              height: base,
              child: CircularProgressIndicator(
                value: value.clamp(0.0, 1.0),
                strokeWidth: 10,
                valueColor: AlwaysStoppedAnimation<Color>(color),
                backgroundColor: Colors.transparent,
              ),
            ),
          ),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: scoreText,
                  style: const TextStyle(
                    color: Color(0xFFD33535),
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                  ),
                ),
                const TextSpan(
                  text: ' /100',
                  style: TextStyle(
                    color: Colors.black45,
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
