import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../injection_container.dart';
import '../../../../core/util/colors.dart';
import '../../../../core/util/responsive.dart';
import '../bloc/game_cubit.dart';
import '../widgets/role_card.dart';
import '../widgets/round_start_view.dart';
import 'game_result_page.dart';
import 'game_round_result_page.dart';
import 'package:impostor_app/features/lobby/presentation/pages/room_lobby_page.dart';

class GamePage extends StatelessWidget {
  final String roomId;
  final String playerId;

  const GamePage({super.key, required this.roomId, required this.playerId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GameCubit(
        roomRepository: sl(),
        wordsDataSource: sl(),
        playerId: playerId,
        roomId: roomId,
      ),
      child: const GameView(),
    );
  }
}

class GameView extends StatefulWidget {
  const GameView({super.key});

  @override
  State<GameView> createState() => _GameViewState();
}

class _GameViewState extends State<GameView> with WidgetsBindingObserver {
  final TextEditingController _guessController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _guessController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.detached) {
      _leaveGame();
    }
  }

  void _leaveGame() {
    try {
      if (!mounted) return;
      final cubit = context.read<GameCubit>();
      cubit.roomRepository.removePlayer(cubit.roomId, cubit.playerId);
    } catch (e) {
      // Ignore
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GameCubit, GameState>(
      listener: (context, state) {
        if (state is GameLobby) {
          final cubit = context.read<GameCubit>();
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  RoomLobbyPage(roomId: cubit.roomId, playerId: cubit.playerId),
            ),
          );
        } else if (state is GameRoundMessage) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => GameRoundResultPage(
                message: state.message,
                isElimination: state.isElimination,
                onContinue: () {
                  Navigator.pop(context);
                  context.read<GameCubit>().continueGame();
                },
              ),
            ),
          );
        }
      },
      builder: (context, state) {
        if (state is GameLoading || state is GameInitial) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }

        if (state is GameRoundStarting) {
          return RoundStartView(room: state.room);
        }

        if (state is GameFinished) {
          return GameResultPage(
            winner: state.winner,
            secretWord: state.secretWord,
            impostorName: state.room.players
                .firstWhere(
                  (p) => p.isImpostor,
                  orElse: () => state.room.players.first,
                )
                .name,
            isHost: state.room.players
                .firstWhere(
                  (p) => p.id == context.read<GameCubit>().playerId,
                  orElse: () => state.room.players.first,
                )
                .isHost,
            onResetGame: () {
              context.read<GameCubit>().resetGame();
            },
          );
        }

        if (state is GameImpostorGuessing) {
          final isMeImpostor = state.me.isImpostor;

          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              title: Text(
                "Fase Final",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: Responsive.dp(20),
                ),
              ),
              centerTitle: true,
              automaticallyImplyLeading: false,
            ),
            body: Padding(
              padding: EdgeInsets.all(Responsive.wp(6)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isMeImpostor) ...[
                    Text(
                      "¡ADIVINA LA PALABRA!",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: Responsive.dp(24),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: Responsive.hp(2)),
                    const Text(
                      "Si aciertas, ganas. Si fallas, pierdes.",
                      style: TextStyle(color: Colors.white70),
                    ),
                    SizedBox(height: Responsive.hp(4)),
                    TextField(
                      controller: _guessController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white10,
                        hintText: "Ingresa la palabra secreta...",
                        hintStyle: const TextStyle(color: Colors.white54),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            Responsive.dp(12),
                          ),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    SizedBox(height: Responsive.hp(4)),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: EdgeInsets.symmetric(
                          horizontal: Responsive.wp(10),
                          vertical: Responsive.hp(2),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            Responsive.dp(30),
                          ),
                        ),
                      ),
                      onPressed: () {
                        context.read<GameCubit>().verifyImpostorGuess(
                          _guessController.text,
                        );
                      },
                      child: Text(
                        "COMPROBAR",
                        style: TextStyle(
                          fontSize: Responsive.dp(18),
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ] else ...[
                    Icon(
                      Icons.security,
                      size: Responsive.dp(80),
                      color: AppColors.primary,
                    ),
                    SizedBox(height: Responsive.hp(2)),
                    Text(
                      "EL IMPOSTOR ESTÁ ADIVINANDO...",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: Responsive.dp(20),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: Responsive.hp(1)),
                    const Text(
                      "Si acierta, gana la partida.",
                      style: TextStyle(color: Colors.white54),
                    ),
                    SizedBox(height: Responsive.hp(4)),
                    const CircularProgressIndicator(color: Colors.white),
                  ],
                ],
              ),
            ),
          );
        }

        if (state is GameRoundActive) {
          return PopScope(
            canPop: true,
            onPopInvokedWithResult: (didPop, result) {
              if (didPop) {
                _leaveGame();
              }
            },
            child: Scaffold(
              backgroundColor: AppColors.background,
              appBar: AppBar(
                backgroundColor: Colors.transparent,
                centerTitle: true,
                title: Text(
                  "Ronda ${state.room.currentRound}",
                  style: const TextStyle(color: Colors.white),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.info_outline, color: Colors.white),
                    onPressed: () {},
                  ),
                ],
              ),
              body: Column(
                children: [
                  Expanded(
                    flex: 3,
                    child: Center(
                      child: RoleCard(
                        key: ValueKey(state.room.currentRound),
                        isImpostor: state.me.isImpostor,
                        secretWord: state.me.isImpostor
                            ? (state.room.currentCategory ?? "???")
                            : (state.room.currentWord ?? "???"),
                        isRevealed: false,
                        onTap: () {
                          context.read<GameCubit>().toggleCardVisibility();
                        },
                        onGuess: () {
                          context.read<GameCubit>().initiateImpostorGuess();
                        },
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: AppColors.cardColor,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(30),
                        ),
                      ),
                      child: Column(
                        children: [
                          Padding(
                            padding: EdgeInsets.all(Responsive.wp(4)),
                            child: Text(
                              "Jugadores",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: Responsive.dp(18),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Expanded(
                            child: ListView.builder(
                              itemCount: state.room.players.length,
                              itemBuilder: (context, index) {
                                final player = state.room.players[index];
                                final isMe = player.id == state.me.id;
                                final isStartingPlayer =
                                    player.id == state.room.startingPlayerId;

                                return Container(
                                  decoration: isStartingPlayer
                                      ? BoxDecoration(
                                          color: AppColors.primary.withOpacity(
                                            0.2,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                          border: Border.all(
                                            color: AppColors.primary,
                                          ),
                                        )
                                      : null,
                                  margin: EdgeInsets.symmetric(
                                    horizontal: Responsive.wp(2),
                                    vertical: Responsive.hp(0.5),
                                  ),
                                  child: ListTile(
                                    leading: CircleAvatar(
                                      radius: Responsive.dp(20),
                                      backgroundColor: player.isEliminated
                                          ? Colors.grey
                                          : AppColors.secondary,
                                      child: Text(
                                        player.name[0].toUpperCase(),
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: Responsive.dp(16),
                                        ),
                                      ),
                                    ),
                                    title: Row(
                                      children: [
                                        Text(
                                          player.name + (isMe ? " (Tú)" : ""),
                                          style: TextStyle(
                                            color: player.isEliminated
                                                ? Colors.grey
                                                : Colors.white,
                                            decoration: player.isEliminated
                                                ? TextDecoration.lineThrough
                                                : null,
                                            fontWeight: isStartingPlayer
                                                ? FontWeight.bold
                                                : FontWeight.normal,
                                            fontSize: Responsive.dp(16),
                                          ),
                                        ),
                                        if (state.voters.contains(
                                          player.id,
                                        )) ...[
                                          SizedBox(width: Responsive.wp(2)),
                                          Icon(
                                            Icons.check_circle,
                                            color: Colors.green,
                                            size: Responsive.dp(16),
                                          ),
                                        ],
                                        if (isStartingPlayer) ...[
                                          SizedBox(width: Responsive.wp(2)),
                                          Icon(
                                            Icons.star,
                                            color: Colors.amber,
                                            size: Responsive.dp(16),
                                          ),
                                        ],
                                      ],
                                    ),
                                    trailing: _buildTrailing(
                                      context,
                                      state,
                                      player,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (state is GameError) {
          return Scaffold(
            backgroundColor: AppColors.background,
            body: Center(
              child: Padding(
                padding: EdgeInsets.all(Responsive.wp(5)),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: Colors.orange,
                      size: Responsive.dp(80),
                    ),
                    SizedBox(height: Responsive.hp(2)),
                    Text(
                      "Ocurrió un error",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: Responsive.dp(24),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: Responsive.hp(1)),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: Responsive.dp(16),
                      ),
                    ),
                    SizedBox(height: Responsive.hp(3)),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: EdgeInsets.symmetric(
                          horizontal: Responsive.wp(8),
                          vertical: Responsive.hp(1.5),
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      child: const Text(
                        "Volver",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          body: Center(
            child: Text(
              "Estado Desconocido: ${state.runtimeType}",
              style: const TextStyle(color: Colors.white54),
            ),
          ),
        );
      },
    );
  }

  Widget? _buildTrailing(BuildContext context, GameRoundActive state, player) {
    if (player.id == state.me.id) return null;
    if (player.isEliminated || state.me.isEliminated) return null;

    final bool haveIVoted = state.voters.contains(state.me.id);

    if (haveIVoted) {
      return const Text(
        "Esperando...",
        style: TextStyle(color: Colors.white38),
      );
    }

    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Responsive.dp(20)),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: Responsive.wp(4),
          vertical: Responsive.hp(1),
        ),
      ),
      onPressed: () {
        context.read<GameCubit>().vote(player);
      },
      child: Text(
        "VOTAR",
        style: TextStyle(color: Colors.white, fontSize: Responsive.dp(12)),
      ),
    );
  }
}
