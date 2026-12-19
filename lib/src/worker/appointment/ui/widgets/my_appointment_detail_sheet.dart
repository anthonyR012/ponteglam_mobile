import 'package:flutter/material.dart';
import 'package:ponte_glam/config/constant/assets_constant.dart';
import 'package:ponte_glam/config/constant/values_constant.dart';
import 'package:ponte_glam/config/theme/theme.dart';
import 'package:ponte_glam/core/utils/date_utils.dart';
import 'package:ponte_glam/di/get_it_instance.dart';
import 'package:ponte_glam/l10n/app_localizations.dart';
import 'package:ponte_glam/shared/widgets/addon_detail_section.dart';
import 'package:ponte_glam/shared/widgets/cancel_reason_dialog.dart';
import 'package:ponte_glam/shared/widgets/ponte_alert_dialog.dart';
import 'package:ponte_glam/src/worker/appointment/data/model/my_appointment_model.dart';
import 'package:ponte_glam/src/worker/appointment/ui/widgets/appointment_badges.dart';

enum MyAppointmentSheetResult { cancel, confirmCash }

typedef MyAppointmentSheetAction = void Function(
    MyAppointmentSheetResult action, String? reason);

Future<void> showMyAppointmentDetailSheet({
  required BuildContext context,
  required MyAppointmentModel appointment,
  required MyAppointmentSheetAction onAction,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: whiteColorTheme,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _MyAppointmentDetail(
      appointment: appointment,
      onAction: onAction,
    ),
  );
}

class _MyAppointmentDetail extends StatelessWidget {
  const _MyAppointmentDetail(
      {required this.appointment, required this.onAction});

  final MyAppointmentModel appointment;
  final MyAppointmentSheetAction onAction;

  Future<void> _cancel(BuildContext context) async {
    final String? reason = await showCancelReasonDialog(context);
    if (reason == null || !context.mounted) return;
    Navigator.pop(context);
    onAction(MyAppointmentSheetResult.cancel, reason);
  }

  Future<void> _confirmCash(BuildContext context) async {
    final AppLocalizations l10n = getIt<AppLocalizations>();
    final bool? confirmed = await PonteAlertDialog.show(
      context,
      title: l10n.stylistConfirmPayment,
      message: l10n.stylistConfirmPaymentMessage,
      confirmText: l10n.stylistConfirmPaymentAction,
    );
    if (confirmed != true || !context.mounted) return;
    Navigator.pop(context);
    onAction(MyAppointmentSheetResult.confirmCash, null);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = getIt<AppLocalizations>();
    final start = appointment.startTime;
    final end = appointment.endTime;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              appointment.serviceName,
              style: const TextStyle(
                fontFamily: fontFamilyMontserrat,
                fontWeight: FontWeight.bold,
                fontSize: h3Size,
                color: primaryColorTheme,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.stylistBookingNumber(appointment.appointmentId),
              style: const TextStyle(
                  fontFamily: fontFamilyHind, color: grayTextColorTheme),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                AppointmentStatusChip(appointment: appointment),
                const SizedBox(width: 8),
                AppointmentPaymentBadge(appointment: appointment),
              ],
            ),
            const SizedBox(height: 16),
            if (start != null)
              _DetailLine(
                icon: Icons.event_outlined,
                text:
                    '${AppDateUtils.formatLongDate(start)}, ${AppDateUtils.formatTime12(start)}'
                    '${end != null ? ' - ${AppDateUtils.formatTime12(end)}' : ''}',
              ),
            if (appointment.clientName?.isNotEmpty ?? false)
              _DetailLine(
                icon: Icons.person_outline,
                text: '${l10n.stylistClientLabel}: ${appointment.clientName}',
              ),
            if (appointment.isCash)
              _DetailLine(
                icon: Icons.payments_outlined,
                text: appointment.cashPaymentRegistered
                    ? l10n.stylistCashRegistered
                    : l10n.stylistCashPending,
              ),
            if (appointment.isHomeService)
              _DetailLine(
                icon: Icons.home_outlined,
                text: appointment.homeAddress != null
                    ? '${l10n.stylistHomeService}: ${appointment.homeAddress!.address}'
                    : l10n.stylistHomeService,
              ),
            if (appointment.addons.isNotEmpty) ...[
              const SizedBox(height: 8),
              AddonDetailSection(addons: appointment.addons),
            ],
            if (appointment.isCancelled) ...[
              const SizedBox(height: 8),
              if (appointment.cancelledByName != null)
                _DetailLine(
                  icon: Icons.cancel_outlined,
                  text:
                      '${l10n.stylistCancelledBy}: ${appointment.cancelledByName}',
                ),
              if (appointment.cancellationReason?.isNotEmpty ?? false)
                _DetailLine(
                  icon: Icons.notes_outlined,
                  text:
                      '${l10n.stylistCancelReasonShort}: ${appointment.cancellationReason}',
                ),
            ],
            if (appointment.canConfirmCash) ...[
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColorTheme,
                    foregroundColor: whiteColorTheme,
                  ),
                  icon: const Icon(Icons.check_circle_outline),
                  label: Text(l10n.stylistConfirmPayment),
                  onPressed: () => _confirmCash(context),
                ),
              ),
            ],
            if (appointment.canCancel) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.cancel_outlined,
                      color: cancelColorTheme),
                  label: Text(l10n.stylistCancelBooking,
                      style: const TextStyle(color: cancelColorTheme)),
                  style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: cancelColorTheme)),
                  onPressed: () => _cancel(context),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: secondaryColorTheme),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontFamily: fontFamilyHind,
                fontSize: 14,
                color: blackColorTheme,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
