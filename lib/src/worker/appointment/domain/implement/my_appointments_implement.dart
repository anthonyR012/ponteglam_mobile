import 'package:dartz/dartz.dart';
import 'package:ponte_glam/core/errors/failure.dart';
import 'package:ponte_glam/src/worker/appointment/data/datasource/my_appointments_datasource.dart';
import 'package:ponte_glam/src/worker/appointment/data/model/my_appointment_model.dart';
import 'package:ponte_glam/src/worker/appointment/domain/repository/my_appointments_repository.dart';

class MyAppointmentsImplement extends MyAppointmentsRepository {
  MyAppointmentsImplement(this._datasource);
  final MyAppointmentsDatasource _datasource;

  @override
  Future<Either<Failure, List<MyAppointmentModel>>> listMyAppointments({
    required String authToken,
    required String status,
    int? headquarterId,
  }) async {
    try {
      return Right(await _datasource.listMyAppointments(
        authToken: authToken,
        status: status,
        headquarterId: headquarterId,
      ));
    } catch (e, stackTrace) {
      if (e is! Failure) {
        catchError(e.toString(), stackTrace.toString());
      }
      return Left(e is Failure ? e : UnknownFailure(e.toString()));
    }
  }
}
