import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/theme/app_theme.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';

/// Code block with JetBrains Mono and light token highlighting.
class CodeBlock extends StatelessWidget {
  const CodeBlock({super.key, required this.code, this.maxHeight});

  final String code;
  final double? maxHeight;

  static final _tokens = RegExp(
    r'(\b(?:final|const|var|void|if|else|return|class|for|in|while|import|new|await|async|switch|case|default)\b)|(\b[A-Za-z_]\w*(?=\())',
  );

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = TextStyle(
      fontFamily: kMonoFontFamily,
      fontSize: 12,
      height: 1.5,
      fontWeight: FontWeight.w400,
      color: colors.codeInk,
    );

    final spans = <TextSpan>[];
    var cursor = 0;
    for (final match in _tokens.allMatches(code)) {
      if (match.start > cursor) {
        spans.add(TextSpan(text: code.substring(cursor, match.start)));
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
    if (cursor < code.length) {
      spans.add(TextSpan(text: code.substring(cursor)));
    }

    return Container(
      width: double.infinity,
      constraints: BoxConstraints(maxHeight: maxHeight ?? double.infinity),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: colors.codeBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.codeLine, width: 2),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Text.rich(TextSpan(style: style, children: spans)),
        ),
      ),
    );
  }
}
