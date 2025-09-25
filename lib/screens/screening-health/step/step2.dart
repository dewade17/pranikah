import 'package:flutter/material.dart';
import 'package:pranikah/provider/screening_form_provider.dart';
import 'package:pranikah/screens/screening-health/step/step3.dart';
import 'package:provider/provider.dart';

class Step2 extends StatefulWidget {
  const Step2({super.key});

  @override
  State<Step2> createState() => _Step2State();
}

class _Step2State extends State<Step2> {
  // Palet mini (selaras step 1)
  static const Color pinkTop = Color(0xFFFFE1E6);
  static const Color pink = Color(0xFFF18994);
  static const Color pinkDark = Color(0xFFEB5E6E);
  static const Color grayText = Color(0xFF6B7280);
  static const Color cardBg = Color(0xFFFBFEFF);
  static const Color cardBorder = Color(0xFFBFD8FF);
  static const Color stepInactive = Color(0xFFD9D9D9);

  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _nameC = TextEditingController();
  final _addressC = TextEditingController();
  final _phoneC = TextEditingController();
  final _timelineC = TextEditingController();

  String? _gender; // Laki-laki / Perempuan
  String? _readyPlan; // Ya / Tidak

  @override
  void initState() {
    super.initState();
    // Prefill dari provider bila user kembali ke step ini
    final prov = context.read<ScreeningFormProvider>();
    _nameC.text = prov.fullName ?? '';
    _addressC.text = prov.address ?? '';
    _phoneC.text = prov.phone ?? '';
    _timelineC.text = prov.planTimeline ?? '';
    _gender = prov.gender;
    _readyPlan = prov.readyPlan;
  }

  @override
  void dispose() {
    _nameC.dispose();
    _addressC.dispose();
    _phoneC.dispose();
    _timelineC.dispose();
    super.dispose();
  }

  void _onBack() {
    Navigator.of(context).maybePop();
  }

  void _onNext() {
    if (_formKey.currentState?.validate() != true) return;

    // SIMPAN ke Provider
    context.read<ScreeningFormProvider>().setStep2Data(
      fullName: _nameC.text.trim(),
      gender: _gender,
      address: _addressC.text.trim(),
      phone: _phoneC.text.trim(),
      readyPlan: _readyPlan,
      planTimeline: _timelineC.text.trim(),
    );

    // lanjut ke Step 3
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const Step3()));
  }

  InputDecoration _deco(String hint) => InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: const Color(0xFFF2F3F5),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide.none,
    ),
  );

  @override
  Widget build(BuildContext context) {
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
              current: 2, // step 2 aktif
              items: [
                ('✓', 'Konfirmasi\nTanggal Lahir'),
                ('2', 'Mengisi Data'),
                ('3', 'Konfirmasi\nData'),
              ],
            ),
          ),

          // ===== Card =====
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
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Icon header
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: const Color(0xFF89B6FF),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.person_outline,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Silakan lengkapi data diri dan informasi\nperencanaan kehamilan Anda.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.black87,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // ===== Nama Pasien
                      const _FieldLabel('*', 'Nama Pasien'),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _nameC,
                        decoration: _deco('Masukkan nama lengkap'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Nama wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 16),

                      // ===== Jenis Kelamin
                      const _FieldLabel('*', 'Jenis Kelamin'),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        value: _gender,
                        decoration: _deco('Pilih jenis kelamin'),
                        items: const [
                          DropdownMenuItem(
                            value: 'Laki-laki',
                            child: Text('Laki-laki'),
                          ),
                          DropdownMenuItem(
                            value: 'Perempuan',
                            child: Text('Perempuan'),
                          ),
                        ],
                        onChanged: (v) => setState(() => _gender = v),
                        validator: (v) =>
                            v == null ? 'Jenis kelamin wajib dipilih' : null,
                      ),
                      const SizedBox(height: 16),

                      // ===== Alamat
                      const _FieldLabel('*', 'Alamat'),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _addressC,
                        maxLines: 2,
                        decoration: _deco(
                          'Nama jalan, RT/RW, kelurahan, kecamatan',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Alamat wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 16),

                      // ===== No. Telepon
                      const _FieldLabel('*', 'No. Telepon'),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _phoneC,
                        keyboardType: TextInputType.phone,
                        decoration: _deco('contoh: 0812xxxxxxx'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Nomor telepon wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 16),

                      // ===== Siap merencanakan kehamilan?
                      const _FieldLabel('*', 'Siap merencanakan kehamilan?'),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        value: _readyPlan,
                        decoration: _deco('Pilih jawaban'),
                        items: const [
                          DropdownMenuItem(value: 'Ya', child: Text('Ya')),
                          DropdownMenuItem(
                            value: 'Tidak',
                            child: Text('Tidak'),
                          ),
                        ],
                        onChanged: (v) => setState(() => _readyPlan = v),
                        validator: (v) => v == null ? 'Wajib dipilih' : null,
                      ),
                      const SizedBox(height: 16),

                      // ===== Berapa lama lagi merencanakan kehamilan?
                      const _FieldLabel(
                        '*',
                        'Berapa lama lagi merencanakan kehamilan?',
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _timelineC,
                        decoration: _deco('contoh: 3–6 bulan'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Perkiraan waktu wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 24),

                      // ===== Actions =====
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _onBack,
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: pink.withOpacity(.5)),
                                foregroundColor: pinkDark,
                                backgroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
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
                              onPressed: _onNext,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: pink,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                shadowColor: Colors.black26,
                                elevation: 2,
                              ),
                              child: const Text(
                                'Lanjut',
                                style: TextStyle(fontWeight: FontWeight.w800),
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
          ),
        ],
      ),
    );
  }
}

/* ================== Stepper Progress (reusable) ================== */

class _StepperProgress extends StatelessWidget {
  const _StepperProgress({required this.current, required this.items});

  /// 1-based current step.
  final int current;
  final List<(String, String)> items; // (badge, label)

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
                    ? _Step2State.pinkDark
                    : _Step2State.stepInactive,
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
        ? _Step2State.pinkDark
        : (isDone ? Colors.green : _Step2State.stepInactive);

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
          width: 110,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isActive ? _Step2State.pinkDark : _Step2State.grayText,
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

/* ================== Label helper ================== */

class _FieldLabel extends StatelessWidget {
  final String star;
  final String text;
  const _FieldLabel(this.star, this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          star,
          style: const TextStyle(
            color: _Step2State.pinkDark,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    );
  }
}
