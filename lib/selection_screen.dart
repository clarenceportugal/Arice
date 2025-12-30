import 'package:flutter/material.dart';
import 'dart:ui';
import 'home_screen.dart';
import 'login_screen.dart';

class SelectionScreen extends StatelessWidget {
  const SelectionScreen({super.key});

  // Responsive helper methods
  bool _isSmallScreen(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    return height < 700;
  }
  
  bool _isVerySmallScreen(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    return height < 600;
  }
  
  double _getResponsiveFontSize(BuildContext context, double small, double medium, [double? large]) {
    if (_isVerySmallScreen(context)) return small;
    if (_isSmallScreen(context)) return medium;
    return large ?? medium;
  }
  
  double _getResponsivePadding(BuildContext context, double small, double medium, [double? large]) {
    if (_isVerySmallScreen(context)) return small;
    if (_isSmallScreen(context)) return medium;
    return large ?? medium;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background image
          Positioned.fill(
            child: Image.asset(
              'assets/images/bg.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(color: Colors.grey[300]);
              },
            ),
          ),
          // Blurred and darkened overlay
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.4),
                ),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
                  child: Container(
                    color: Colors.transparent,
                  ),
                ),
              ),
            ),
          ),
          // Content overlay
          SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Customer Button
            Container(
              margin: EdgeInsets.symmetric(
                horizontal: _getResponsivePadding(context, 16, 20, 24),
              ),
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    PageRouteBuilder(
                      pageBuilder: (context, animation, secondaryAnimation) => const HomeScreen(),
                      transitionDuration: Duration.zero,
                      reverseTransitionDuration: Duration.zero,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(
                    vertical: _getResponsivePadding(context, 16, 18, 20),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                ),
                child: Text(
                  'Customer',
                  style: TextStyle(
                    fontSize: _getResponsiveFontSize(context, 16, 18, 20),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            SizedBox(height: _getResponsivePadding(context, 24, 28, 32)),
            // Admin Button
            Container(
              margin: EdgeInsets.symmetric(
                horizontal: _getResponsivePadding(context, 16, 20, 24),
              ),
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    PageRouteBuilder(
                      pageBuilder: (context, animation, secondaryAnimation) => const LoginScreen(),
                      transitionDuration: Duration.zero,
                      reverseTransitionDuration: Duration.zero,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(
                    vertical: _getResponsivePadding(context, 16, 18, 20),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                ),
                child: Text(
                  'Admin',
                  style: TextStyle(
                    fontSize: _getResponsiveFontSize(context, 16, 18, 20),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

