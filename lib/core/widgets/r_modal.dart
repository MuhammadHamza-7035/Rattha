import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';

/// Centred modal card from `02_components_core.css`.
class RDialog extends StatelessWidget {
  const RDialog({
    super.key,
    required this.title,
    this.message,
    this.header,
    this.content,
    this.actions = const [],
    this.centered = false,
  });

  final String title;
  final String? message;

  /// Optional illustration shown above the title (celebration dialogs).
  final Widget? header;

  final Widget? content;
  final List<Widget> actions;

  /// Centers the title and message for celebration dialogs.
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.all(18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(26),
        border: BorderDirectional(
          top: BorderSide(color: colors.line, width: 2),
          start: BorderSide(color: colors.line, width: 2),
          end: BorderSide(color: colors.line, width: 2),
          bottom: BorderSide(color: colors.line, width: 4),
        ),
        boxShadow: [
          BoxShadow(
            color: colors.ink.withValues(alpha: 0.34),
            offset: const Offset(0, 22),
            blurRadius: 46,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: centered
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          if (header != null) ...[header!, const SizedBox(height: 10)],
          Text(
            title,
            textAlign: centered ? TextAlign.center : TextAlign.start,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: colors.ink,
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: 6),
            Text(
              message!,
              textAlign: centered ? TextAlign.center : TextAlign.start,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.5,
                color: colors.muted,
              ),
            ),
          ],
          if (content != null) ...[const SizedBox(height: 10), content!],
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                for (var index = 0; index < actions.length; index++) ...[
                  if (index > 0) const SizedBox(width: 8),
                  Expanded(child: actions[index]),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Bottom sheet card with a drag handle.
class RBottomSheet extends StatelessWidget {
  const RBottomSheet({super.key, required this.child, this.title});

  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.fromSTEB(18, 10, 18, 18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadiusDirectional.vertical(
          top: Radius.circular(26),
        ),
        border: BorderDirectional(
          top: BorderSide(color: colors.line, width: 2),
          start: BorderSide(color: colors.line, width: 2),
          end: BorderSide(color: colors.line, width: 2),
          bottom: BorderSide(color: colors.line, width: 4),
        ),
        boxShadow: [
          BoxShadow(
            color: colors.ink.withValues(alpha: 0.34),
            offset: const Offset(0, -12),
            blurRadius: 34,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsetsDirectional.only(bottom: 12),
              decoration: BoxDecoration(
                color: colors.line,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          if (title != null) ...[
            Text(
              title!,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: colors.ink,
              ),
            ),
            const SizedBox(height: 8),
          ],
          child,
        ],
      ),
    );
  }
}

/// Shows [RDialog] with the standard dimmed backdrop.
Future<T?> showRDialog<T>({
  required BuildContext context,
  required Widget child,
}) {
  return showDialog<T>(
    context: context,
    barrierColor: context.colors.bezel.withValues(alpha: 0.66),
    builder: (_) => Padding(
      padding: const EdgeInsetsDirectional.all(18),
      child: Center(child: child),
    ),
  );
}

/// Shows [RBottomSheet] with the standard dimmed backdrop.
Future<T?> showRBottomSheet<T>({
  required BuildContext context,
  required Widget child,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: context.colors.bezel.withValues(alpha: 0.66),
    builder: (_) => Padding(
      padding: const EdgeInsetsDirectional.all(12),
      child: SafeArea(top: false, child: child),
    ),
  );
}
