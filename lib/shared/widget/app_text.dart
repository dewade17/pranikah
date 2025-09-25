// lib/shared/widgets/app_text.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum TextTransform { none, uppercase, lowercase, capitalize }

class AppText extends StatelessWidget {
  const AppText(
    this.data, {
    super.key,
    // Style dasar
    this.size,
    this.weight,
    this.color,
    this.italic = false,
    this.letterSpacing,
    this.height,
    this.shadows,

    // Dekorasi (underline/strike/double/wavy/dotted/dashed)
    this.decoration,
    this.decorationColor,
    this.decorationThickness,
    this.decorationStyle,

    // Layout & perilaku
    this.align,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.textTransform = TextTransform.none,
    this.selectable = false,

    // Interaksi
    this.onTap,
    this.mouseCursor,
    this.semanticsLabel,
  });

  final String data;

  // Style
  final double? size;
  final FontWeight? weight;
  final Color? color;
  final bool italic;
  final double? letterSpacing;
  final double? height;
  final List<Shadow>? shadows;

  // Decoration
  final TextDecoration? decoration;
  final Color? decorationColor;
  final double? decorationThickness;
  final TextDecorationStyle? decorationStyle;

  // Layout
  final TextAlign? align;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;
  final TextTransform textTransform;
  final bool selectable;

  // Interaksi
  final VoidCallback? onTap;
  final MouseCursor? mouseCursor;
  final String? semanticsLabel;

  String _applyTransform(String s) {
    switch (textTransform) {
      case TextTransform.uppercase:
        return s.toUpperCase();
      case TextTransform.lowercase:
        return s.toLowerCase();
      case TextTransform.capitalize:
        return s
            .split(RegExp(r'\s+'))
            .map(
              (w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}',
            )
            .join(' ');
      case TextTransform.none:
        return s;
    }
  }

  TextStyle _style(BuildContext context) {
    return GoogleFonts.poppins(
      textStyle: TextStyle(
        fontSize: size,
        fontWeight: weight,
        color: color ?? DefaultTextStyle.of(context).style.color,
        fontStyle: italic ? FontStyle.italic : FontStyle.normal,
        letterSpacing: letterSpacing,
        height: height,
        shadows: shadows,
        decoration: decoration,
        decorationColor: decorationColor ?? color,
        decorationThickness: decorationThickness,
        decorationStyle: decorationStyle,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = _applyTransform(data);
    final style = _style(context);

    final Widget content = selectable
        ? SelectableText(
            text,
            style: style,
            textAlign: align,
            maxLines: maxLines,
          )
        : Text(
            text,
            style: style,
            textAlign: align,
            maxLines: maxLines,
            overflow: overflow,
            softWrap: softWrap,
            semanticsLabel: semanticsLabel,
          );

    // Jika ada onTap, bungkus dengan GestureDetector + MouseRegion agar rasa "link"
    if (onTap != null) {
      return MouseRegion(
        cursor: mouseCursor ?? SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Semantics(
            button: true,
            label: semanticsLabel ?? text,
            child: content,
          ),
        ),
      );
    }
    return content;
  }
}
