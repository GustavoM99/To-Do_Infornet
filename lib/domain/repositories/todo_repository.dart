import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/todo_entity.dart';

abstract class TodoRepository {
  Future<Either<Failure, String>> authenticate();
  Future<Either<Failure, List<TodoEntity>>> getTodos();
}

