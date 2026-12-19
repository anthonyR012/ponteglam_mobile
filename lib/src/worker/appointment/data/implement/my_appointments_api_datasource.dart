import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:ponte_glam/config/constant/end_point_constant.dart';
import 'package:ponte_glam/config/constant/http_response_constant.dart';
import 'package:ponte_glam/config/constant/keys_constant.dart';
import 'package:ponte_glam/config/constant/values_constant.dart';
import 'package:ponte_glam/core/errors/failure.dart';
import 'package:ponte_glam/core/errors/throw_response_client.dart';
import 'package:ponte_glam/core/errors/throw_response_server.dart';
import 'package:ponte_glam/device/connectivity/network_state.dart';
import 'package:ponte_glam/src/worker/appointment/data/datasource/my_appointments_datasource.dart';
import 'package:ponte_glam/src/worker/appointment/data/model/my_appointment_model.dart';

class MyAppointmentsApiDatasourceImplement extends MyAppointmentsDatasource {
  MyAppointmentsApiDatasourceImplement(
      this._dio, this._network, this._endPoints, this._failureManage);
  final Dio _dio;
  final NetworkState _network;
  final EndPoints _endPoints;
  final FailureManage _failureManage;

  @override
  Future<List<MyAppointmentModel>> listMyAppointments({
    required String authToken,
    required String status,
    int? headquarterId,
  }) async {
    throwIfError(
        _network.status == ConnectivityResult.none, _failureManage.connectivity);

    final Response response = await _dio
        .get(
          _endPoints.myAppointmentsUrl,
          options: Options(
              headers: {HttpHeaders.authorizationHeader: 'Token $authToken'}),
          queryParameters: {
            'status': status,
            if (headquarterId != null) 'headquarter_id': headquarterId,
          },
        )
        .timeout(const Duration(seconds: timeOutApi));

    if (response.data is Map<String, dynamic>) {
      if (response.data.containsKey(keyErr)) {
        throwClientResponse(response.statusCode, response.data[keyErr]);
      } else if (response.data.containsKey(keyDetail) &&
          response.statusCode != HTTP_200_OK) {
        throwServerResponse(response.statusCode, response.data[keyDetail]);
      }
    }
    throwIfError(response.statusCode != HTTP_200_OK,
        _failureManage.server('Error fetching worker appointments'));

    return myAppointmentsFromJson(jsonEncode(response.data[keySuccess]));
  }
}
