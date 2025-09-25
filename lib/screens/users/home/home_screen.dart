import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pranikah/constraints/colors.dart';
import 'package:pranikah/screens/users/home/widget/carousel_menu.dart';
import 'package:pranikah/screens/users/home/widget/content_home.dart';
import 'package:pranikah/shared/widget/app_text.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      drawer: Drawer(
        child: SafeArea(
          child: ListView(
            children: [
              SizedBox(
                height: 70,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 25),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: AppText(
                      "Username",
                      size: 17,
                      weight: FontWeight.w500,
                      color: AppColors.textDefaultColor,
                    ),
                  ),
                ),
              ),
              Divider(),
              ListTile(
                leading: const Icon(Icons.lock_open_sharp),
                title: const AppText(
                  "Ganti Password",
                  weight: FontWeight.w400,
                  size: 14,
                  color: AppColors.textDefaultColor,
                ),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/profile');
                },
              ),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const AppText(
                  "Tentang Aplikasi",
                  weight: FontWeight.w400,
                  size: 14,
                  color: AppColors.textDefaultColor,
                ),
                onTap: () {
                  Navigator.pop(context); // tutup drawer
                  Navigator.pushNamed(context, '/profile');
                },
              ),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const AppText(
                  "Keluar",
                  weight: FontWeight.w400,
                  size: 14,
                  color: AppColors.textDefaultColor,
                ),
                onTap: () {
                  Navigator.pop(context); // tutup drawer
                  Navigator.pushNamed(context, '/profile');
                },
              ),
            ],
          ),
        ),
      ),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFD5DB), // pink muda
        elevation: 0,
        toolbarHeight: 96,
        centerTitle: false,
        titleSpacing: 0,
        systemOverlayStyle: SystemUiOverlayStyle.dark, // ikon status bar gelap
        leadingWidth: 72,
        leading: Builder(
          builder: (context) => IconButton(
            tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
            icon: const Icon(
              Icons.menu_rounded,
              size: 32,
              color: Colors.black87,
            ),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: Row(
          children: [
            const SizedBox(width: 8),
            const AppText("User Name", weight: FontWeight.w500, size: 16),
            const Spacer(),
            IconButton(
              tooltip: 'Profil',
              splashRadius: 24,
              onPressed: () => Navigator.pushNamed(context, '/profile'),
              icon: const Icon(Icons.account_circle_outlined, size: 30),
            ),
            const SizedBox(width: 8),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [CarouselDemo(), ContentHome()],
            ),
          ),
        ),
      ),
    );
  }
}
