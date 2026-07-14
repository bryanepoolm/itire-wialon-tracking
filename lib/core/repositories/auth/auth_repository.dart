import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:tracking_app_itire/core/constants/enviroment.dart';
import 'package:tracking_app_itire/core/domain/models/auth_model.dart';
import 'package:tracking_app_itire/core/constants/errors/exceptions.dart';

abstract class AuthRepository {
  Future<AuthModel> auth();
  String? get sessionId;
}

class AuthRepositoryImpl implements AuthRepository {
  final dio = Dio();
  String? _sessionId;

  @override
  String? get sessionId => _sessionId;

  @override
  Future<AuthModel> auth() async {
    final response = await dio.post(
      Environment.baseUrl,
      data: {
        'svc': 'token/login',
        'params': jsonEncode({'token': Environment.apiKey}),
      },
      options: Options(contentType: Headers.formUrlEncodedContentType),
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

      final authModel = AuthModel.fromJson(data);
      _sessionId = authModel.eid;
      return authModel;
    } else {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
      );
    }
  }
}

