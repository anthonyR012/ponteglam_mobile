import 'package:ponte_glam/src/worker/appointment/data/model/my_appointment_model.dart';

abstract class MyAppointmentsDatasource {
  Future<List<MyAppointmentModel>> listMyAppointments({
    required String authToken,
    required String status,
    int? headquarterId,
  });
}
