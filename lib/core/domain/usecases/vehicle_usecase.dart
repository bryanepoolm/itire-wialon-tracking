import 'package:dio/dio.dart';
import 'package:either_dart/either.dart';
import 'package:tracking_app_itire/core/constants/errors/exceptions.dart';
import 'package:tracking_app_itire/core/constants/errors/failure.dart';
import 'package:tracking_app_itire/core/domain/models/vehicle_model.dart';
import 'package:tracking_app_itire/core/repositories/vehicle/vehicle_repository.dart';

class GetVehicleDetailUseCase {
  final VehicleRepository vehicleRepository;

  GetVehicleDetailUseCase({required this.vehicleRepository});

  Future<Either<Failure, VehicleModel>> call(int vehicleId) async {
    try {
      final response = await vehicleRepository.getVehicleDetail(vehicleId);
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
        ServerFailure(
          errorMessage:
              'Ocurrió un error inesperado al obtener el vehículo: $e',
        ),
      );
    }
  }
}
