import 'package:equatable/equatable.dart';
import 'player.dart';

enum GameStatus { lobby, roundStarting, inProgress, impostorGuessing, finished }

class Room extends Equatable {
  final String id; // Room Code (e.g., "ABCD")
  final List<Player> players;
  final GameStatus status;
  final String? currentCategory;
  final String? currentWord;
  final int currentRound;
  final String? winner; // "Impostor" or "Crew"
  final Map<String, String> votes; // VoterID -> VotedID
  final String? startingPlayerId;

  const Room({
    required this.id,
    required this.players,
    this.status = GameStatus.lobby,
    this.currentCategory,
    this.currentWord,
    this.currentRound = 0,
    this.winner,
    this.votes = const {},
    this.startingPlayerId,
  });

  @override
  List<Object?> get props => [
    id,
    players,
    status,
    currentCategory,
    currentWord,
    currentRound,
    winner,
    votes,
    startingPlayerId,
  ];

  Room copyWith({
    String? id,
    List<Player>? players,
    GameStatus? status,
    String? currentCategory,
    String? currentWord,
    int? currentRound,
    String? winner,
    Map<String, String>? votes,
    String? startingPlayerId,
  }) {
    return Room(
      id: id ?? this.id,
      players: players ?? this.players,
      status: status ?? this.status,
      currentCategory: currentCategory ?? this.currentCategory,
      currentWord: currentWord ?? this.currentWord,
      currentRound: currentRound ?? this.currentRound,
      winner: winner ?? this.winner,
      votes: votes ?? this.votes,
      startingPlayerId: startingPlayerId ?? this.startingPlayerId,
    );
  }
}
