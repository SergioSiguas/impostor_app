// ignore_for_file: constant_identifier_names

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/player.dart';
import '../../domain/entities/room.dart';
import '../../domain/repositories/room_repository.dart';
import 'dart:math';

class RoomRepositoryImpl implements RoomRepository {
  final FirebaseFirestore firestore;
  static const String COLLECTION_ROOMS = 'rooms';

  RoomRepositoryImpl({required this.firestore});

  String _generateRoomCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    Random rnd = Random();
    return String.fromCharCodes(
      Iterable.generate(4, (_) => chars.codeUnitAt(rnd.nextInt(chars.length))),
    );
  }

  @override
  Future<String> createRoom(Player host) async {
    final roomId = _generateRoomCode();
    final roomRef = firestore.collection(COLLECTION_ROOMS).doc(roomId);

    final roomData = {
      'id': roomId,
      'status': 'lobby',
      'createdAt': FieldValue.serverTimestamp(),
      'players': [host.toMap()],
      'currentRound': 0,
      'votes': {},
    };

    await roomRef.set(roomData);
    return roomId;
  }

  @override
  Future<void> joinRoom(String roomId, Player player) async {
    final roomRef = firestore.collection(COLLECTION_ROOMS).doc(roomId);

    await firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(roomRef);
      if (!snapshot.exists) {
        throw Exception("Room not found");
      }

      final data = snapshot.data() as Map<String, dynamic>;
      if (data['status'] != 'lobby') {
        throw Exception("Game already in progress");
      }

      List<dynamic> playersData = data['players'] ?? [];

      // Check if player already exists
      int existingIndex = -1;
      for (int i = 0; i < playersData.length; i++) {
        if (playersData[i]['id'] == player.id) {
          existingIndex = i;
          break;
        }
      }

      if (existingIndex != -1) {
        // Update existing player (e.g., name change, or just re-confirming presence)
        // Ensure we keep existing role/status if rejoining?
        // For lobby, we can just update the name/info.
        // If game is in progress, we might need to be careful not to reset game state properties.
        // But joinRoom checks for 'lobby' status above, so we are safe to just update the entry.
        playersData[existingIndex] = player.toMap();
      } else {
        // Add new player
        playersData.add(player.toMap());
      }

      transaction.update(roomRef, {'players': playersData});
    });
  }

  @override
  Stream<Room> streamRoom(String roomId) {
    return firestore.collection(COLLECTION_ROOMS).doc(roomId).snapshots().map((
      snapshot,
    ) {
      if (!snapshot.exists) {
        throw Exception("Room deleted or not found");
      }
      final data = snapshot.data() as Map<String, dynamic>;
      return _mapFirestoreToRoom(data);
    });
  }

  @override
  Future<void> startGame(
    String roomId,
    String category,
    String word,
    String impostorId,
    String startingPlayerId,
  ) async {
    final roomRef = firestore.collection(COLLECTION_ROOMS).doc(roomId);

    await firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(roomRef);
      final data = snapshot.data() as Map<String, dynamic>;
      List<dynamic> playersData = data['players'];

      List<Map<String, dynamic>> updatedPlayers = [];
      for (var p in playersData) {
        final pMap = p as Map<String, dynamic>;
        final pid = pMap['id'];
        if (pid == impostorId) {
          pMap['isImpostor'] = true;
        } else {
          pMap['isImpostor'] = false;
        }
        updatedPlayers.add(pMap);
      }

      transaction.update(roomRef, {
        'players': updatedPlayers,
        'status': 'roundStarting',
        'currentCategory': category,
        'currentWord': word,
        'currentRound': 1,
        'startingPlayerId': startingPlayerId,
        'votes': {},
      });
    });
  }

  @override
  Future<void> updateRoom(Room room) async {
    String statusStr = room.status.toString().split('.').last;

    List<Map<String, dynamic>> playersMaps = room.players
        .map((p) => p.toMap())
        .toList();

    await firestore.collection(COLLECTION_ROOMS).doc(room.id).update({
      'status': statusStr,
      'players': playersMaps,
      'currentRound': room.currentRound,
      'winner': room.winner,
      'votes': room.votes,
      'startingPlayerId': room.startingPlayerId,
    });
  }

  @override
  Future<void> votePlayer(String roomId, String voterId, String votedId) async {
    await firestore.collection(COLLECTION_ROOMS).doc(roomId).update({
      'votes.$voterId': votedId,
    });
  }

  Room _mapFirestoreToRoom(Map<String, dynamic> data) {
    GameStatus status = GameStatus.values.firstWhere(
      (e) => e.toString().split('.').last == data['status'],
      orElse: () => GameStatus.lobby,
    );

    Map<String, String> votes = {};
    if (data['votes'] != null) {
      final vMap = data['votes'] as Map<String, dynamic>;
      vMap.forEach((k, v) => votes[k] = v.toString());
    }

    return Room(
      id: data['id'],
      players: (data['players'] as List<dynamic>)
          .map((e) => Player.fromMap(e as Map<String, dynamic>))
          .toList(),
      status: status,
      currentCategory: data['currentCategory'],
      currentWord: data['currentWord'],
      currentRound: data['currentRound'] ?? 0,
      winner: data['winner'],
      votes: votes,
      startingPlayerId: data['startingPlayerId'],
    );
  }

  @override
  Future<void> removePlayer(String roomId, String playerId) async {
    final roomRef = firestore.collection(COLLECTION_ROOMS).doc(roomId);

    await firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(roomRef);
      if (!snapshot.exists) return;

      final data = snapshot.data() as Map<String, dynamic>;
      List<dynamic> playersData = data['players'] ?? [];

      bool wasHost = false;
      // Check if player exists and is host
      for (var p in playersData) {
        if (p['id'] == playerId) {
          if (p['isHost'] == true) {
            wasHost = true;
          }
          break;
        }
      }

      final updatedPlayers = playersData.where((p) {
        final pMap = p as Map<String, dynamic>;
        return pMap['id'] != playerId;
      }).toList();

      if (updatedPlayers.isNotEmpty && wasHost) {
        // Reassign host to a random player
        final random = Random();
        int randomIndex = random.nextInt(updatedPlayers.length);

        // We need to modify the map. Ensure it is mutable.
        Map<String, dynamic> newHostPlayer = Map<String, dynamic>.from(
          updatedPlayers[randomIndex] as Map,
        );
        newHostPlayer['isHost'] = true;
        updatedPlayers[randomIndex] = newHostPlayer;
      }

      transaction.update(roomRef, {'players': updatedPlayers});
    });
  }

  // Heartbeat System
  Future<void> sendHeartbeat(String roomId, String playerId) async {
    try {
      await firestore
          .collection(COLLECTION_ROOMS)
          .doc(roomId)
          .collection('active')
          .doc(playerId)
          .set({'lastSeen': FieldValue.serverTimestamp()});
    } catch (e) {
      // Ignore heartbeat errors to not disrupt game flow
    }
  }

  Future<void> cleanupInactivePlayers(String roomId) async {
    try {
      final activeRef = firestore
          .collection(COLLECTION_ROOMS)
          .doc(roomId)
          .collection('active');

      final now = DateTime.now();
      // 15 seconds timeout
      final cutoff = now.subtract(const Duration(seconds: 15));

      final snapshot = await activeRef
          .get(); // Get all heartbeats (usually small number)

      for (var doc in snapshot.docs) {
        final data = doc.data();
        if (data['lastSeen'] != null) {
          final lastSeen = (data['lastSeen'] as Timestamp).toDate();
          if (lastSeen.isBefore(cutoff)) {
            // Player is inactive, remove them from room and active list
            await removePlayer(roomId, doc.id);
            await activeRef.doc(doc.id).delete();
          }
        }
      }
    } catch (e) {
      // Ignore cleanup errors
      print("Error cleaning up: $e");
    }
  }
}
