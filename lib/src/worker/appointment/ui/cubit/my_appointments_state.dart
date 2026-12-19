import 'package:equatable/equatable.dart';
import 'package:ponte_glam/src/worker/appointment/data/model/my_appointment_model.dart';

enum MyAppointmentsStatus { initial, loading, success, failure }

enum MyAppointmentsActionStatus { idle, loading, success, failure }

enum MyAppointmentsAction { none, cancelled, cashConfirmed }

class MyAppointmentsState extends Equatable {
  const MyAppointmentsState({
    this.status = MyAppointmentsStatus.initial,
    this.upcoming = const [],
    this.past = const [],
    this.errorMessage,
    this.actionStatus = MyAppointmentsActionStatus.idle,
    this.lastAction = MyAppointmentsAction.none,
    this.actionErrorMessage,
  });

  final MyAppointmentsStatus status;
  final List<MyAppointmentModel> upcoming;
  final List<MyAppointmentModel> past;
  final String? errorMessage;
  final MyAppointmentsActionStatus actionStatus;
  final MyAppointmentsAction lastAction;
  final String? actionErrorMessage;

  MyAppointmentsState copyWith({
    MyAppointmentsStatus? status,
    List<MyAppointmentModel>? upcoming,
    List<MyAppointmentModel>? past,
    String? errorMessage,
    MyAppointmentsActionStatus? actionStatus,
    MyAppointmentsAction? lastAction,
    String? actionErrorMessage,
  }) =>
      MyAppointmentsState(
        status: status ?? this.status,
        upcoming: upcoming ?? this.upcoming,
        past: past ?? this.past,
        errorMessage: errorMessage,
        actionStatus: actionStatus ?? this.actionStatus,
        lastAction: lastAction ?? this.lastAction,
        actionErrorMessage: actionErrorMessage,
      );

  @override
  List<Object?> get props => [
        status,
        upcoming,
        past,
        errorMessage,
        actionStatus,
        lastAction,
        actionErrorMessage,
      ];
}
