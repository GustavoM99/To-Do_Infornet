import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../repositories/todo_repository.dart';

class AuthenticateUseCase {
  final TodoRepository repository;

  AuthenticateUseCase(this.repository);

  Future<Either<Failure, String>> call() async {
    return await repository.authenticate();
  }
}

