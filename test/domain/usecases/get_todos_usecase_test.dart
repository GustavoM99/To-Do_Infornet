import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:to_do_infornet/domain/entities/todo_entity.dart';
import 'package:to_do_infornet/domain/repositories/todo_repository.dart';
import 'package:to_do_infornet/domain/usecases/get_todos_usecase.dart';

import 'get_todos_usecase_test.mocks.dart';

@GenerateMocks([TodoRepository])
void main() {
  late GetTodosUseCase useCase;
  late MockTodoRepository mockTodoRepository;

  setUp(() {
    mockTodoRepository = MockTodoRepository();
    useCase = GetTodosUseCase(mockTodoRepository);
  });

  const testTodos = [
    TodoEntity(id: 1, title: 'Test Todo 1', completed: false),
    TodoEntity(id: 2, title: 'Test Todo 2', completed: true),
  ];

  test('should get todos from the repository', () async {
    when(mockTodoRepository.getTodos())
        .thenAnswer((_) async => const Right(testTodos));

    final result = await useCase();

    expect(result, const Right(testTodos));
    verify(mockTodoRepository.getTodos());
    verifyNoMoreInteractions(mockTodoRepository);
  });
}

