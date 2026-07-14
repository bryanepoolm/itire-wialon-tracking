import 'package:dio/dio.dart';
import 'package:either_dart/either.dart';
import 'package:tracking_app_itire/core/constants/errors/exceptions.dart';
import 'package:tracking_app_itire/core/constants/errors/failure.dart';
import 'package:tracking_app_itire/core/domain/models/auth_model.dart';
import 'package:tracking_app_itire/core/repositories/auth/auth_repository.dart';

class AuthUsecase {
  final AuthRepository authRepository;

  AuthUsecase({required this.authRepository});

  Future<Either<ServerFailure, AuthModel>> doAuth() async {
    try {
      var response = await authRepository.auth();
      return Right(response);
    } on WialonException catch (e) {
      final isSessionExpired = e.errorCode == 1 || e.errorCode == 1011;
      return Left(
        ServerFailure(
          errorMessage: e.message,
          expiredSession: isSessionExpired,
        ),
      );
    } on DioException catch (e) {
      return Left(
        ServerFailure(
          errorMessage: 'Error de conexión: ${e.message ?? "Error de red"}',
        ),
      );
    } catch (e) {
      return Left(
        ServerFailure(errorMessage: 'Ocurrió un error inesperado: $e'),
      );
    }
  }
}
