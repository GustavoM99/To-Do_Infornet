import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

class CacheFailure extends Failure {
  const CacheFailure(super.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

const String noInternetConnectionMessage = 'Sem conexão com a internet';
const String noCachedDataAvailableMessage = 'Nenhum dado em cache disponível';

class AuthenticationFailure extends Failure {
  const AuthenticationFailure(super.message);
}

