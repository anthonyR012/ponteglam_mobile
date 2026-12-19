import 'package:dartz/dartz.dart';
import 'package:ponte_glam/config/constant/keys_constant.dart';
import 'package:ponte_glam/core/errors/failure.dart';
import 'package:ponte_glam/device/storage/istorage.dart';
import 'package:ponte_glam/di/get_it_instance.dart';
import 'package:ponte_glam/src/worker/appointment/data/model/my_appointment_model.dart';
import 'package:ponte_glam/src/worker/appointment/domain/repository/my_appointments_repository.dart';

class DoListMyAppointments {
  DoListMyAppointments({required this.repository});
  final MyAppointmentsRepository repository;

  Future<Either<Failure, List<MyAppointmentModel>>> call({
    required String status,
    int? headquarterId,
  }) async {
    final String authToken =
        await getIt<IStorage>().read(key: keyAuthToken) ?? '';
    return repository.listMyAppointments(
      authToken: authToken,
      status: status,
      headquarterId: headquarterId,
    );
  }
}
