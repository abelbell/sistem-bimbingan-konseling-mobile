import 'package:flutter/material.dart';

class DotsIndicator extends StatelessWidget {
  final int totalDots;
  final int currentDot;
  final Color activeColor;
  final Color inactiveColor;
  final double dotSize;

  const DotsIndicator({
    Key? key,
    required this.totalDots,
    required this.currentDot,
    this.activeColor = Colors.blue,
    this.inactiveColor = Colors.grey,
    this.dotSize = 8.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        totalDots,
        (index) => Container(
          margin: EdgeInsets.symmetric(horizontal: 4),
          width: dotSize,
          height: dotSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: index == currentDot ? activeColor : inactiveColor,
          ),
        ),
      ),
    );
  }
}
