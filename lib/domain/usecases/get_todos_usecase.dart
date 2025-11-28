import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/todo_entity.dart';
import '../repositories/todo_repository.dart';

class GetTodosUseCase {
  final TodoRepository repository;

  GetTodosUseCase(this.repository);

  Future<Either<Failure, List<TodoEntity>>> call() async {
    return await repository.getTodos();
  }
}

