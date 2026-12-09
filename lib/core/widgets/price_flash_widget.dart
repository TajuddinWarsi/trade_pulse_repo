import 'package:flutter/material.dart';
import 'package:trade_pulse/app/constants/app_colors.dart';
import 'package:trade_pulse/features/stocks/domain/stock.dart';

class PriceFlashWidget extends StatefulWidget {
  final String text;
  final PriceDirection direction;
  final TextStyle? style;
  final Duration flashDuration;

  const PriceFlashWidget({
    super.key,
    required this.text,
    required this.direction,
    this.style,
    this.flashDuration = const Duration(milliseconds: 600),
  });

  @override
  State<PriceFlashWidget> createState() => _PriceFlashWidgetState();
}

class _PriceFlashWidgetState extends State<PriceFlashWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Color?> _colorAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.flashDuration,
    );
    _setupAnimation(widget.direction);
  }

  void _setupAnimation(PriceDirection direction) {
    Color targetColor = Colors.transparent;
    if (direction == PriceDirection.up) {
      targetColor = AppColors.positiveLight;
    } else if (direction == PriceDirection.down) {
      targetColor = AppColors.negativeLight;
    }

    _colorAnimation = ColorTween(
      begin: targetColor,
      end: Colors.transparent,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    if (direction != PriceDirection.unchanged) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void didUpdateWidget(PriceFlashWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.text != oldWidget.text || widget.direction != oldWidget.direction) {
      _setupAnimation(widget.direction);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Color textColor = AppColors.neutral;
    if (widget.direction == PriceDirection.up) {
      textColor = AppColors.positive;
    } else if (widget.direction == PriceDirection.down) {
      textColor = AppColors.negative;
    }

    final defaultStyle = TextStyle(
      fontWeight: FontWeight.bold,
      fontSize: 14,
      color: textColor,
    );

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: _colorAnimation.value,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            widget.text,
            style: widget.style ?? defaultStyle,
          ),
        );
      },
    );
  }
}
