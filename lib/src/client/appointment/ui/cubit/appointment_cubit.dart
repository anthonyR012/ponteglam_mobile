import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ponte_glam/src/client/appointment/domain/use_case/do_cancel_appointment.dart';
import 'package:ponte_glam/src/client/appointment/domain/use_case/do_get_appointment_detail.dart';
import 'package:ponte_glam/src/client/appointment/domain/use_case/do_list_appointments.dart';
import 'package:ponte_glam/src/client/appointment/domain/use_case/do_rate_service.dart';
import 'package:ponte_glam/src/client/appointment/ui/cubit/appointment_state.dart';

class AppointmentCubit extends Cubit<AppointmentState> {
  AppointmentCubit({
    required this.doListAppointments,
    required this.doGetAppointmentDetail,
    required this.doCancelAppointment,
    required this.doRateService,
  }) : super(const AppointmentState());

  final DoListAppointments doListAppointments;
  final DoGetAppointmentDetail doGetAppointmentDetail;
  final DoCancelAppointment doCancelAppointment;
  final DoRateService doRateService;

  Future<void> loadAppointments({String? filter, bool silent = false}) async {
    final showLoading =
        !silent || state.appointments.isEmpty || filter != state.activeFilter;
    if (showLoading) {
      emit(state.copyWith(
        status: AppointmentStatus.loading,
        activeFilter: filter,
        errorMessage: null,
      ));
    }
    final result = await doListAppointments(filter: filter);
    if (isClosed || (filter != null && filter != state.activeFilter)) return;
    result.fold(
      (failure) {
        if (showLoading) {
          emit(state.copyWith(
            status: AppointmentStatus.failure,
            errorMessage: failure.message,
          ));
        }
      },
      (appointments) => emit(state.copyWith(
        status: AppointmentStatus.success,
        appointments: appointments,
      )),
    );
  }

  Future<void> loadAppointmentDetail(int appointmentId) async {
    emit(state.copyWith(
      status: AppointmentStatus.loading,
      errorMessage: null,
    ));
    final result = await doGetAppointmentDetail(appointmentId);
    result.fold(
      (failure) => emit(state.copyWith(
        status: AppointmentStatus.failure,
        errorMessage: failure.message,
      )),
      (appointment) => emit(state.copyWith(
        status: AppointmentStatus.success,
        selectedAppointment: appointment,
      )),
    );
  }

  Future<void> cancelAppointment(int appointmentId,
      {String? reason, bool asSupplier = false}) async {
    emit(state.copyWith(
      actionStatus: AppointmentActionStatus.loading,
      actionErrorMessage: null,
      clearActionSuccessMessage: true,
    ));
    final result = await doCancelAppointment(
        appointmentId: appointmentId, reason: reason, asSupplier: asSupplier);
    result.fold(
      (failure) => emit(state.copyWith(
        actionStatus: AppointmentActionStatus.failure,
        actionErrorMessage: failure.message,
      )),
      (_) => emit(state.copyWith(
        actionStatus: AppointmentActionStatus.success,
        actionSuccessMessage: asSupplier
            ? 'Cita cancelada. Se avisó al cliente con el motivo.'
            : null,
      )),
    );
  }

  Future<void> rateAppointment(RateServiceParams params) async {
    emit(state.copyWith(
      actionStatus: AppointmentActionStatus.loading,
      actionErrorMessage: null,
    ));
    final result = await doRateService(params);
    result.fold(
      (failure) => emit(state.copyWith(
        actionStatus: AppointmentActionStatus.failure,
        actionErrorMessage: failure.message,
      )),
      (_) => emit(state.copyWith(
        actionStatus: AppointmentActionStatus.success,
      )),
    );
  }

  void resetActionStatus() {
    emit(state.copyWith(
      actionStatus: AppointmentActionStatus.idle,
      clearActionSuccessMessage: true,
    ));
  }
}
