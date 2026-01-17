import 'package:flutter/material.dart';
import '../../../../core/util/colors.dart';
import '../../domain/entities/player.dart';

class VotingDialog extends StatelessWidget {
  final List<Player> players;
  final Function(Player) onVote;

  const VotingDialog({super.key, required this.players, required this.onVote});

  @override
  Widget build(BuildContext context) {
    // Filter out eliminated players if needed, though they shouldn't even be passed ideally.
    final candidatePlayers = players.where((p) => !p.isEliminated).toList();

    return AlertDialog(
      backgroundColor: AppColors.cardColor,
      title: const Text(
        "¿A quién quieres expulsar?",
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        textAlign: TextAlign.center,
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.separated(
          shrinkWrap: true,
          itemCount: candidatePlayers.length,
          separatorBuilder: (_, __) => const Divider(color: Colors.white24),
          itemBuilder: (context, index) {
            final player = candidatePlayers[index];
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.secondary,
                child: Text(
                  player.name[0].toUpperCase(),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              title: Text(
                player.name,
                style: const TextStyle(color: Colors.white),
              ),
              trailing: const Icon(Icons.front_hand, color: AppColors.primary),
              onTap: () {
                onVote(player);
                Navigator.of(context).pop();
              },
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text("Cancelar", style: TextStyle(color: Colors.grey)),
        ),
      ],
    );
  }
}
