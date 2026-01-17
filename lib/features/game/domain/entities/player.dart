import 'package:equatable/equatable.dart';

class Player extends Equatable {
  final String id;
  final String name;
  final bool isHost;
  final bool isImpostor; // Determined when game starts
  final bool isEliminated;

  const Player({
    required this.id,
    required this.name,
    this.isHost = false,
    this.isImpostor = false,
    this.isEliminated = false,
  });

  Player copyWith({
    String? id,
    String? name,
    bool? isHost,
    bool? isImpostor,
    bool? isEliminated,
  }) {
    return Player(
      id: id ?? this.id,
      name: name ?? this.name,
      isHost: isHost ?? this.isHost,
      isImpostor: isImpostor ?? this.isImpostor,
      isEliminated: isEliminated ?? this.isEliminated,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'isHost': isHost,
      'isImpostor': isImpostor,
      'isEliminated': isEliminated,
    };
  }

  factory Player.fromMap(Map<String, dynamic> map) {
    return Player(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      isHost: map['isHost'] ?? false,
      isImpostor: map['isImpostor'] ?? false,
      isEliminated: map['isEliminated'] ?? false,
    );
  }

  @override
  List<Object?> get props => [id, name, isHost, isImpostor, isEliminated];
}
