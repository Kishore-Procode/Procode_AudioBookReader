import 'dart:math';
import 'package:flutter/material.dart';
import 'package:procode_offline_audiobook_player/core/theme/app_theme.dart';

class CustomWaveform extends StatefulWidget {
  final bool isPlaying;
  final int barCount;
  final double height;

  const CustomWaveform({
    Key? key,
    required this.isPlaying,
    this.barCount = 28,
    this.height = 40.0,
  }) : super(key: key);

  @override
  State<CustomWaveform> createState() => _CustomWaveformState();
}

class _CustomWaveformState extends State<CustomWaveform>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<double> _baseHeights = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    // Initialize base height multipliers
    for (int i = 0; i < widget.barCount; i++) {
      _baseHeights.add(0.2 + _random.nextDouble() * 0.8);
    }

    if (widget.isPlaying) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant CustomWaveform oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying != oldWidget.isPlaying) {
      if (widget.isPlaying) {
        _controller.repeat();
      } else {
        _controller.stop();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return SizedBox(
          height: widget.height,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: List.generate(widget.barCount, (index) {
              double multiplier = _baseHeights[index];
              if (widget.isPlaying) {
                // Fluctuates heights dynamically based on timer
                final value = _controller.value * 2 * pi;
                final offset = index * (pi / 6);
                multiplier = 0.3 + (sin(value + offset).abs() * 0.7);
              } else {
                multiplier = 0.15; // Low state when paused
              }

              return Container(
                width: 3.5,
                height: widget.height * multiplier,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(
                    widget.isPlaying ? 0.3 + (multiplier * 0.7) : 0.4,
                  ),
                  borderRadius: BorderRadius.circular(2.0),
                  boxShadow: widget.isPlaying
                      ? [
                          BoxShadow(
                            color: AppTheme.primary.withOpacity(0.3),
                            blurRadius: 4,
                            spreadRadius: 0.5,
                          )
                        ]
                      : null,
                ),
              );
            }),
          ),
        );
      },
    );
  }
}
