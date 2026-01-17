import '../entities/room.dart';
import '../entities/player.dart';

abstract class RoomRepository {
  /// Creates a new room and returns the Room ID (code).
  Future<String> createRoom(Player host);

  /// Joins an existing room.
  Future<void> joinRoom(String roomId, Player player);

  /// Streams the current state of the room.
  Stream<Room> streamRoom(String roomId);

  /// Starts the game (Host only).
  Future<void> startGame(
    String roomId,
    String category,
    String word,
    String impostorId,
    String startingPlayerId,
  );

  /// Updates the room state (e.g. rounds, voting).
  Future<void> updateRoom(Room room);

  /// Submits a vote.
  Future<void> votePlayer(String roomId, String voterId, String votedId);

  /// Removes a player from the room.
  Future<void> removePlayer(String roomId, String playerId);

  Future<void> sendHeartbeat(String roomId, String playerId);

  Future<void> cleanupInactivePlayers(String roomId);
}
