import 'package:flutter/material.dart';
import '../app/theme.dart';
import '../services/tts_service.dart';

class SeniorButton extends StatelessWidget {
  final String label;
  final String? spokenText;
  final VoidCallback onPressed;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? textColor;
  final double height;
  final bool isSecondary;

  const SeniorButton({
    Key? key,
    required this.label,
    this.spokenText,
    required this.onPressed,
    this.icon,
    this.backgroundColor,
    this.textColor,
    this.height = ElderlyTheme.minTouchTarget,
    this.isSecondary = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? 
        (isSecondary ? ElderlyTheme.surface : ElderlyTheme.primary);
    final fg = textColor ?? 
        (isSecondary ? ElderlyTheme.primary : Colors.white);

    return SizedBox(
      height: height,
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          elevation: isSecondary ? 0 : 3,
          side: isSecondary ? BorderSide(color: fg, width: 2.5) : BorderSide.none,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ElderlyTheme.cardBorderRadius),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
        onPressed: () {
          if (spokenText != null) {
            TTSService().speak(spokenText!);
          }
          onPressed();
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 30, color: fg),
              const SizedBox(width: 14),
            ],
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: fg,
                  letterSpacing: 0.3,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
