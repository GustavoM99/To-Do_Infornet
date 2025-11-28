import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../../core/network/network_info.dart';
import '../../domain/entities/todo_entity.dart';
import '../../domain/repositories/todo_repository.dart';
import '../datasources/todo_local_datasource.dart';
import '../datasources/todo_remote_datasource.dart';

class TodoRepositoryImpl implements TodoRepository {
  final TodoRemoteDataSource remoteDataSource;
  final TodoLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  TodoRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, String>> authenticate() async {
    if (await networkInfo.isConnected) {
      try {
        final token = await remoteDataSource.authenticate();
        await localDataSource.cacheToken(token);
        return Right(token);
      } catch (e) {
        return Left(AuthenticationFailure(e.toString()));
      }
    } else {
      final cachedToken = await localDataSource.getCachedToken();
      if (cachedToken != null) {
        return Right(cachedToken);
      } else {
        return const Left(NetworkFailure(noInternetConnectionMessage));
      }
    }
  }

  @override
  Future<Either<Failure, List<TodoEntity>>> getTodos() async {
    if (await networkInfo.isConnected) {
      try {
        final tokenResult = await authenticate();
        return tokenResult.fold(
          (failure) async {
            try {
              final localTodos = await localDataSource.getCachedTodos();
              return Right(localTodos);
            } catch (e) {
              return Left(failure);
            }
          },
          (token) async {
            try {
              final remoteTodos = await remoteDataSource.getTodos(token);
              await localDataSource.cacheTodos(remoteTodos);
              return Right(remoteTodos);
            } catch (e) {
              try {
                final localTodos = await localDataSource.getCachedTodos();
                return Right(localTodos);
              } catch (cacheError) {
                return Left(ServerFailure(e.toString()));
              }
            }
          },
        );
      } catch (e) {
        try {
          final localTodos = await localDataSource.getCachedTodos();
          return Right(localTodos);
        } catch (cacheError) {
          return Left(ServerFailure(e.toString()));
        }
      }
    } else {
      try {
        final localTodos = await localDataSource.getCachedTodos();
        return Right(localTodos);
      } catch (e) {
        return const Left(CacheFailure(noCachedDataAvailableMessage));
      }
    }
  }
}

