import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ponte_glam/src/client/appointment/domain/use_case/do_cancel_appointment.dart';
import 'package:ponte_glam/src/client/appointment/domain/use_case/do_confirm_cash_appointment.dart';
import 'package:ponte_glam/src/worker/appointment/domain/use_case/do_list_my_appointments.dart';
import 'package:ponte_glam/src/worker/appointment/ui/cubit/my_appointments_state.dart';

class MyAppointmentsCubit extends Cubit<MyAppointmentsState> {
  MyAppointmentsCubit({
    required this.doListMyAppointments,
    required this.doCancelAppointment,
    required this.doConfirmCashAppointment,
  }) : super(const MyAppointmentsState());

  final DoListMyAppointments doListMyAppointments;
  final DoCancelAppointment doCancelAppointment;
  final DoConfirmCashAppointment doConfirmCashAppointment;

  int? _headquarterId;

  Future<void> load({int? headquarterId, bool silent = false}) async {
    _headquarterId = headquarterId ?? _headquarterId;
    if (!silent || state.status != MyAppointmentsStatus.success) {
      emit(state.copyWith(status: MyAppointmentsStatus.loading));
    }

    final results = await Future.wait([
      doListMyAppointments(status: 'upcoming', headquarterId: _headquarterId),
      doListMyAppointments(status: 'past', headquarterId: _headquarterId),
    ]);
    if (isClosed) return;

    final upcoming = results[0];
    final past = results[1];
    final failure = upcoming.fold((f) => f, (_) => null) ??
        past.fold((f) => f, (_) => null);
    if (failure != null) {
      emit(state.copyWith(
        status: MyAppointmentsStatus.failure,
        errorMessage: failure.message,
      ));
      return;
    }

    emit(state.copyWith(
      status: MyAppointmentsStatus.success,
      upcoming: upcoming.getOrElse(() => const []),
      past: past.getOrElse(() => const []),
    ));
  }

  Future<void> cancel(int appointmentId, String reason) async {
    emit(state.copyWith(actionStatus: MyAppointmentsActionStatus.loading));
    final result = await doCancelAppointment(
      appointmentId: appointmentId,
      reason: reason,
      asSupplier: true,
    );
    if (isClosed) return;
    await result.fold(
      (failure) async => emit(state.copyWith(
        actionStatus: MyAppointmentsActionStatus.failure,
        actionErrorMessage: failure.message,
      )),
      (_) async {
        emit(state.copyWith(
          actionStatus: MyAppointmentsActionStatus.success,
          lastAction: MyAppointmentsAction.cancelled,
        ));
        await load(silent: true);
      },
    );
  }

  Future<void> confirmCash(int appointmentId) async {
    emit(state.copyWith(actionStatus: MyAppointmentsActionStatus.loading));
    final result =
        await doConfirmCashAppointment(appointmentId: appointmentId);
    if (isClosed) return;
    await result.fold(
      (failure) async => emit(state.copyWith(
        actionStatus: MyAppointmentsActionStatus.failure,
        actionErrorMessage: failure.message,
      )),
      (_) async {
        emit(state.copyWith(
          actionStatus: MyAppointmentsActionStatus.success,
          lastAction: MyAppointmentsAction.cashConfirmed,
        ));
        await load(silent: true);
      },
    );
  }

  void resetAction() => emit(state.copyWith(
        actionStatus: MyAppointmentsActionStatus.idle,
        lastAction: MyAppointmentsAction.none,
      ));
}
