import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:tracking_app_itire/core/constants/enviroment.dart';
import 'package:tracking_app_itire/core/constants/errors/exceptions.dart';
import 'package:tracking_app_itire/core/domain/models/vehicle_model.dart';
import 'package:tracking_app_itire/core/repositories/auth/auth_repository.dart';

abstract class VehicleRepository {
  Future<VehicleModel> getVehicleDetail(int vehicleId);
}

class VehicleRepositoryImpl implements VehicleRepository {
  final dio = Dio();
  final AuthRepository authRepository;

  VehicleRepositoryImpl({required this.authRepository});

  @override
  Future<VehicleModel> getVehicleDetail(int vehicleId) async {
    final sessionId = authRepository.sessionId;
    if (sessionId == null) {
      throw WialonException(
        errorCode: 1,
        message: 'No hay una sesión activa. Por favor inicie sesión.',
      );
    }

    final response = await dio.post(
      Environment.baseUrl,
      data: {
        'svc': 'core/search_item',
        'params': jsonEncode({'id': vehicleId, 'flags': 9219}),
      },
      options: Options(contentType: Headers.formUrlEncodedContentType),
      queryParameters: {'sid': sessionId},
    );

    if (response.statusCode == 200) {
      final data = response.data;

      if (data is Map<String, dynamic> && data.containsKey('error')) {
        final errorCode = data['error'] as int;
        throw WialonException(
          errorCode: errorCode,
          message: getWialonErrorMessage(errorCode),
        );
      }

      if (data is Map<String, dynamic> && data.containsKey('item')) {
        return VehicleModel.fromJson(data['item'] as Map<String, dynamic>);
      } else {
        throw WialonException(
          errorCode: 4,
          message: 'Estructura de respuesta inválida.',
        );
      }
    } else {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
      );
    }
  }
}
