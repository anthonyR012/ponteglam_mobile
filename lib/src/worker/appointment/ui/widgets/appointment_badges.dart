import 'package:flutter/material.dart';
import 'package:ponte_glam/config/constant/assets_constant.dart';
import 'package:ponte_glam/config/theme/theme.dart';
import 'package:ponte_glam/di/get_it_instance.dart';
import 'package:ponte_glam/l10n/app_localizations.dart';
import 'package:ponte_glam/src/worker/appointment/data/model/my_appointment_model.dart';

Color appointmentStatusColor(String status) => switch (status) {
      'active' => successColorTheme,
      'pending' => inProgressColorTheme,
      'cancelled' => cancelColorTheme,
      'completed' => secondaryColorTheme,
      _ => grayTextColorTheme,
    };

class AppointmentStatusChip extends StatelessWidget {
  const AppointmentStatusChip({super.key, required this.appointment});
  final MyAppointmentModel appointment;

  @override
  Widget build(BuildContext context) {
    final color = appointmentStatusColor(appointment.status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        appointment.statusDescription ?? appointment.status,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
          fontFamily: fontFamilyMontserrat,
        ),
      ),
    );
  }
}

class AppointmentPaymentBadge extends StatelessWidget {
  const AppointmentPaymentBadge({super.key, required this.appointment});
  final MyAppointmentModel appointment;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = getIt<AppLocalizations>();
    final bool isCash = appointment.isCash;
    final Color color = isCash ? successColorTheme : inProgressColorTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(isCash ? Icons.payments_outlined : Icons.credit_card,
              size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            isCash ? l10n.stylistPaymentCash : l10n.stylistPaymentCard,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
              fontFamily: fontFamilyMontserrat,
            ),
          ),
        ],
      ),
    );
  }
}
