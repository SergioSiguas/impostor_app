// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flip_card/flip_card.dart';
import '../../../../core/util/colors.dart';
import '../../../../core/util/responsive.dart';

class RoleCard extends StatelessWidget {
  final bool isImpostor;
  final String secretWord; // Or Category if Impostor
  final bool isRevealed;
  final VoidCallback onTap;
  final VoidCallback? onGuess; // Callback for Impostor to guess

  const RoleCard({
    super.key,
    required this.isImpostor,
    required this.secretWord,
    required this.isRevealed,
    required this.onTap,
    this.onGuess,
  });

  @override
  Widget build(BuildContext context) {
    return FlipCard(
      direction: FlipDirection.HORIZONTAL,
      front: _buildFront(),
      back: _buildBack(),
      onFlip: () {
        onTap();
      },
    );
  }

  Widget _buildFront() {
    return Container(
      key: const ValueKey('front'),
      width: Responsive.wp(75),
      height: Responsive.hp(60),
      decoration: BoxDecoration(
        color: AppColors.cardColor,
        borderRadius: BorderRadius.circular(Responsive.dp(24)),
        border: Border.all(
          color: AppColors.primary.withOpacity(0.5),
          width: Responsive.dp(2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: Responsive.dp(20),
            offset: Offset(0, Responsive.hp(1)),
          ),
        ],
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.touch_app,
              color: Colors.white54,
              size: Responsive.dp(64),
            ),
            SizedBox(height: Responsive.hp(2)),
            Text(
              "TOCA PARA REVELAR",
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: Responsive.dp(20),
                letterSpacing: 2,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBack() {
    return Container(
      key: const ValueKey('back'),
      width: Responsive.wp(75),
      height: Responsive.hp(60),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isImpostor
              ? [const Color(0xFFB71C1C), const Color(0xFFD32F2F)]
              : [const Color(0xFF1565C0), const Color(0xFF1E88E5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(Responsive.dp(24)),
        boxShadow: [
          BoxShadow(
            color: (isImpostor ? Colors.red : Colors.blue).withOpacity(0.6),
            blurRadius: Responsive.dp(30),
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            isImpostor ? "IMPOSTOR" : "AMIGO",
            style: TextStyle(
              color: Colors.white,
              fontSize: Responsive.dp(36),
              fontWeight: FontWeight.w900,
              letterSpacing: 3,
            ),
          ),
          SizedBox(height: Responsive.hp(1)),
          Icon(
            isImpostor ? Icons.security_rounded : Icons.supervised_user_circle,
            size: Responsive.dp(100),
            color: Colors.white,
          ),
          SizedBox(height: Responsive.hp(5)),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: Responsive.wp(5)),
            child: Container(
              padding: EdgeInsets.all(Responsive.wp(5)),
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(Responsive.dp(16)),
              ),
              child: Column(
                children: [
                  Text(
                    isImpostor ? "PISTA:" : "PALABRA:",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: Responsive.dp(14),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: Responsive.hp(1)),
                  Text(
                    secretWord,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: Responsive.dp(28),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isImpostor) ...[
            SizedBox(height: Responsive.hp(3)),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.red[900],
                padding: EdgeInsets.symmetric(
                  horizontal: Responsive.wp(8),
                  vertical: Responsive.hp(1.5),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Responsive.dp(30)),
                ),
              ),
              onPressed: onGuess,
              child: const Text(
                "ADIVINAR",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(height: Responsive.hp(1)),
            Text(
              "¡Nadie sabe que eres tú!",
              style: TextStyle(
                color: Colors.white70,
                fontSize: Responsive.dp(12),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
