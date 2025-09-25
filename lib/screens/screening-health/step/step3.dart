import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pranikah/dto/pasien-information.dart';
import 'package:pranikah/provider/pasien-information.dart';
import 'package:pranikah/screens/screening-health/get_start_screening.dart';
import 'package:provider/provider.dart';

import 'package:pranikah/provider/screening_form_provider.dart';

class Step3 extends StatefulWidget {
  const Step3({super.key});

  @override
  State<Step3> createState() => _Step3State();
}

class _Step3State extends State<Step3> {
  // Palet (selaras Step1 & Step2)
  static const Color pinkTop = Color(0xFFFFE1E6);
  static const Color pink = Color(0xFFF18994);
  static const Color pinkDark = Color(0xFFEB5E6E);
  static const Color grayText = Color(0xFF6B7280);
  static const Color cardBg = Color(0xFFFBFEFF);
  static const Color cardBorder = Color(0xFFBFD8FF);
  static const Color stepInactive = Color(0xFFD9D9D9);

  bool _submitting = false;

  String _fmtDate(DateTime? d) =>
      d == null ? '-' : DateFormat('dd/MM/yyyy').format(d);

  // Map string -> enum Gender DTO
  Gender _mapGender(String? g) {
    final s = (g ?? '').toLowerCase().trim();
    if (s.startsWith('p')) return Gender.perempuan; // "Perempuan"
    return Gender.lakiLaki; // default
  }

  // Ambil angka pertama dari string "3–6 bulan", "3 bulan", atau "3"
  int _firstNumberOrDefault(String? s, {int fallback = 0}) {
    if (s == null) return fallback;
    final m = RegExp(r'\d+').firstMatch(s);
    if (m == null) return fallback;
    return int.tryParse(m.group(0)!) ?? fallback;
  }

  Future<void> _onSubmit() async {
    final form = context.read<ScreeningFormProvider>();
    final pasienProv = context.read<PasienInformationProvider>();

    // Validasi minimum
    if ((form.fullName ?? '').trim().isEmpty ||
        (form.gender ?? '').trim().isEmpty ||
        (form.address ?? '').trim().isEmpty ||
        (form.phone ?? '').trim().isEmpty ||
        (form.readyPlan ?? '').trim().isEmpty ||
        (form.planTimeline ?? '').trim().isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Data belum lengkap. Silakan lengkapi di langkah sebelumnya.',
          ),
        ),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final created = await pasienProv.createPatientInfo(
        name: form.fullName!.trim(),
        gender: _mapGender(form.gender),
        address: form.address!.trim(),
        phone: form.phone!.trim(),
        siapMerencanakanKehamilan: (form.readyPlan ?? '')
            .toLowerCase()
            .startsWith('y'), // "Ya"
        rencanaDalamBerapaBulan: _firstNumberOrDefault(form.planTimeline),
      );

      // ======== RESET FORM SETELAH BERHASIL ========
      form.reset();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Berhasil menyimpan. ID: ${created.id}')),
      );

      // (Opsional) arahkan ke halaman sukses/awal flow
      // Navigator.of(context).pushNamedAndRemoveUntil('/success', (_) => false);
      // atau kembali ke step1:
      // Navigator.of(context).pushNamedAndRemoveUntil('/step1', (_) => false);
      Navigator.pushReplacementNamed(
        context,
        '/get-start',
        arguments: created.id,
      );

    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal mengirim data: $e')));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final form = context.watch<ScreeningFormProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFFEF7F7),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: pinkTop,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.black87),
          onPressed: () {},
        ),
        title: const Text(
          'Daftar Skrining',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w700),
        ),
        centerTitle: false,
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
      body: Column(
        children: [
          // ===== Stepper =====
          Container(
            width: double.infinity,
            color: pinkTop,
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: const _StepperProgress(
              current: 3,
              items: [
                ('✓', 'Konfirmasi\nTanggal Lahir'),
                ('✓', 'Mengisi Data'),
                ('3', 'Konfirmasi\nData'),
              ],
            ),
          ),

          // ===== Card Konfirmasi =====
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Container(
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: cardBorder),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Konfirmasi Data Diri',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 20,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Silakan periksa kembali informasi\nAnda sebelum mengirim.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _Step3State.grayText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Ringkasan
                    _SummaryRow(
                      label: 'Nama Pasien',
                      value: form.fullName ?? '-',
                    ),
                    _SummaryRow(
                      label: 'Jenis Kelamin',
                      value: form.gender ?? '-',
                    ),
                    _SummaryRow(label: 'Alamat', value: form.address ?? '-'),
                    _SummaryRow(
                      label: 'Nomor Telepon',
                      value: form.phone ?? '-',
                    ),
                    _SummaryRow(
                      label: 'Status Perencanaan\nKehamilan',
                      value: form.readyPlan ?? '-',
                    ),
                    _SummaryRow(
                      label: 'Rencana Waktu\nKehamilan',
                      value: form.planTimeline ?? '-',
                    ),
                    _SummaryRow(
                      label: 'Tanggal Lahir',
                      value: _fmtDate(form.birthDate),
                    ),

                    const SizedBox(height: 24),

                    // Tombol
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _submitting
                                ? null
                                : () => Navigator.of(context).maybePop(),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: pink.withOpacity(.5)),
                              foregroundColor: pinkDark,
                              backgroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              elevation: 0,
                            ),
                            child: const Text(
                              'Kembali',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: pinkDark,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _submitting ? null : _onSubmit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: pink,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              shadowColor: Colors.black26,
                              elevation: 2,
                            ),
                            child: _submitting
                                ? const SizedBox(
                                    height: 18,
                                    width: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    'Konfirmasi',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/* ================== Stepper Progress ================== */

class _StepperProgress extends StatelessWidget {
  const _StepperProgress({required this.current, required this.items});

  final int current; // 1-based
  final List<(String, String)> items;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int i = 0; i < items.length; i++) ...[
          _Step(
            index: i + 1,
            isActive: i + 1 == current,
            isDone: i + 1 < current,
            badgeText: items[i].$1,
            label: items[i].$2,
          ),
          if (i != items.length - 1)
            Expanded(
              child: Container(
                height: 2,
                margin: const EdgeInsets.symmetric(horizontal: 6),
                color: i + 1 < current
                    ? _Step3State.pinkDark
                    : _Step3State.stepInactive,
              ),
            ),
        ],
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.index,
    required this.isActive,
    required this.isDone,
    required this.badgeText,
    required this.label,
  });

  final int index;
  final bool isActive;
  final bool isDone;
  final String badgeText;
  final String label;

  @override
  Widget build(BuildContext context) {
    final bg = isActive
        ? _Step3State.pinkDark
        : (isDone ? Colors.green : _Step3State.stepInactive);

    return Column(
      children: [
        Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
          child: Text(
            badgeText,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          width: 120,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isActive ? _Step3State.pinkDark : _Step3State.grayText,
              fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
              fontSize: 12,
              height: 1.15,
            ),
          ),
        ),
      ],
    );
  }
}

/* ================== Ringkasan Row ================== */

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // label
          Expanded(
            flex: 6,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          const Text(':', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(width: 8),
          // value
          Expanded(
            flex: 7,
            child: Text(
              value.isEmpty ? '-' : value,
              style: const TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
