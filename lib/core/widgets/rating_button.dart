import 'package:material_ui/material_ui.dart';
import 'package:rattha/core/theme/app_colors.dart';
import 'package:rattha/core/theme/ratt_tokens.dart';

/// The four FSRS answer buttons. Colours are fixed in every theme.
enum Rating { again, hard, good, easy }

/// Chunky fixed-colour rating button with a next-interval preview.
class RatingButton extends StatefulWidget {
  const RatingButton({
    super.key,
    required this.rating,
    required this.label,
    this.timeLabel,
    this.onPressed,
  });

  final Rating rating;
  final String label;
  final String? timeLabel;
  final VoidCallback? onPressed;

  @override
  State<RatingButton> createState() => _RatingButtonState();
}

class _RatingButtonState extends State<RatingButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enabled = widget.onPressed != null;
    final background = _background(widget.rating, colors);
    final lip = _lip(widget.rating, colors);

    final button = AnimatedContainer(
      duration: const Duration(milliseconds: 100),
      curve: Curves.easeOut,
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 4,
        vertical: 10,
      ),
      transform: Matrix4.translationValues(0, _pressed ? 2 : 0, 0),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(15),
        border: Border(
          bottom: BorderSide(color: lip, width: _pressed ? 2 : 4),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            widget.label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: colors.btnPrimaryInk,
            ),
          ),
          if (widget.timeLabel != null) ...[
            const SizedBox(height: 2),
            Text(
              widget.timeLabel!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: colors.btnPrimaryInk.withValues(alpha: 0.94),
              ),
            ),
          ],
        ],
      ),
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.timeLabel == null
          ? widget.label
          : '${widget.label}, ${widget.timeLabel}',
      child: Opacity(
        opacity: enabled ? 1 : 0.5,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(15),
            onTap: widget.onPressed,
            onHighlightChanged: enabled
                ? (highlighted) => setState(() => _pressed = highlighted)
                : null,
            child: button,
          ),
        ),
      ),
    );
  }

  Color _background(Rating rating, AppColors colors) {
    return switch (rating) {
      Rating.again => colors.ansAgain,
      Rating.hard => colors.ansHard,
      Rating.good => colors.ansGood,
      Rating.easy => colors.ansEasy,
    };
  }

  Color _lip(Rating rating, AppColors colors) {
    return switch (rating) {
      Rating.again => colors.ansAgainLip,
      Rating.hard => colors.ansHardLip,
      Rating.good => colors.ansGoodLip,
      Rating.easy => colors.ansEasyLip,
    };
  }
}
