import 'package:flutter/material.dart';
import '../../../../core/util/colors.dart';
import '../../../../core/util/responsive.dart';

class GameResultPage extends StatelessWidget {
  final String winner; // "Impostor" or "Crew"
  final String secretWord;
  final String impostorName;
  final VoidCallback onResetGame;
  final bool isHost;

  const GameResultPage({
    super.key,
    required this.winner,
    required this.secretWord,
    required this.impostorName,
    required this.onResetGame,
    required this.isHost,
  });

  @override
  Widget build(BuildContext context) {
    final bool isCancelled = winner.toLowerCase().startsWith("cancelled");
    final bool impostorWon =
        !isCancelled && winner.toLowerCase().contains("impostor");

    String cancelMessage = "Partida Cancelada";
    String cancelReason = "No hay suficientes jugadores.";

    if (isCancelled) {
      final parts = winner.split(":");
      // Example: "Cancelled:ImpostorLeft:Name"
      // Example: "Cancelled:HostLeft:Name"
      // Example: "Cancelled:MinPlayers" (or just "Cancelled")

      if (parts.length > 2) {
        final reason = parts[1];
        final name = parts[2];
        if (reason == "ImpostorLeft") {
          cancelReason = "El Impostor ($name) se salió de la partida.";
        } else if (reason == "HostLeft") {
          cancelReason = "El anfitrión se salió. Nuevo anfitrión: $name";
        }
      } else if (parts.length > 1 && parts[1] == "MinPlayers") {
        cancelReason = "No hay suficientes jugadores (mínimo 3).";
      }
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isCancelled
                  ? Icons.error_outline
                  : (impostorWon
                        ? Icons.sentiment_very_dissatisfied
                        : Icons.sentiment_very_satisfied),
              size: Responsive.dp(100),
              color: isCancelled
                  ? Colors.orange
                  : (impostorWon ? Colors.red : Colors.green),
            ),
            SizedBox(height: Responsive.hp(3)),
            Text(
              isCancelled
                  ? cancelMessage
                  : (impostorWon ? "¡EL IMPOSTOR GANA!" : "¡LOS AMIGOS GANAN!"),
              style: TextStyle(
                color: isCancelled
                    ? Colors.orangeAccent
                    : (impostorWon ? Colors.redAccent : Colors.greenAccent),
                fontSize: Responsive.dp(32),
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            if (isCancelled) ...[
              SizedBox(height: Responsive.hp(1)),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: Responsive.wp(5)),
                child: Text(
                  cancelReason,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: Responsive.dp(18),
                  ),
                ),
              ),
            ],
            SizedBox(height: Responsive.hp(3)),
            Text(
              "El impostor era:",
              style: TextStyle(
                color: Colors.white70,
                fontSize: Responsive.dp(18),
              ),
            ),
            SizedBox(height: Responsive.hp(0.5)),
            Text(
              impostorName,
              style: TextStyle(
                color: Colors.redAccent,
                fontSize: Responsive.dp(24),
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: Responsive.hp(3)),
            Text(
              "La palabra era:",
              style: TextStyle(
                color: Colors.white70,
                fontSize: Responsive.dp(18),
              ),
            ),
            SizedBox(height: Responsive.hp(0.5)),
            Text(
              secretWord,
              style: TextStyle(
                color: Colors.white,
                fontSize: Responsive.dp(28),
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: Responsive.hp(5)),
            if (isHost)
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: EdgeInsets.symmetric(
                    horizontal: Responsive.wp(10),
                    vertical: Responsive.hp(2),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Responsive.dp(30)),
                  ),
                ),
                onPressed: onResetGame,
                child: Text(
                  "Volver al Lobby",
                  style: TextStyle(
                    fontSize: Responsive.dp(18),
                    color: Colors.white,
                  ),
                ),
              )
            else
              Column(
                children: [
                  const CircularProgressIndicator(color: Colors.white70),
                  SizedBox(height: Responsive.hp(2)),
                  Text(
                    "Esperando al anfitrión...",
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: Responsive.dp(16),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
