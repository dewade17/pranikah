import 'package:flutter/material.dart';
import 'package:pranikah/provider/answer-session.dart';
import 'package:provider/provider.dart';

import 'package:pranikah/dto/question.dart';
import 'package:pranikah/provider/question.dart';

// ✅ pakai provider yang benar (nama file underscore)

// ✅ DTO untuk buat session & jawaban
import 'package:pranikah/dto/answer-session.dart';

/// Opsional: class argumen kalau kamu kirim sebagai objek
class QuestionArgs {
  final String pasienId;
  final String userId;
  const QuestionArgs({required this.pasienId, required this.userId});
}

class QuestionScreen extends StatefulWidget {
  const QuestionScreen({super.key});

  @override
  State<QuestionScreen> createState() => _QuestionScreenState();
}

class _QuestionScreenState extends State<QuestionScreen> {
  int _index = 0;
  bool _submitting = false;

  /// Menyimpan jawaban terpilih: questionId -> optionId
  final Map<String, String> _answers = {};

  @override
  void initState() {
    super.initState();
    // fetch pertama kali
    Future.microtask(() => context.read<QuestionProvider>().fetchQuestions());
  }

  void _select(String qid, String oid) {
    setState(() => _answers[qid] = oid);
  }

  void _prev() {
    if (_index > 0) setState(() => _index--);
  }

  Future<void> _next(List<QuestionDTO> qs) async {
    final q = qs[_index];
    if (!_answers.containsKey(q.id)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih salah satu jawaban dulu, ya.')),
      );
      return;
    }

    if (_index < qs.length - 1) {
      setState(() => _index++);
      return;
    }

    // Halaman terakhir → submit ke AnswerSession
    await _submitAnswers(qs);
  }

  Future<void> _submitAnswers(List<QuestionDTO> qs) async {
    // Pastikan semua pertanyaan terjawab
    final notAnswered = qs.where((q) => !_answers.containsKey(q.id)).toList();
    if (notAnswered.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Masih ada ${notAnswered.length} pertanyaan belum dijawab.',
          ),
        ),
      );
      return;
    }

    // ✅ Ambil pasienId & userId dari route arguments secara FLEKSIBEL
    final raw = ModalRoute.of(context)?.settings.arguments;
    String? pasienId;
    String? userId;

    if (raw is QuestionArgs) {
      pasienId = raw.pasienId;
      userId = raw.userId;
    } else if (raw is Map) {
      // dukung Map<String, dynamic> atau Map<String, String?>
      final m = raw.map((k, v) => MapEntry(k.toString(), v));
      pasienId = m['pasienId'] as String?;
      userId = m['userId'] as String?;
    }

    if (pasienId == null || userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Parameter pasienId/userId tidak ditemukan.'),
        ),
      );
      return;
    }

    final answerPayload = _answers.entries
        .map(
          (e) => AnswerCreateItem(questionId: e.key, selectedOptionId: e.value),
        )
        .toList();

    final payload = AnswerSessionCreateDTO(
      pasienId: pasienId,
      userId: userId,
      // startedAt opsional – backend default now()
      answers: answerPayload,
    );

    setState(() => _submitting = true);
    try {
      final prov = context.read<AnswerSessionProvider>();
      final created = await prov.createSession(payload);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Jawaban tersimpan. Session ID: ${created.id}')),
      );

      // TODO: Arahkan ke halaman sukses / ringkasan
      Navigator.pushNamed(context, '//home-screen');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menyimpan jawaban: $e')));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const pinkTop = Color(0xFFFFE1E6);
    const pink = Color(0xFFF18994);
    const pinkDark = Color(0xFFEB5E6E);

    return Scaffold(
      backgroundColor: const Color(0xFFFDF7F7),
      appBar: AppBar(
        backgroundColor: pinkTop,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.black87),
          onPressed: () {},
        ),
        title: const Text(
          'Skrining',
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
      body: Consumer<QuestionProvider>(
        builder: (context, qp, _) {
          final loading = qp.isLoading && qp.items.isEmpty;
          if (loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (qp.error != null && qp.items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 42,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      qp.error ?? 'Terjadi kesalahan',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () => qp.fetchQuestions(),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final qs = qp.items;
          if (qs.isEmpty) {
            return const Center(child: Text('Belum ada pertanyaan.'));
          }

          if (_index >= qs.length) _index = 0;

          final q = qs[_index];
          final selected = _answers[q.id];
          final progress = (_index + 1) / qs.length;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: Column(
              children: [
                // ===== Header kartu status =====
                Card(
                  elevation: 6,
                  shadowColor: Colors.black12,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: const Color(0xFFBFD8FF),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '${_index + 1}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Pertanyaan',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${_index + 1} dari ${qs.length}',
                                style: const TextStyle(
                                  color: Colors.black54,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 10),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  minHeight: 6,
                                  color: pinkDark,
                                  backgroundColor: Colors.black12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // ===== Kartu pertanyaan + opsi =====
                Card(
                  elevation: 6,
                  shadowColor: Colors.black12,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 18,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          q.question,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15.5,
                            height: 1.4,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 16),
                        for (final o in q.options) ...[
                          _OptionTile(
                            label: o.value,
                            selected: selected == o.id,
                            onTap: () => _select(q.id, o.id),
                          ),
                          const SizedBox(height: 12),
                        ],
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: (_index == 0 || _submitting)
                                    ? null
                                    : _prev,
                                icon: const Icon(Icons.chevron_left),
                                label: const Text('Sebelumnya'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: pinkDark,
                                  side: BorderSide(color: pink.withOpacity(.5)),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: _submitting ? null : () => _next(qs),
                                icon: _submitting
                                    ? const SizedBox(
                                        height: 18,
                                        width: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Icon(
                                        _index == qs.length - 1
                                            ? Icons.check_circle
                                            : Icons.chevron_right,
                                      ),
                                label: Text(
                                  _index == qs.length - 1
                                      ? 'Selesai'
                                      : 'Berikutnya',
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: pink,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  elevation: 2,
                                  shadowColor: Colors.black26,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/* ---------------- Option Tile ---------------- */

class _OptionTile extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _OptionTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const pinkDark = Color(0xFFEB5E6E);

    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFEEF1) : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? pinkDark : Colors.transparent,
            width: selected ? 1.4 : 1,
          ),
          boxShadow: [
            if (selected)
              BoxShadow(
                color: pinkDark.withOpacity(.15),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: selected ? pinkDark : Colors.black87,
                ),
              ),
            ),
            if (selected)
              const Icon(Icons.check_circle, color: pinkDark, size: 18),
          ],
        ),
      ),
    );
  }
}
