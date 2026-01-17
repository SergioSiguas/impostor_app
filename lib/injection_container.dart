import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/auth/data/repositories/auth_repository_impl.dart';
import '../features/auth/domain/repositories/auth_repository.dart';
import '../features/game/data/datasources/words_local_datasource.dart';
import '../features/game/data/repositories/room_repository_impl.dart';
import '../features/game/domain/repositories/room_repository.dart';

// Final DI setup

final sl = GetIt.instance;

Future<void> init() async {
  // ! Information:
  // User needs to setup firebase_options.dart for full platform support.
  // Currently configured for Android via google-services.json

  // External
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
  sl.registerLazySingleton(() => FirebaseFirestore.instance);

  // Data Sources
  sl.registerLazySingleton<WordsLocalDataSource>(
    () => WordsLocalDataSourceImpl(),
  );

  // Repositories
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sharedPreferences: sl()),
  );

  sl.registerLazySingleton<RoomRepository>(
    () => RoomRepositoryImpl(firestore: sl()),
  );

  // For now, Mock RoomRepository commented out
  // sl.registerLazySingleton<RoomRepository>(() => MockRoomRepository());
}
