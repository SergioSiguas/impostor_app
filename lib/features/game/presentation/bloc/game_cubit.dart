import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:impostor_app/features/game/domain/entities/player.dart';
import 'package:impostor_app/features/game/domain/entities/room.dart';
import 'package:impostor_app/features/game/domain/repositories/room_repository.dart';
import 'package:impostor_app/features/game/data/datasources/words_local_datasource.dart';

abstract class GameState extends Equatable {
  @override
  List<Object?> get props => [];
}

class GameInitial extends GameState {}

class GameLoading extends GameState {}

class GameLobby extends GameState {
  final Room room;
  final Player me;
  GameLobby({required this.room, required this.me});
  @override
  List<Object?> get props => [room, me];
}

class GameError extends GameState {
  final String message;
  GameError(this.message);
  @override
  List<Object?> get props => [message];
}

class GameRoundActive extends GameState {
  // ...

  final Room room;
  final Player me;
  final bool isCardRevealed;
  final Set<String> voters; // IDs of players who have voted

  GameRoundActive({
    required this.room,
    required this.me,
    this.isCardRevealed = false,
    this.voters = const {},
  });

  @override
  List<Object?> get props => [room, me, isCardRevealed, voters];

  GameRoundActive copyWith({
    Room? room,
    Player? me,
    bool? isCardRevealed,
    Set<String>? voters,
  }) {
    return GameRoundActive(
      room: room ?? this.room,
      me: me ?? this.me,
      isCardRevealed: isCardRevealed ?? this.isCardRevealed,
      voters: voters ?? this.voters,
    );
  }
}

class GameFinished extends GameState {
  final Room room;
  final String winner; // "Impostor" or "Crew"
  final String secretWord;

  GameFinished({
    required this.room,
    required this.winner,
    required this.secretWord,
  });

  @override
  List<Object?> get props => [room, winner, secretWord];
}

class GameRoundMessage extends GameState {
  final Room room;
  final Player me;
  final String message;
  final bool isElimination;

  GameRoundMessage({
    required this.room,
    required this.me,
    required this.message,
    this.isElimination = false,
  });

  @override
  List<Object?> get props => [room, me, message, isElimination];
}

class GameRoundStarting extends GameState {
  final Room room;
  final Player me;
  GameRoundStarting({required this.room, required this.me});
  @override
  List<Object?> get props => [room, me];
}

class GameImpostorGuessing extends GameState {
  // ... existing GameImpostorGuessing ...
  final Room room;
  final Player me;

  GameImpostorGuessing({required this.room, required this.me});

  @override
  List<Object?> get props => [room, me];
}

class GameCubit extends Cubit<GameState> {
  final RoomRepository roomRepository;
  final String playerId;
  final String roomId;
  final WordsLocalDataSource wordsDataSource;

  GameCubit({
    required this.roomRepository,
    required this.wordsDataSource,
    required this.playerId,
    required this.roomId,
  }) : super(GameInitial()) {
    _subscribeToRoom();
  }

  StreamSubscription? _roomSubscription;
  Timer? _heartbeatTimer;
  Timer? _cleanupTimer;

  void _subscribeToRoom() {
    emit(GameLoading());
    // Start Heartbeat
    _heartbeatTimer?.cancel();
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      roomRepository.sendHeartbeat(roomId, playerId);
    });

    // Start Cleanup Monitor (runs always, but only acts if host)
    _cleanupTimer?.cancel();
    _cleanupTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (state is GameLobby) {
        if ((state as GameLobby).me.isHost) {
          roomRepository.cleanupInactivePlayers(roomId);
        }
      } else if (state is GameRoundActive) {
        if ((state as GameRoundActive).me.isHost) {
          roomRepository.cleanupInactivePlayers(roomId);
        }
      } else if (state is GameRoundStarting) {
        if ((state as GameRoundStarting).me.isHost) {
          roomRepository.cleanupInactivePlayers(roomId);
        }
      } else if (state is GameImpostorGuessing) {
        if ((state as GameImpostorGuessing).me.isHost) {
          roomRepository.cleanupInactivePlayers(roomId);
        }
      }
      // Add other states if needed where host should clean up
    });

    _roomSubscription = roomRepository
        .streamRoom(roomId)
        .listen(
          (room) {
            if (isClosed) return;
            if (room.status == GameStatus.finished) {
              // ...
              emit(
                GameFinished(
                  room: room,
                  winner: room.winner ?? "Unknown",
                  secretWord: room.currentWord ?? "???",
                ),
              );
            } else if (room.status == GameStatus.lobby) {
              _processLobbyUpdate(room);
            } else if (room.status == GameStatus.roundStarting) {
              final me = room.players.firstWhere((p) => p.id == playerId);
              emit(GameRoundStarting(room: room, me: me));

              // Host auto-advance logic
              if (me.isHost) {
                _scheduleRoundStart(room);
              }
            } else if (room.status == GameStatus.impostorGuessing) {
              final me = room.players.firstWhere((p) => p.id == playerId);
              emit(GameImpostorGuessing(room: room, me: me));
            } else {
              _processRoomUpdate(room);
            }
          },
          onError: (e) {
            if (!isClosed) emit(GameError("Error de conexión: $e"));
          },
        );
  }

  // ...

  void _processLobbyUpdate(Room room) {
    try {
      final me = room.players.firstWhere((p) => p.id == playerId);
      emit(GameLobby(room: room, me: me));
    } catch (e) {
      // Player might not be in list yet or error
    }
  }

  Future<void> startGame() async {
    if (state is! GameLobby) return;
    final lobbyState = state as GameLobby;
    if (!lobbyState.me.isHost) return; // Only host

    try {
      // 1. Get random category/word
      final categories = await wordsDataSource.getCategories();
      final randomCat = (categories..shuffle()).first;
      final randomWord = (randomCat.words..shuffle()).first;

      // 2. Pick impostor
      final players = lobbyState.room.players;
      final randomPlayer = (players..shuffle()).first;

      // 3. Pick random starter player
      final startingPlayer = (players..shuffle()).first;

      // 4. Call repo
      await roomRepository.startGame(
        roomId,
        randomCat.name,
        randomWord,
        randomPlayer.id,
        startingPlayer.id,
      );
    } catch (e) {
      emit(GameError("Error iniciando partida: $e"));
    }
  }

  // Helper scheduled task
  Timer? _roundStartTimer;

  void _scheduleRoundStart(Room room) {
    _roundStartTimer?.cancel();
    _roundStartTimer = Timer(const Duration(seconds: 4), () {
      if (state is GameRoundStarting && !isClosed) {
        final newRoom = room.copyWith(status: GameStatus.inProgress);
        roomRepository.updateRoom(newRoom);
      }
    });
  }

  @override
  Future<void> close() {
    _roundStartTimer?.cancel();
    _roomSubscription?.cancel();
    return super.close();
  }

  Future<void> initiateImpostorGuess() async {
    final currentRoom = state is GameRoundActive
        ? (state as GameRoundActive).room
        : (state is GameLobby ? (state as GameLobby).room : null);

    if (currentRoom == null) return;

    final updatedRoom = Room(
      id: currentRoom.id,
      players: currentRoom.players,
      status: GameStatus.impostorGuessing,
      currentCategory: currentRoom.currentCategory,
      currentWord: currentRoom.currentWord,
      currentRound: currentRoom.currentRound,
      winner: currentRoom.winner,
      votes: currentRoom.votes,
    );

    try {
      await roomRepository.updateRoom(updatedRoom);
    } catch (e) {
      emit(GameError("Error iniciando adivinanza: $e"));
    }
  }

  Future<void> verifyImpostorGuess(String guess) async {
    Room? currentRoom;
    if (state is GameImpostorGuessing) {
      currentRoom = (state as GameImpostorGuessing).room;
    } else if (state is GameRoundActive) {
      currentRoom = (state as GameRoundActive).room;
    }

    if (currentRoom == null) return;

    final secretWord = currentRoom.currentWord ?? "";
    final isCorrect = _normalize(guess) == _normalize(secretWord);

    final winner = isCorrect ? "Impostor" : "Crew";

    await _finalizeGame(currentRoom, winner);
    // Local emit
    emit(
      GameFinished(room: currentRoom, winner: winner, secretWord: secretWord),
    );
  }

  String _normalize(String input) {
    String normalized = input.trim().toLowerCase();

    // Manual replacements for vowels with accents
    normalized = normalized.replaceAll('á', 'a');
    normalized = normalized.replaceAll('é', 'e');
    normalized = normalized.replaceAll('í', 'i');
    normalized = normalized.replaceAll('ó', 'o');
    normalized = normalized.replaceAll('ú', 'u');
    normalized = normalized.replaceAll('ü', 'u'); // Just in case

    return normalized;
  }

  void toggleCardVisibility() {
    if (state is GameRoundActive) {
      final s = state as GameRoundActive;
      emit(s.copyWith(isCardRevealed: !s.isCardRevealed));
    }
  }

  Future<void> vote(Player playerToEliminate) async {
    try {
      await roomRepository.votePlayer(roomId, playerId, playerToEliminate.id);
    } catch (e) {
      emit(GameError("Error al votar: $e"));
    }
  }

  void _processRoomUpdate(Room room) {
    try {
      final me = room.players.firstWhere((p) => p.id == playerId);
      final isGameActive =
          room.status != GameStatus.lobby && room.status != GameStatus.finished;

      // 1. Host Check: If no host, elect new one
      final hostExists = room.players.any((p) => p.isHost);
      if (!hostExists && room.players.isNotEmpty) {
        // Deterministic election: First player takes lead
        if (room.players.first.id == playerId) {
          final updatedPlayers = room.players.map((p) {
            return p.id == playerId ? p.copyWith(isHost: true) : p;
          }).toList();

          final newStatus = isGameActive ? GameStatus.finished : room.status;

          String? newWinner = room.winner;
          if (isGameActive) {
            newWinner = "Cancelled:HostLeft:${room.players.first.name}";
          }

          final newRoom = room.copyWith(
            players: updatedPlayers,
            status: newStatus,
            winner: newWinner,
          );
          roomRepository.updateRoom(newRoom);
        }
        return;
      }

      // 2. Impostor Check: If game active and no impostor, Cancel
      if (isGameActive) {
        final impostorExists = room.players.any((p) => p.isImpostor);
        if (!impostorExists) {
          String impostorName = "Desconocido";
          // Try to find name from old state
          if (state is GameRoundActive) {
            final oldP = (state as GameRoundActive).room.players.firstWhere(
              (p) => p.isImpostor,
              orElse: () => const Player(
                id: '',
                name: 'Desconocido',
                isHost: false,
                isImpostor: true,
              ),
            );
            impostorName = oldP.name;
          } else if (state is GameImpostorGuessing) {
            final oldP = (state as GameImpostorGuessing).room.players
                .firstWhere(
                  (p) => p.isImpostor,
                  orElse: () => const Player(
                    id: '',
                    name: 'Desconocido',
                    isHost: false,
                    isImpostor: true,
                  ),
                );
            impostorName = oldP.name;
          }

          _finalizeGame(room, "Cancelled:ImpostorLeft:$impostorName");
          return;
        }
      }

      // 3. Min Players Check
      if (isGameActive && room.players.length < 3) {
        _finalizeGame(room, "Cancelled:MinPlayers");
        return;
      }

      // Calculate active players
      final activePlayersCount = room.players
          .where((p) => !p.isEliminated)
          .length;
      final votesCount = room.votes.length;

      bool shouldCalculate =
          votesCount >= activePlayersCount && activePlayersCount > 0;

      if (shouldCalculate && state is GameRoundActive) {
        _calculateResult(room, me);
        return;
      }

      if (state is GameRoundActive) {
        final current = state as GameRoundActive;
        emit(
          current.copyWith(room: room, me: me, voters: room.votes.keys.toSet()),
        );
      } else if (state is! GameRoundMessage && state is! GameFinished) {
        emit(
          GameRoundActive(room: room, me: me, voters: room.votes.keys.toSet()),
        );
      }
    } catch (e) {
      // Player not found
    }
  }

  Future<void> continueGame() async {
    if (state is GameRoundMessage) {
      final msgState = state as GameRoundMessage;
      emit(GameRoundActive(room: msgState.room, me: msgState.me));
    }
  }

  void _calculateResult(Room room, Player me) {
    final voteCounts = <String, int>{};
    room.votes.forEach((voterId, votedId) {
      voteCounts[votedId] = (voteCounts[votedId] ?? 0) + 1;
    });

    if (voteCounts.isEmpty) return;

    int maxVotes = 0;
    voteCounts.values.forEach((count) {
      if (count > maxVotes) maxVotes = count;
    });

    final List<String> mostVotedIds = [];
    voteCounts.forEach((id, count) {
      if (count == maxVotes) {
        mostVotedIds.add(id);
      }
    });

    if (mostVotedIds.length > 1) {
      // Tie
      final updatedRoom = Room(
        id: room.id,
        players: room.players,
        status: room.status,
        currentRound: room.currentRound + 1,
        currentCategory: room.currentCategory,
        currentWord: room.currentWord,
        winner: room.winner,
        votes: {},
      );

      if (me.isHost) {
        _advanceRound(updatedRoom);
      }

      emit(
        GameRoundMessage(
          room: updatedRoom,
          me: me,
          message:
              "Empate (${mostVotedIds.length} jug. con $maxVotes votos). Nadie eliminado.",
          isElimination: false,
        ),
      );
      return;
    }

    final mostVotedId = mostVotedIds.first;
    final eliminatedPlayer = room.players.firstWhere(
      (p) => p.id == mostVotedId,
      orElse: () => room.players.first,
    );

    final secretWord = room.currentWord ?? "???";

    if (eliminatedPlayer.isImpostor) {
      if (me.isHost) {
        _finalizeGame(room, "Crew");
      }
      emit(GameFinished(room: room, winner: "Crew", secretWord: secretWord));
    } else {
      final updatedPlayers = room.players.map((p) {
        if (p.id == eliminatedPlayer.id) {
          return p.copyWith(isEliminated: true);
        }
        return p;
      }).toList();

      final activePlayersCount = updatedPlayers
          .where((p) => !p.isEliminated)
          .length;

      if (activePlayersCount <= 2) {
        if (me.isHost) {
          _finalizeGame(room, "Impostor");
        }
        emit(
          GameFinished(room: room, winner: "Impostor", secretWord: secretWord),
        );
        return;
      }

      final updatedRoom = Room(
        id: room.id,
        players: updatedPlayers,
        status: room.status,
        currentRound: room.currentRound + 1,
        currentCategory: room.currentCategory,
        currentWord: room.currentWord,
        winner: room.winner,
        votes: {},
      );

      if (me.isHost) {
        _advanceRound(updatedRoom);
      }

      final updatedMe = updatedPlayers.firstWhere((p) => p.id == me.id);

      emit(
        GameRoundMessage(
          room: updatedRoom,
          me: updatedMe,
          message: "${eliminatedPlayer.name} NO ERA El Impostor...",
          isElimination: true,
        ),
      );
    }
  }

  Future<void> _finalizeGame(Room room, String winner) async {
    final finishedRoom = Room(
      id: room.id,
      players: room.players,
      status: GameStatus.finished,
      currentCategory: room.currentCategory,
      currentWord: room.currentWord,
      currentRound: room.currentRound,
      winner: winner,
      votes: room.votes,
    );
    await roomRepository.updateRoom(finishedRoom);
  }

  Future<void> resetGame() async {
    if (state is! GameFinished) return;
    final finishedState = state as GameFinished;
    final room = finishedState.room;

    final resetPlayers = room.players
        .map((p) => p.copyWith(isImpostor: false, isEliminated: false))
        .toList();

    final resetRoom = Room(
      id: room.id,
      players: resetPlayers,
      status: GameStatus.lobby,
      currentCategory: null,
      currentWord: null,
      currentRound: 0,
      votes: {},
      winner: null,
    );

    try {
      await roomRepository.updateRoom(resetRoom);
    } catch (e) {
      emit(GameError("Error reseteando partida: $e"));
    }
  }

  Future<void> _advanceRound(Room updatedRoom) async {
    await roomRepository.updateRoom(updatedRoom);
  }
}
