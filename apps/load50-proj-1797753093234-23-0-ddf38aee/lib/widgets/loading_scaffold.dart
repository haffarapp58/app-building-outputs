import 'package:flutter/material.dart';

class LoadingScaffold extends StatelessWidget {
  const LoadingScaffold({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    Widget bone({double? width, required double height, double radius = 12}) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(radius),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              bone(width: 150, height: 28, radius: 8),
              const SizedBox(height: 24),
              bone(width: double.infinity, height: 148, radius: 20),
              const SizedBox(height: 24),
              bone(width: 120, height: 18, radius: 6),
              const SizedBox(height: 12),
              for (var i = 0; i < 4; i++) ...<Widget>[
                bone(width: double.infinity, height: 76, radius: 16),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
