class WorkerAgendaModel {
  final List<WorkerAppointmentModel> inProgress;
  final List<WorkerAppointmentModel> upcoming;

  const WorkerAgendaModel({required this.inProgress, required this.upcoming});

  factory WorkerAgendaModel.fromJson(Map<String, dynamic> json) {
    List<WorkerAppointmentModel> parse(String key) =>
        (json[key] as List? ?? [])
            .map((e) => WorkerAppointmentModel.fromJson(e))
            .toList();

    return WorkerAgendaModel(
      inProgress: parse('in_progress'),
      upcoming: parse('upcoming'),
    );
  }

  bool get isEmpty => inProgress.isEmpty && upcoming.isEmpty;
}

class WorkerAppointmentModel {
  final int appointmentId;
  final String serviceName;
  final String clientName;
  final String status;
  final DateTime startTime;
  final DateTime endTime;

  const WorkerAppointmentModel({
    required this.appointmentId,
    required this.serviceName,
    required this.clientName,
    required this.status,
    required this.startTime,
    required this.endTime,
  });

  factory WorkerAppointmentModel.fromJson(Map<String, dynamic> json) {
    return WorkerAppointmentModel(
      appointmentId: json['appointment_id'],
      serviceName: json['service_name'] ?? '',
      clientName: json['client_name'] ?? '',
      status: json['status'] ?? '',
      startTime: DateTime.parse(json['start_time']),
      endTime: DateTime.parse(json['end_time']),
    );
  }

  bool get isPending => status == 'pending';
}
