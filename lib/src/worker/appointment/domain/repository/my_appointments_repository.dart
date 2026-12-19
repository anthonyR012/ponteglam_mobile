import 'package:dartz/dartz.dart';
import 'package:ponte_glam/core/errors/failure.dart';
import 'package:ponte_glam/src/worker/appointment/data/model/my_appointment_model.dart';

abstract class MyAppointmentsRepository {
  Future<Either<Failure, List<MyAppointmentModel>>> listMyAppointments({
    required String authToken,
    required String status,
    int? headquarterId,
  });
}
