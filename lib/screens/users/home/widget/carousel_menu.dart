import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pranikah/constraints/colors.dart';

class CarouselDemo extends StatefulWidget {
  const CarouselDemo({super.key});

  @override
  State<CarouselDemo> createState() => _CarouselDemoState();
}

class _CarouselDemoState extends State<CarouselDemo> {
  final controller = PageController(viewportFraction: 0.78);
  int index = 0;

  late final List<CarouselItem> items;

  @override
  void initState() {
    super.initState();
    // Definisikan item di initState (bukan const) agar bisa menyertakan route
    items = [
      CarouselItem(
        icon: Icons.fact_check_outlined,
        title: 'Skrining Kesehatan',
        subtitle:
            'Formulir skrining bertahap untuk menilai kesiapan pernikahan dan kehamilan secara menyeluruh.',
        routeName: '/screening-health', // ganti sesuai rute kamu
      ),
      CarouselItem(
        icon: Icons.av_timer_outlined,
        title: 'Riwayat Skrining',
        subtitle:
            'Formulir skrining bertahap untuk menilai kesiapan pernikahan dan kehamilan secara menyeluruh.',
        routeName: '/riwayat-skrining',
      ),
      CarouselItem(
        icon: Icons.book_outlined,
        title: 'Informasi Kesehatan',
        subtitle:
            'Formulir skrining bertahap untuk menilai kesiapan pernikahan dan kehamilan secara menyeluruh.',
        routeName: '/informasi-kesehatan',
      ),
    ];
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void animateTo(int i) {
    if (!controller.hasClients) return;
    controller.animateToPage(
      i.clamp(0, items.length - 1),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pink = const Color(0xFFFFE1E5);
    final width = MediaQuery.of(context).size.width;
    final double viewportHeight = (width * 0.6).clamp(220.0, 300.0).toDouble();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 18),
        SizedBox(
          height: viewportHeight,
          child: PageView.builder(
            controller: controller,
            onPageChanged: (i) => setState(() => index = i),
            itemCount: items.length,
            itemBuilder: (context, i) {
              return AnimatedBuilder(
                animation: controller,
                builder: (context, child) {
                  double t = (index - i).toDouble();
                  if (controller.hasClients) {
                    final page =
                        controller.page ?? controller.initialPage.toDouble();
                    t = page - i;
                  }
                  final scale = (1 - (t.abs() * 0.08)).clamp(0.9, 1.0);
                  final double dy = (t.abs() * 12.0).clamp(0.0, 12.0);

                  return Transform.translate(
                    offset: Offset(0.0, dy),
                    child: Transform.scale(scale: scale, child: child),
                  );
                },
                // >>>>>>> onTap dipasang di Card (InkWell) <<<<<<<
                child: CarouselCard(
                  item: items[i],
                  background: pink,
                  onTap: () {
                    // Prioritas: callback custom > routeName
                    if (items[i].onTap != null) {
                      items[i].onTap!();
                    } else if (items[i].routeName != null &&
                        items[i].routeName!.isNotEmpty) {
                      Navigator.pushNamed(context, items[i].routeName!);
                    }
                  },
                ),
              );
            },
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: () => animateTo(index - 1),
              icon: const Icon(Icons.chevron_left),
            ),
            const SizedBox(width: 12),
            _DotsIndicator(
              count: items.length,
              index: index,
              activeColor: const Color(0xFFFF7A8C),
              color: Colors.black26,
            ),
            const SizedBox(width: 12),
            IconButton(
              onPressed: () => animateTo(index + 1),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        const SizedBox(height: 18),
      ],
    );
  }
}

/// ====== REUSABLE WIDGETS ======

class CarouselItem {
  final IconData icon;
  final String title;
  final String subtitle;

  /// Jika ingin meng-override navigasi default, isi [onTap].
  final VoidCallback? onTap;

  /// Jika tidak pakai [onTap], isi [routeName] untuk dinavigasi.
  final String? routeName;

  CarouselItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.routeName,
  });
}

class CarouselCard extends StatelessWidget {
  final CarouselItem item;
  final Color background;
  final VoidCallback? onTap;

  const CarouselCard({
    super.key,
    required this.item,
    required this.background,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 10,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      color: background,
      clipBehavior: Clip.antiAlias, // biar ripple rapi
      child: InkWell(
        onTap: onTap, // ← aktifkan tap
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              // Icon tile kiri
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFB7C1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(item.icon, size: 34, color: Colors.white),
              ),
              const SizedBox(width: 16),

              // Text
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      item.title,
                      style: GoogleFonts.poppins(
                        textStyle: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDefaultColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.subtitle,
                      style: GoogleFonts.poppins(
                        textStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textDefaultColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DotsIndicator extends StatelessWidget {
  final int count;
  final int index;
  final Color color;
  final Color activeColor;

  const _DotsIndicator({
    required this.count,
    required this.index,
    this.color = Colors.black26,
    this.activeColor = Colors.black87,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 18,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(count, (i) {
          final isActive = i == index;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            margin: const EdgeInsets.symmetric(horizontal: 5),
            width: isActive ? 10 : 8,
            height: isActive ? 10 : 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isActive ? activeColor : color,
            ),
          );
        }),
      ),
    );
  }
}
