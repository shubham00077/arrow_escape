import 'package:flutter/material.dart';

/// In-game Arrow Puzzle / Arrow Escape labyrinth logo widget.
class ArrowAppIconWidget extends StatelessWidget {
  final double size;

  const ArrowAppIconWidget({super.key, this.size = 110});

  @override
  Widget build(BuildContext context) {
    final radius = size * 0.24;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFF040924),
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00B4FF).withValues(alpha: 0.35),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.asset(
          'images/app_logo.jpg',
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Icon(
              Icons.near_me_rounded,
              color: const Color(0xFF35E0FF),
              size: size * 0.5,
            );
          },
        ),
      ),
    );
  }
}
