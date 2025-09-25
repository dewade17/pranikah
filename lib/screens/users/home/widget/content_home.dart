import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pranikah/constraints/colors.dart';
import 'package:pranikah/shared/widget/app_text.dart';

class ContentHome extends StatefulWidget {
  const ContentHome({super.key});

  @override
  State<ContentHome> createState() => _ContentHomeState();
}

class _ContentHomeState extends State<ContentHome> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Card(
          elevation: 2,
          color: AppColors.secondaryColor,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 10),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: AppText(
                  "Berita Kesehatan",
                  color: AppColors.primaryColor,
                  weight: FontWeight.w600,
                  size: 16,
                ),
              ),
              Padding(
                padding: EdgeInsetsGeometry.symmetric(
                  vertical: 0,
                  horizontal: 5,
                ),
                child: Card(
                  elevation: 2,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero,
                  ),
                  child: Padding(
                    padding: EdgeInsetsGeometry.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        SizedBox(height: 20),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Image.asset(
                              "lib/assets/images/image_news.png",
                              width: 120,
                              height: 120,
                              fit: BoxFit.cover,
                            ),
                            const SizedBox(
                              width: 20,
                            ), // jarak antara gambar dan teks
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AppText(
                                    "Judul Berita",
                                    weight: FontWeight.w600,
                                    size: 13,
                                    color: AppColors.textDefaultColor,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  SizedBox(height: 20),
                                  AppText(
                                    "Lorem ipsum dolor sit amet. Ad quas earum est magnam repellendus eum quod...",
                                    weight: FontWeight.w300,
                                    size: 12,
                                    color: AppColors.textDefaultColor,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  SizedBox(height: 20),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      AppText(
                                        "25 Juli 2025",
                                        weight: FontWeight.w400,
                                        size: 14,
                                        color: AppColors.hintColor,
                                      ),
                                      Icon(Icons.arrow_forward, size: 16),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    width: 200,
                    height: 30,
                    decoration: BoxDecoration(
                      color: AppColors.secondarybackgroundColor,
                      border: Border.all(color: AppColors.primaryColor),
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AppText(
                          "Baca Selengkapnya",
                          weight: FontWeight.w600,
                          italic: true,
                          size: 15,
                          color: AppColors.primerpink,
                        ),
                        SizedBox(width: 10),
                        Icon(
                          Icons.arrow_forward,
                          size: 18,
                          color: AppColors.primerpink,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: 20),
            ],
          ),
        ),
        SizedBox(height: 20),
        Card(
          elevation: 2,
          color: AppColors.secondaryColor,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 10),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: AppText(
                  "Video Kesehatan",
                  color: AppColors.primaryColor,
                  weight: FontWeight.w600,
                  size: 16,
                ),
              ),
              Padding(
                padding: EdgeInsetsGeometry.symmetric(
                  vertical: 2,
                  horizontal: 5,
                ),
                child: Card(
                  elevation: 2,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero,
                  ),
                  child: Padding(
                    padding: EdgeInsetsGeometry.symmetric(horizontal: 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Image.asset(
                          "lib/assets/images/image_videos.png",
                          width: 500,
                          fit: BoxFit.cover,
                        ),
                        SizedBox(height: 20),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 15),
                          child: AppText(
                            "Judul Video Kesehatan",
                            weight: FontWeight.w600,
                            size: 20,
                            color: AppColors.textDefaultColor,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 15),
                          child: AppText(
                            "Video ini membahas pentingnya..........",
                            weight: FontWeight.w400,
                            size: 15,
                            color: AppColors.hintColor,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    width: 200,
                    height: 30,
                    decoration: BoxDecoration(
                      color: AppColors.secondarybackgroundColor,
                      border: Border.all(color: AppColors.primaryColor),
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AppText(
                          "Lihat Selengkapnya",
                          weight: FontWeight.w600,
                          italic: true,
                          size: 15,
                          color: AppColors.primerpink,
                        ),
                        SizedBox(width: 10),
                        Icon(
                          Icons.arrow_forward,
                          size: 18,
                          color: AppColors.primerpink,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: 20),
            ],
          ),
        ),
      ],
    );
  }
}
