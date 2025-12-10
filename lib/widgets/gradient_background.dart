import 'package:flutter/material.dart';

class GradientBackground extends StatelessWidget {
  final Widget child;
  final bool isDarkMode;

  const GradientBackground({super.key, required this.child, required this.isDarkMode});

  @override
  Widget build(BuildContext context) {
    // We can allow passing strict colors or using the theme, 
    // but here we define the gradient based on mode directly or use AppTheme constants if imported.
    // For simplicity, defining inline or using helper.
    
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDarkMode
              ? [const Color(0xFF1A237E), const Color(0xFF3949AB), const Color(0xFF121212)]
              : [const Color(0xFF4FC3F7), const Color(0xFFE1F5FE), const Color(0xFFFFFFFF)],
        ),
      ),
      child: SafeArea(child: child),
    );
  }
}
