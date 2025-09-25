import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pranikah/dto/answer-session.dart';
import 'package:pranikah/provider/answer-session.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RiwayatScreening extends StatefulWidget {
  const RiwayatScreening({super.key});

  @override
  State<RiwayatScreening> createState() => _RiwayatScreeningState();
}

class _RiwayatScreeningState extends State<RiwayatScreening> {
  String? _userId;
  bool _loadingUser = true;

  // ====== State filter ======
  DateTimeRange? _dateRange;
  String _riskFilter = 'Semua'; // ['Semua','Tinggi','Sedang','Rendah']
  String _statusFilter = 'Semua'; // ['Semua','Selesai','Belum']

  @override
  void initState() {
    super.initState();
    _loadAndFetch();
  }

  Future<void> _loadAndFetch() async {
    final prefs = await SharedPreferences.getInstance();
    final uid = prefs.getString('userId'); // pastikan key sesuai penyimpananmu
    setState(() {
      _userId = uid;
      _loadingUser = false;
    });
    if (!mounted) return;
    if (uid != null) {
      await context.read<AnswerSessionProvider>().getSessionsByUser(uid);
    }
  }

  Future<void> _refresh() async {
    if (_userId != null) {
      await context.read<AnswerSessionProvider>().getSessionsByUser(_userId!);
    }
  }

  // ===== Helpers tampilan =====
  String _fmtDate(String? iso) {
    if (iso == null || iso.isEmpty) return '-';
    final d = DateTime.tryParse(iso);
    if (d == null) return '-';
    return DateFormat('dd/MM/yyyy').format(d.toLocal());
  }

  // Risk attribute (label, warna)
  ({String label, Color color, Color bg}) _risk(AnswerSessionDTO s) {
    final p = s.percentage ?? 0;
    if (p >= 80) {
      return (
        label: 'Risiko rendah',
        color: const Color(0xFF1F9D2F),
        bg: const Color(0xFFE9F8EB),
      );
    } else if (p >= 50) {
      return (
        label: 'Risiko sedang',
        color: const Color(0xFFB97900),
        bg: const Color(0xFFFFF3E0),
      );
    } else {
      return (
        label: 'Risiko Tinggi',
        color: const Color(0xFFD33535),
        bg: const Color(0xFFFFEBEE),
      );
    }
  }

  String _riskCategory(AnswerSessionDTO s) {
    final p = s.percentage ?? 0;
    if (p >= 80) return 'Rendah';
    if (p >= 50) return 'Sedang';
    return 'Tinggi';
  }

  bool _matchesFilters(AnswerSessionDTO s) {
    // Status: submittedAt != null -> 'Selesai', else 'Belum'
    final status = (s.submittedAt != null) ? 'Selesai' : 'Belum';
    if (_statusFilter != 'Semua' && status != _statusFilter) return false;

    // Risiko
    final r = _riskCategory(s);
    if (_riskFilter != 'Semua' && r != _riskFilter) return false;

    // Tanggal (gunakan submittedAt kalau ada, kalau tidak pakai startedAt)
    final iso = s.submittedAt ?? s.startedAt;
    final dt = DateTime.tryParse(iso)?.toLocal();
    if (_dateRange != null && dt != null) {
      final start = DateTime(
        _dateRange!.start.year,
        _dateRange!.start.month,
        _dateRange!.start.day,
      );
      final end = DateTime(
        _dateRange!.end.year,
        _dateRange!.end.month,
        _dateRange!.end.day,
        23,
        59,
        59,
      );
      if (dt.isBefore(start) || dt.isAfter(end)) return false;
    }

    return true;
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final initialRange =
        _dateRange ??
        DateTimeRange(
          start: DateTime(now.year, now.month, now.day),
          end: DateTime(now.year, now.month, now.day),
        );

    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 3),
      initialDateRange: initialRange,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: const Color(0xFFEB5E6E),
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _dateRange = picked);
    }
  }

  void _clearDate() => setState(() => _dateRange = null);

  @override
  Widget build(BuildContext context) {
    const appbarPink = Color(0xFFFFE1E6);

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
          'Riwayat Skrining',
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
      body: _loadingUser
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _refresh,
              child: Consumer<AnswerSessionProvider>(
                builder: (context, prov, _) {
                  final isLoading = prov.isLoading && prov.items.isEmpty;
                  if (isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  // Terapkan filter ke data
                  final all = prov.items;
                  final filtered = all.where(_matchesFilters).toList();

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    children: [
                      const Text(
                        'Lihat dan pantau hasil skrining kesehatan\npranikah Anda di sini.',
                        style: TextStyle(
                          color: Colors.black54,
                          fontWeight: FontWeight.w600,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // ====== FILTER BAR (Wrap anti-overflow) ======
                      _FilterBar(
                        dateRange: _dateRange,
                        riskValue: _riskFilter,
                        statusValue: _statusFilter,
                        onPickDate: _pickDateRange,
                        onClearDate: _clearDate,
                        onChangeRisk: (v) => setState(() => _riskFilter = v),
                        onChangeStatus: (v) =>
                            setState(() => _statusFilter = v),
                      ),

                      const SizedBox(height: 12),

                      if (filtered.isEmpty)
                        const Padding(
                          padding: EdgeInsets.only(top: 24),
                          child: Center(
                            child: Text(
                              'Tidak ada data sesuai filter.',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        )
                      else
                        for (final s in filtered) ...[
                          _HistoryCard(
                            dateLabel: _fmtDate(s.submittedAt ?? s.startedAt),
                            statusLabel: (s.submittedAt != null)
                                ? 'Selesai'
                                : 'Belum',
                            summary: (s.summary ?? 'Tidak ada ringkasan.')
                                .trim(),
                            riskLabel: _risk(s).label,
                            riskColor: _risk(s).color,
                            riskBg: _risk(s).bg,
                            onDetail: () {
                              Navigator.pushNamed(
                                context,
                                '/detail-riwayat',
                                arguments: s, // kirim objek lengkap
                              );
                            },
                          ),
                          const SizedBox(height: 14),
                        ],
                    ],
                  );
                },
              ),
            ),
    );
  }
}

/* ================== Filter Bar ================== */

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.dateRange,
    required this.riskValue,
    required this.statusValue,
    required this.onPickDate,
    required this.onClearDate,
    required this.onChangeRisk,
    required this.onChangeStatus,
  });

  final DateTimeRange? dateRange;
  final String riskValue;
  final String statusValue;
  final VoidCallback onPickDate;
  final VoidCallback onClearDate;
  final ValueChanged<String> onChangeRisk;
  final ValueChanged<String> onChangeStatus;

  String _labelRange(DateTimeRange r) {
    final f = DateFormat('dd/MM/yyyy');
    return '${f.format(r.start)} – ${f.format(r.end)}';
  }

  @override
  Widget build(BuildContext context) {
    const chipBg = Color(0xFFFFFFFF);
    const chipBorder = Color(0xFFE4D2D6);

    Widget container({required Widget child}) => Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: chipBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: chipBorder),
      ),
      child: child,
    );

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        // Tanggal (range)
        GestureDetector(
          onTap: onPickDate,
          child: container(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  dateRange == null ? 'Pilih tanggal' : _labelRange(dateRange!),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 10),
                if (dateRange != null)
                  InkWell(
                    onTap: onClearDate,
                    child: const Icon(Icons.close, size: 16),
                  )
                else
                  const Icon(Icons.calendar_today_outlined, size: 16),
              ],
            ),
          ),
        ),

        // Risiko
        container(
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: riskValue,
              items: const [
                DropdownMenuItem(value: 'Semua', child: Text('Semua risiko')),
                DropdownMenuItem(value: 'Tinggi', child: Text('Risiko tinggi')),
                DropdownMenuItem(value: 'Sedang', child: Text('Risiko sedang')),
                DropdownMenuItem(value: 'Rendah', child: Text('Risiko rendah')),
              ],
              onChanged: (v) {
                if (v != null) onChangeRisk(v);
              },
            ),
          ),
        ),

        // Status
        container(
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: statusValue,
              items: const [
                DropdownMenuItem(value: 'Semua', child: Text('Semua status')),
                DropdownMenuItem(value: 'Selesai', child: Text('Selesai')),
                DropdownMenuItem(value: 'Belum', child: Text('Belum')),
              ],
              onChanged: (v) {
                if (v != null) onChangeStatus(v);
              },
            ),
          ),
        ),
      ],
    );
  }
}

/* ================== Card Item ================== */

class _HistoryCard extends StatelessWidget {
  final String dateLabel;
  final String statusLabel;
  final String summary;
  final String riskLabel;
  final Color riskColor;
  final Color riskBg;
  final VoidCallback onDetail;

  const _HistoryCard({
    required this.dateLabel,
    required this.statusLabel,
    required this.summary,
    required this.riskLabel,
    required this.riskColor,
    required this.riskBg,
    required this.onDetail,
  });

  @override
  Widget build(BuildContext context) {
    const cardBg = Color(0xFFFFFBFB);
    const cardBorder = Color(0xFFF1D9DD);
    const statusDot = Color(0xFF2F7CF6);

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.06),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // header row
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white,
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
                child: const Icon(Icons.event, color: Colors.black87, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dateLabel,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.circle, size: 8, color: statusDot),
                        const SizedBox(width: 6),
                        Text(
                          statusLabel,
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
              // risk pill
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: riskBg,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: riskColor.withOpacity(.35)),
                ),
                child: Text(
                  riskLabel,
                  style: TextStyle(
                    color: riskColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            summary,
            style: const TextStyle(
              color: Colors.black87,
              height: 1.4,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 42,
            child: OutlinedButton(
              onPressed: onDetail,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF99B6FF)),
                foregroundColor: const Color(0xFF1A56DB),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Lihat detail',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
