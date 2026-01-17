import 'package:flutter/material.dart';
import '../../../../core/util/colors.dart';
import '../../../../core/util/responsive.dart';
import '../../domain/entities/room.dart';

class RoundStartView extends StatelessWidget {
  final Room room;

  const RoundStartView({super.key, required this.room});

  @override
  Widget build(BuildContext context) {
    final startingPlayer = room.players.firstWhere(
      (p) => p.id == room.startingPlayerId,
      orElse: () => room.players.first,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "RONDA ${room.currentRound}",
              style: TextStyle(
                color: Colors.white,
                fontSize: Responsive.dp(40),
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            SizedBox(height: Responsive.hp(5)),
            Text(
              "Inicia:",
              style: TextStyle(
                color: Colors.white70,
                fontSize: Responsive.dp(24),
              ),
            ),
            SizedBox(height: Responsive.hp(2)),
            Container(
              padding: EdgeInsets.all(Responsive.wp(5)),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primary,
                  width: Responsive.dp(4),
                ),
              ),
              child: Text(
                startingPlayer.name[0].toUpperCase(),
                style: TextStyle(
                  fontSize: Responsive.dp(60),
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            SizedBox(height: Responsive.hp(2)),
            Text(
              startingPlayer.name,
              style: TextStyle(
                color: AppColors.primary,
                fontSize: Responsive.dp(32),
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: Responsive.hp(1)),
            Text(
              "Preparando partida...",
              style: TextStyle(
                color: Colors.white30,
                fontSize: Responsive.dp(16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
