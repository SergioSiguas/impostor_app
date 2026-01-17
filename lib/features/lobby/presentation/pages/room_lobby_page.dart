// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:impostor_app/core/util/colors.dart';
import 'package:impostor_app/core/util/responsive.dart';
import 'package:impostor_app/features/game/presentation/bloc/game_cubit.dart';
import 'package:impostor_app/features/game/presentation/pages/game_page.dart';
import 'package:impostor_app/injection_container.dart';

class RoomLobbyPage extends StatelessWidget {
  final String roomId;
  final String playerId;

  const RoomLobbyPage({
    super.key,
    required this.roomId,
    required this.playerId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GameCubit(
        roomRepository: sl(),
        wordsDataSource: sl(),
        playerId: playerId,
        roomId: roomId,
      ),
      child: const _RoomLobbyView(),
    );
  }
}

class _RoomLobbyView extends StatefulWidget {
  const _RoomLobbyView();

  @override
  State<_RoomLobbyView> createState() => _RoomLobbyViewState();
}

class _RoomLobbyViewState extends State<_RoomLobbyView>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.detached) {
      // User is likely leaving efficiently.
      // NOTE: This might be tricky because async calls may not complete if app is killed instantly.
      // But it handles backgrounding nicely.
      // Ideally we would want a "leave room" explicit button too.
      _leaveRoom();
    }
  }

  void _leaveRoom() {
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
        if (state is GameRoundActive || state is GameRoundStarting) {
          final room = state is GameRoundActive
              ? state.room
              : (state as GameRoundStarting).room;
          final me = state is GameRoundActive
              ? state.me
              : (state as GameRoundStarting).me;

          // Navigate to Game Page when round starts
          // We use pushReplacement to swap the lobby for the game
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => GamePage(roomId: room.id, playerId: me.id),
            ),
          );
        }
      },
      builder: (context, state) {
        if (state is GameLoading ||
            state is GameInitial ||
            state is GameRoundStarting) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (state is GameLobby) {
          final isHost = state.me.isHost;
          return PopScope(
            canPop: true,
            onPopInvokedWithResult: (didPop, result) {
              if (didPop) {
                // User pressed back button (AppBar or System)
                _leaveRoom();
              }
            },
            child: Scaffold(
              backgroundColor: AppColors.background,
              appBar: AppBar(
                title: Text("Sala ${state.room.id}"),
                backgroundColor: Colors.transparent,
                elevation: 0,
              ),
              body: Column(
                children: [
                  SizedBox(height: Responsive.hp(2)),
                  Text(
                    "Esperando jugadores...",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: Responsive.dp(18),
                    ),
                  ),
                  SizedBox(height: Responsive.hp(1)),
                  Text(
                    "${state.room.players.length} conectados",
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: Responsive.dp(24),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: Responsive.hp(3)),
                  Expanded(
                    child: ListView.builder(
                      itemCount: state.room.players.length,
                      itemBuilder: (context, index) {
                        final player = state.room.players[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppColors.secondary,
                            radius: Responsive.dp(20),
                            child: Text(
                              player.name[0].toUpperCase(),
                              style: TextStyle(fontSize: Responsive.dp(16)),
                            ),
                          ),
                          title: Text(
                            player.name,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: Responsive.dp(16),
                            ),
                          ),
                          trailing: player.isHost
                              ? Icon(
                                  Icons.star,
                                  color: Colors.yellow,
                                  size: Responsive.dp(24),
                                )
                              : null,
                        );
                      },
                    ),
                  ),
                  if (isHost)
                    Padding(
                      padding: EdgeInsets.all(Responsive.wp(6)),
                      child: SizedBox(
                        width: double.infinity,
                        height: Responsive.hp(7),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                Responsive.dp(16),
                              ),
                            ),
                          ),
                          onPressed: state.room.players.length < 3
                              ? null
                              : () {
                                  context.read<GameCubit>().startGame();
                                },
                          child: Text(
                            state.room.players.length < 3
                                ? "Mínimo 3 jugadores"
                                : "INICIAR PARTIDA",
                            style: TextStyle(
                              fontSize: Responsive.dp(18),
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    Padding(
                      padding: EdgeInsets.all(Responsive.wp(6)),
                      child: Text(
                        "Esperando al anfitrión...",
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontSize: Responsive.dp(16),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        }

        return const Scaffold(
          backgroundColor: AppColors.background,
          body: Center(
            child: Text(
              "Estado desconocido",
              style: TextStyle(color: Colors.white),
            ),
          ),
        );
      },
    );
  }
}
