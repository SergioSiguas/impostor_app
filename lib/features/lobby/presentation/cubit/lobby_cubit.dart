import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:impostor_app/features/game/domain/repositories/room_repository.dart';
import 'package:impostor_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:impostor_app/features/game/domain/entities/player.dart';

// States
abstract class LobbyState extends Equatable {
  @override
  List<Object?> get props => [];
}

class LobbyInitial extends LobbyState {}

class LobbyLoading extends LobbyState {}

class LobbyJoined extends LobbyState {
  final String roomId;
  final String playerId;
  // We can pass the stream or just the ID to let the next page listen
  LobbyJoined({required this.roomId, required this.playerId});
}

class LobbyError extends LobbyState {
  final String message;
  LobbyError(this.message);
}

// Cubit
class LobbyCubit extends Cubit<LobbyState> {
  final RoomRepository roomRepository;
  final AuthRepository authRepository;

  LobbyCubit({required this.roomRepository, required this.authRepository})
    : super(LobbyInitial());

  Future<void> createRoom() async {
    try {
      emit(LobbyLoading());
      final name = await authRepository.getUserName() ?? "Unknown";
      final userId = await authRepository.getUserId();
      final player = Player(id: userId, name: name, isHost: true);

      final roomId = await roomRepository.createRoom(player);
      emit(LobbyJoined(roomId: roomId, playerId: userId));
    } catch (e) {
      emit(LobbyError(e.toString()));
    }
  }

  Future<void> joinRoom(String roomId) async {
    try {
      emit(LobbyLoading());
      final name = await authRepository.getUserName() ?? "Unknown";
      final userId = await authRepository.getUserId();
      final player = Player(id: userId, name: name, isHost: false);

      await roomRepository.joinRoom(roomId.toUpperCase(), player);
      emit(LobbyJoined(roomId: roomId.toUpperCase(), playerId: userId));
    } catch (e) {
      emit(LobbyError("Error joining room: ${e.toString()}"));
    }
  }
}
