// lib/shared/widgets/app_button.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum AppButtonVariant { filled, outline }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.filled,
    this.backgroundColor,
    this.textColor,
    this.borderColor,
    this.borderWidth = 2.0,
    this.borderRadius = 12.0,
    this.elevation = 5,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    this.fontSize = 16,
    this.fontWeight = FontWeight.w600,
    this.fullWidth = false,
    this.width,
    this.height,
    this.leading,
    this.trailing,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;

  final AppButtonVariant variant;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? borderColor;
  final double borderWidth;
  final double borderRadius;
  final double elevation;
  final EdgeInsetsGeometry padding;
  final double fontSize;
  final FontWeight fontWeight;
  final bool fullWidth;
  final double? width;
  final double? height;
  final Widget? leading;
  final Widget? trailing;
  final bool loading;

  bool get _disabled => onPressed == null || loading;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bool isOutline = variant == AppButtonVariant.outline;
    final bool hasBorder =
        borderWidth > 0 && (isOutline || borderColor != null);

    final Color bg =
        backgroundColor ??
        (isOutline ? Colors.transparent : colorScheme.primary);

    final Color borderCol = borderColor ?? colorScheme.primary;

    final Color txt =
        textColor ?? (isOutline ? borderCol : colorScheme.onPrimary);

    final Widget child = loading
        ? SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(txt),
            ),
          )
        : _buildContent(txt);

    return Material(
      elevation: elevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        side: hasBorder
            ? BorderSide(color: borderCol, width: borderWidth)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: _disabled ? null : onPressed,
        borderRadius: BorderRadius.circular(borderRadius),
        child: Ink(
          width: width ?? (fullWidth ? double.infinity : null),
          height: height,
          decoration: BoxDecoration(
            color: _disabled ? bg.withOpacity(0.6) : bg,
            borderRadius: BorderRadius.circular(borderRadius),
            border: hasBorder
                ? Border.all(color: borderCol, width: borderWidth)
                : null,
          ),
          padding: padding,
          child: Center(child: child),
        ),
      ),
    );
  }

  Widget _buildContent(Color txt) {
    final textWidget = Text(
      label,
      style: GoogleFonts.poppins(
        textStyle: TextStyle(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: txt,
        ),
      ),
    );

    // Susun optional leading / trailing icon
    final hasLeading = leading != null;
    final hasTrailing = trailing != null;

    if (!hasLeading && !hasTrailing) return textWidget;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (hasLeading) ...[leading!, const SizedBox(width: 8)],
        textWidget,
        if (hasTrailing) ...[const SizedBox(width: 8), trailing!],
      ],
    );
  }
}
