import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pranikah/provider/screening_form_provider.dart';
import 'package:pranikah/screens/screening-health/step/step2.dart';
import 'package:provider/provider.dart';

class Step1 extends StatefulWidget {
  const Step1({super.key});

  @override
  State<Step1> createState() => _Step1State();
}

class _Step1State extends State<Step1> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _dobCtrl = TextEditingController();
  DateTime? _birthDate;

  // Palet
  static const Color pinkTop = Color(0xFFFFE1E6);
  static const Color pink = Color(0xFFF18994);
  static const Color pinkDark = Color(0xFFEB5E6E);
  static const Color grayText = Color(0xFF6B7280);
  static const Color cardBg = Color(0xFFFBFEFF);
  static const Color cardBorder = Color(0xFFBFD8FF);
  static const Color stepInactive = Color(0xFFD9D9D9);

  String _fmt(DateTime d) => DateFormat('dd/MM/yyyy').format(d);

  @override
  void initState() {
    super.initState();
    // prefill jika user balik dari step berikutnya
    final saved = context.read<ScreeningFormProvider>().birthDate;
    if (saved != null) {
      _birthDate = saved;
      _dobCtrl.text = _fmt(saved);
    }
  }

  @override
  void dispose() {
    _dobCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final init = _birthDate ?? DateTime(now.year - 20, now.month, now.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: init,
      firstDate: DateTime(1900, 1, 1),
      lastDate: now,
      helpText: 'Pilih Tanggal Lahir',
      cancelText: 'Batal',
      confirmText: 'Pilih',
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      builder: (ctx, child) {
        final base = Theme.of(ctx);
        final dateTheme = base.datePickerTheme.copyWith(
          headerHeadlineStyle: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
          headerHelpStyle: const TextStyle(fontSize: 14),
        );
        return MediaQuery(
          data: MediaQuery.of(
            ctx,
          ).copyWith(textScaler: const TextScaler.linear(1.0)),
          child: Theme(
            data: base.copyWith(datePickerTheme: dateTheme),
            child: child!,
          ),
        );
      },
    );

    if (picked != null) {
      setState(() {
        _birthDate = picked;
        _dobCtrl.text = _fmt(picked);
      });
    }
  }

  void _continue() {
    if (_formKey.currentState?.validate() != true) return;

    // SIMPAN ke Provider agar dipakai di Step 3 saat submit API
    context.read<ScreeningFormProvider>().setBirthDate(_birthDate);

    // Navigasi ke Step 2 (ganti rute sesuai punyamu)
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const Step2()));
  }

  @override
  Widget build(BuildContext context) {
    final canContinue = _birthDate != null;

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
          Container(
            width: double.infinity,
            color: pinkTop,
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: _StepperProgress(
              current: 1,
              items: const [
                ('1', 'Konfirmasi\nTanggal Lahir'),
                ('2', 'Mengisi Data'),
                ('3', 'Konfirmasi\nData'),
              ],
            ),
          ),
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
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: const Color(0xFF89B6FF),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.event,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Silakan masukkan tanggal lahir Anda\nuntuk memulai proses skrining',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.black87,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: const [
                          Text(
                            '*',
                            style: TextStyle(
                              color: pinkDark,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Tanggal Lahir',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: _pickBirthDate,
                        borderRadius: BorderRadius.circular(10),
                        child: IgnorePointer(
                          child: TextFormField(
                            readOnly: true,
                            controller: _dobCtrl,
                            decoration: InputDecoration(
                              hintText: 'dd/mm/yyyy',
                              prefixIcon: const Icon(Icons.event_outlined),
                              filled: true,
                              fillColor: const Color(0xFFF2F3F5),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            validator: (_) => (_birthDate == null)
                                ? 'Tanggal lahir wajib diisi'
                                : null,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: canContinue ? _continue : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: pink,
                            disabledBackgroundColor: pink.withOpacity(.5),
                            foregroundColor: Colors.white,
                            elevation: 4,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            shadowColor: Colors.black26,
                          ),
                          child: const Text(
                            'Lanjutkan',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                              letterSpacing: .2,
                            ),
                          ),
                        ),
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

/* ================== Stepper Progress (sama seperti sebelumnya) ================== */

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
                    ? _Step1State.pinkDark
                    : _Step1State.stepInactive,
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
        ? _Step1State.pinkDark
        : (isDone ? Colors.green : _Step1State.stepInactive);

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
          width: 90,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isActive ? _Step1State.pinkDark : _Step1State.grayText,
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
