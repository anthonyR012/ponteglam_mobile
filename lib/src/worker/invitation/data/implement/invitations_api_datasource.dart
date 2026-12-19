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
import 'package:ponte_glam/src/worker/invitation/data/datasource/invitations_datasource.dart';
import 'package:ponte_glam/src/worker/invitation/data/model/worker_invitation_model.dart';

class InvitationsApiDatasourceImplement extends InvitationsDatasource {
  InvitationsApiDatasourceImplement(
      this._dio, this._network, this._endPoints, this._failureManage);
  final Dio _dio;
  final NetworkState _network;
  final EndPoints _endPoints;
  final FailureManage _failureManage;

  Options _authOptions(String authToken) =>
      Options(headers: {HttpHeaders.authorizationHeader: 'Token $authToken'});

  void _checkEnvelope(Response response) {
    if (response.data is Map<String, dynamic>) {
      if (response.data.containsKey(keyErr)) {
        throwClientResponse(response.statusCode, response.data[keyErr]);
      } else if (response.data.containsKey(keyDetail) &&
          response.statusCode != HTTP_200_OK) {
        throwServerResponse(response.statusCode, response.data[keyDetail]);
      }
    }
  }

  @override
  Future<List<WorkerInvitationModel>> listInvitations(
      {required String authToken}) async {
    throwIfError(
        _network.status == ConnectivityResult.none, _failureManage.connectivity);

    final Response response = await _dio
        .get(_endPoints.myInvitationsUrl, options: _authOptions(authToken))
        .timeout(const Duration(seconds: timeOutApi));

    _checkEnvelope(response);
    throwIfError(response.statusCode != HTTP_200_OK,
        _failureManage.server('Error fetching invitations'));

    return workerInvitationsFromJson(jsonEncode(response.data[keySuccess]));
  }

  @override
  Future<void> respondInvitation({
    required String authToken,
    required int invitationId,
    required bool accept,
  }) async {
    throwIfError(
        _network.status == ConnectivityResult.none, _failureManage.connectivity);

    final Response response = await _dio
        .post(
          _endPoints.respondInvitationUrl(invitationId),
          options: _authOptions(authToken),
          data: {'response': accept ? 'accept' : 'reject'},
        )
        .timeout(const Duration(seconds: timeOutApi));

    _checkEnvelope(response);
    throwIfError(response.statusCode != HTTP_200_OK,
        _failureManage.server('Error responding invitation'));
  }
}
