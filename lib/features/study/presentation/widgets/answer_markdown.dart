import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/theme/app_colors.dart';
import 'package:rattha/core/theme/app_theme.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';

/// Renders a card answer as Markdown.
///
/// Fenced code keeps the bundled JetBrains Mono face and a simple keyword /
/// function highlight, matching the [CodeBlock] used elsewhere.
class AnswerMarkdown extends StatelessWidget {
  const AnswerMarkdown({
    super.key,
    required this.data,
    this.scale = 1,
    this.textDirection,
  });

  final String data;
  final double scale;
  final TextDirection? textDirection;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = MarkdownStyleSheet(
      p: TextStyle(
        fontSize: 14 * scale,
        height: 1.55,
        fontWeight: FontWeight.w600,
        color: colors.ink,
      ),
      a: TextStyle(color: colors.tealInk, fontWeight: FontWeight.w800),
      strong: TextStyle(fontWeight: FontWeight.w900, color: colors.ink),
      em: TextStyle(fontStyle: FontStyle.italic, color: colors.ink),
      code: TextStyle(
        fontFamily: kMonoFontFamily,
        fontSize: 12 * scale,
        color: colors.codeInk,
        backgroundColor: Colors.transparent,
      ),
      codeblockPadding: const EdgeInsets.all(12),
      codeblockDecoration: BoxDecoration(
        color: colors.codeBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.codeLine, width: 2),
      ),
      blockSpacing: 8,
      listIndent: 20,
      listBullet: TextStyle(fontSize: 14 * scale, color: colors.tealInk),
      blockquote: TextStyle(
        fontSize: 13 * scale,
        height: 1.5,
        color: colors.muted,
      ),
      blockquoteDecoration: BoxDecoration(
        border: BorderDirectional(
          start: BorderSide(color: colors.teal, width: 3),
        ),
      ),
      h1: TextStyle(
        fontSize: 20 * scale,
        fontWeight: FontWeight.w900,
        color: colors.ink,
      ),
      h2: TextStyle(
        fontSize: 18 * scale,
        fontWeight: FontWeight.w900,
        color: colors.ink,
      ),
      h3: TextStyle(
        fontSize: 16 * scale,
        fontWeight: FontWeight.w900,
        color: colors.ink,
      ),
    );

    return Directionality(
      textDirection: textDirection ?? Directionality.of(context),
      child: MarkdownBody(
        data: data,
        styleSheet: style,
        syntaxHighlighter: _MonoHighlighter(colors),
        selectable: true,
      ),
    );
  }
}

class _MonoHighlighter implements SyntaxHighlighter {
  const _MonoHighlighter(this.colors);

  final AppColors colors;

  static final _tokens = RegExp(
    r'(\b(?:final|const|var|void|if|else|return|class|for|in|while|import|new|await|async|switch|case|default|from|def|not|and|or|True|False|None)\b)|(\b[A-Za-z_]\w*(?=\())',
  );

  @override
  TextSpan format(String source) {
    final style = TextStyle(
      fontFamily: kMonoFontFamily,
      fontSize: 12,
      height: 1.5,
      fontWeight: FontWeight.w400,
      color: colors.codeInk,
    );
    final spans = <TextSpan>[];
    var cursor = 0;
    for (final match in _tokens.allMatches(source)) {
      if (match.start > cursor) {
        spans.add(TextSpan(text: source.substring(cursor, match.start)));
      }
      final keyword = match.group(1) != null;
      spans.add(
        TextSpan(
          text: match.group(0),
          style: TextStyle(
            color: keyword ? colors.codeKeyword : colors.codeFunction,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
      cursor = match.end;
    }
    if (cursor < source.length) {
      spans.add(TextSpan(text: source.substring(cursor)));
    }
    return TextSpan(style: style, children: spans);
  }
}
