import 'package:flutter/material.dart';

class PaddedCard extends StatelessWidget {
  const PaddedCard({
    required this.child,
    this.padding,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: padding ??
            const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        child: child,
      ),
    );
  }
}
