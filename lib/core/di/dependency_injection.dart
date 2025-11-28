import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/datasources/todo_local_datasource.dart';
import '../../data/datasources/todo_remote_datasource.dart';
import '../../data/repositories/todo_repository_impl.dart';
import '../../domain/repositories/todo_repository.dart';
import '../../domain/usecases/get_todos_usecase.dart';
import '../../presentation/controllers/todo_controller.dart';
import '../network/network_info.dart';

class DependencyInjection {
  static Future<void> init() async {
    final sharedPreferences = await SharedPreferences.getInstance();
    Get.lazyPut(() => sharedPreferences);

    Get.lazyPut(() => http.Client());

    Get.lazyPut(() => Connectivity());

    Get.lazyPut<NetworkInfo>(
      () => NetworkInfoImpl(Get.find<Connectivity>()),
    );

    Get.lazyPut<TodoLocalDataSource>(
      () => TodoLocalDataSourceImpl(
        sharedPreferences: Get.find<SharedPreferences>(),
      ),
    );

    Get.lazyPut<TodoRemoteDataSource>(
      () => TodoRemoteDataSourceImpl(
        client: Get.find<http.Client>(),
      ),
    );

    Get.lazyPut<TodoRepository>(
      () => TodoRepositoryImpl(
        remoteDataSource: Get.find<TodoRemoteDataSource>(),
        localDataSource: Get.find<TodoLocalDataSource>(),
        networkInfo: Get.find<NetworkInfo>(),
      ),
    );

    Get.lazyPut(
      () => GetTodosUseCase(Get.find<TodoRepository>()),
    );

    Get.lazyPut(
      () => TodoController(
        getTodosUseCase: Get.find<GetTodosUseCase>(),
      ),
    );
  }
}

