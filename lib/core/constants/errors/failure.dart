abstract class Failure {
  final String errorMessage;
  final bool expiredSession;
  const Failure({required this.errorMessage, this.expiredSession = false});
}

class ServerFailure extends Failure {
  ServerFailure({required super.errorMessage, super.expiredSession});
}

class CacheFailure extends Failure {
  CacheFailure({required super.errorMessage});
}
