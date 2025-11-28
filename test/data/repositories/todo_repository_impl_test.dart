import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:to_do_infornet/core/error/failures.dart';
import 'package:to_do_infornet/core/network/network_info.dart';
import 'package:to_do_infornet/data/datasources/todo_local_datasource.dart';
import 'package:to_do_infornet/data/datasources/todo_remote_datasource.dart';
import 'package:to_do_infornet/data/models/todo_model.dart';
import 'package:to_do_infornet/data/repositories/todo_repository_impl.dart';

import 'todo_repository_impl_test.mocks.dart';

@GenerateMocks([
  TodoRemoteDataSource,
  TodoLocalDataSource,
  NetworkInfo,
])
void main() {
  late TodoRepositoryImpl repository;
  late MockTodoRemoteDataSource mockRemoteDataSource;
  late MockTodoLocalDataSource mockLocalDataSource;
  late MockNetworkInfo mockNetworkInfo;

  setUp(() {
    mockRemoteDataSource = MockTodoRemoteDataSource();
    mockLocalDataSource = MockTodoLocalDataSource();
    mockNetworkInfo = MockNetworkInfo();
    repository = TodoRepositoryImpl(
      remoteDataSource: mockRemoteDataSource,
      localDataSource: mockLocalDataSource,
      networkInfo: mockNetworkInfo,
    );
  });

  const testToken = 'test_token_123';
  const testTodos = [
    TodoModel(id: 1, title: 'Tarefa 1', completed: false),
    TodoModel(id: 2, title: 'Tarefa 2', completed: true),
  ];

  group('getTodos', () {
    test('deve retornar dados do cache quando não há conexão', () async {
      when(mockNetworkInfo.isConnected).thenAnswer((_) async => false);
      when(mockLocalDataSource.getCachedTodos())
          .thenAnswer((_) async => testTodos);

      final result = await repository.getTodos();

      expect(result, const Right(testTodos));
      verify(mockNetworkInfo.isConnected);
      verify(mockLocalDataSource.getCachedTodos());
      verifyNever(mockRemoteDataSource.getTodos(any));
    });

    test('deve retornar CacheFailure quando não há conexão e não há cache',
        () async {
      when(mockNetworkInfo.isConnected).thenAnswer((_) async => false);
      when(mockLocalDataSource.getCachedTodos())
          .thenThrow(Exception('Nenhum dado em cache'));

      final result = await repository.getTodos();

      expect(result, isA<Left<Failure, List<dynamic>>>());
      result.fold(
        (failure) {
          expect(failure, isA<CacheFailure>());
          expect(failure.message, 'Nenhum dado em cache disponível');
        },
        (_) => fail('Deveria retornar erro'),
      );
      verify(mockNetworkInfo.isConnected);
      verify(mockLocalDataSource.getCachedTodos());
      verifyNever(mockRemoteDataSource.getTodos(any));
    });

    test('deve buscar da API e atualizar cache quando há conexão', () async {
      when(mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      when(mockRemoteDataSource.authenticate())
          .thenAnswer((_) async => testToken);
      when(mockLocalDataSource.getCachedToken())
          .thenAnswer((_) async => null);
      when(mockRemoteDataSource.getTodos(testToken))
          .thenAnswer((_) async => testTodos);
      when(mockLocalDataSource.cacheToken(testToken))
          .thenAnswer((_) async => Future.value());
      when(mockLocalDataSource.cacheTodos(testTodos))
          .thenAnswer((_) async => Future.value());

      final result = await repository.getTodos();

      expect(result, const Right(testTodos));
      verify(mockNetworkInfo.isConnected);
      verify(mockRemoteDataSource.authenticate());
      verify(mockRemoteDataSource.getTodos(testToken));
      verify(mockLocalDataSource.cacheToken(testToken));
      verify(mockLocalDataSource.cacheTodos(testTodos));
    });

    test('deve usar cache quando API falha mas há conexão', () async {
      when(mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      when(mockRemoteDataSource.authenticate())
          .thenAnswer((_) async => testToken);
      when(mockRemoteDataSource.getTodos(testToken))
          .thenThrow(Exception('Erro na API'));
      when(mockLocalDataSource.getCachedTodos())
          .thenAnswer((_) async => testTodos);

      final result = await repository.getTodos();

      expect(result, const Right(testTodos));
      verify(mockNetworkInfo.isConnected);
      verify(mockRemoteDataSource.authenticate());
      verify(mockRemoteDataSource.getTodos(testToken));
      verify(mockLocalDataSource.getCachedTodos());
    });

    test('deve retornar ServerFailure quando API falha e não há cache',
        () async {
      when(mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      when(mockRemoteDataSource.authenticate())
          .thenAnswer((_) async => testToken);
      when(mockRemoteDataSource.getTodos(testToken))
          .thenThrow(Exception('Erro na API'));
      when(mockLocalDataSource.getCachedTodos())
          .thenThrow(Exception('Nenhum dado em cache'));

      final result = await repository.getTodos();

      expect(result, isA<Left<Failure, List<dynamic>>>());
      result.fold(
        (failure) {
          expect(failure, isA<ServerFailure>());
        },
        (_) => fail('Deveria retornar erro'),
      );
    });
  });

  group('authenticate', () {
    test('deve usar token do cache quando não há conexão', () async {
      when(mockNetworkInfo.isConnected).thenAnswer((_) async => false);
      when(mockLocalDataSource.getCachedToken())
          .thenAnswer((_) async => testToken);

      final result = await repository.authenticate();

      expect(result, const Right(testToken));
      verify(mockNetworkInfo.isConnected);
      verify(mockLocalDataSource.getCachedToken());
      verifyNever(mockRemoteDataSource.authenticate());
    });

    test('deve autenticar na API e salvar token quando há conexão', () async {
      when(mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      when(mockRemoteDataSource.authenticate())
          .thenAnswer((_) async => testToken);
      when(mockLocalDataSource.cacheToken(testToken))
          .thenAnswer((_) async => Future.value());

      final result = await repository.authenticate();

      expect(result, const Right(testToken));
      verify(mockNetworkInfo.isConnected);
      verify(mockRemoteDataSource.authenticate());
      verify(mockLocalDataSource.cacheToken(testToken));
    });

    test('deve retornar NetworkFailure quando não há conexão e não há token',
        () async {
      when(mockNetworkInfo.isConnected).thenAnswer((_) async => false);
      when(mockLocalDataSource.getCachedToken())
          .thenAnswer((_) async => null);

      final result = await repository.authenticate();

      expect(result, isA<Left<Failure, String>>());
      result.fold(
        (failure) {
          expect(failure, isA<NetworkFailure>());
          expect(failure.message, 'Sem conexão com a internet');
        },
        (_) => fail('Deveria retornar erro'),
      );
    });
  });
}

