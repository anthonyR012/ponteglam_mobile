import 'package:flutter/material.dart';
import 'package:ponte_glam/config/theme/theme.dart';
import 'package:ponte_glam/di/get_it_instance.dart';
import 'package:ponte_glam/l10n/app_localizations.dart';
import 'package:ponte_glam/shared/widgets/unavailable_widget.dart';
import 'package:ponte_glam/src/worker/appointment/data/model/my_appointment_model.dart';
import 'package:ponte_glam/src/worker/appointment/ui/cubit/my_appointments_state.dart';
import 'package:ponte_glam/src/worker/appointment/ui/widgets/my_appointment_card.dart';

class MyAppointmentsList extends StatelessWidget {
  const MyAppointmentsList({
    super.key,
    required this.status,
    required this.appointments,
    required this.emptyText,
    required this.errorText,
    required this.onRefresh,
    required this.onTapAppointment,
  });

  final MyAppointmentsStatus status;
  final List<MyAppointmentModel> appointments;
  final String emptyText;
  final String? errorText;
  final Future<void> Function() onRefresh;
  final ValueChanged<MyAppointmentModel> onTapAppointment;

  @override
  Widget build(BuildContext context) {
    final bool isLoading = status == MyAppointmentsStatus.loading ||
        status == MyAppointmentsStatus.initial;
    final bool hasFailed =
        status == MyAppointmentsStatus.failure && appointments.isEmpty;

    if (isLoading && appointments.isEmpty) {
      return const Center(
          child: CircularProgressIndicator(color: primaryColorTheme));
    }

    return RefreshIndicator(
      color: primaryColorTheme,
      onRefresh: onRefresh,
      child: hasFailed || appointments.isEmpty
          ? _ScrollableMessage(
              child: hasFailed
                  ? _ErrorMessage(message: errorText, onRetry: onRefresh)
                  : UnavailableWidget(
                      context: context, textDescription: emptyText),
            )
          : ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: appointments.length,
              itemBuilder: (context, index) => MyAppointmentCard(
                appointment: appointments[index],
                onTap: () => onTapAppointment(appointments[index]),
              ),
            ),
    );
  }
}

class _ScrollableMessage extends StatelessWidget {
  const _ScrollableMessage({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _ErrorMessage extends StatelessWidget {
  const _ErrorMessage({required this.message, required this.onRetry});
  final String? message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = getIt<AppLocalizations>();
    return UnavailableWidget(
      context: context,
      textDescription: message ?? l10n.stylistLoadError,
      retryTap: onRetry,
    );
  }
}
