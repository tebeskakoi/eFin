import 'package:fintuck/core/extensions/context_extensions.dart'; // Для launchUrlSafe
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class AppText extends StatefulWidget {
  const AppText(
    this.text, {
    super.key,
    this.style,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow = TextOverflow.ellipsis,
    this.parseLinks = false,
  });

  final String text;
  final TextStyle? style;
  final Color? color;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow overflow;
  final bool parseLinks;

  @override
  State<AppText> createState() => _AppTextState();
}

class _AppTextState extends State<AppText> {
  final List<TapGestureRecognizer> _recognizers = [];

  @override
  void dispose() {
    for (final r in _recognizers) {
      r.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseStyle = (widget.style ?? AppTypography.textBody).copyWith(
      color: widget.color ?? context.colors.textPrimary,
    );

    if (!widget.parseLinks || !widget.text.contains('](')) {
      return Text(
        widget.text,
        textAlign: widget.textAlign,
        maxLines: widget.maxLines,
        overflow: widget.overflow,
        style: baseStyle,
      );
    }

    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();

    final spans = <TextSpan>[];
    final regex = RegExp(r'\[([^\]]+)\]\(([^)]+)\)');
    int lastMatchEnd = 0;

    for (final match in regex.allMatches(widget.text)) {
      if (match.start > lastMatchEnd) {
        spans.add(
          TextSpan(text: widget.text.substring(lastMatchEnd, match.start)),
        );
      }

      final linkText = match.group(1) ?? '';
      final url = match.group(2) ?? '';

      final recognizer = TapGestureRecognizer()
        ..onTap = () => context.launchUrlSafe(url);
      _recognizers.add(recognizer);

      spans.add(
        TextSpan(
          text: linkText,
          style: baseStyle.copyWith(decoration: TextDecoration.underline),
          recognizer: recognizer,
        ),
      );

      lastMatchEnd = match.end;
    }

    if (lastMatchEnd < widget.text.length) {
      spans.add(TextSpan(text: widget.text.substring(lastMatchEnd)));
    }

    return Text.rich(
      TextSpan(style: baseStyle, children: spans),
      textAlign: widget.textAlign,
      maxLines: widget.maxLines,
      overflow: widget.overflow,
    );
  }
}
