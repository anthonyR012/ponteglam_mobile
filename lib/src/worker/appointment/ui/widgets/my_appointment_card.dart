import 'package:flutter/material.dart';
import 'package:ponte_glam/config/constant/assets_constant.dart';
import 'package:ponte_glam/config/constant/values_constant.dart';
import 'package:ponte_glam/config/theme/theme.dart';
import 'package:ponte_glam/core/utils/date_utils.dart';
import 'package:ponte_glam/di/get_it_instance.dart';
import 'package:ponte_glam/l10n/app_localizations.dart';
import 'package:ponte_glam/src/worker/appointment/data/model/my_appointment_model.dart';
import 'package:ponte_glam/src/worker/appointment/ui/widgets/appointment_badges.dart';

class MyAppointmentCard extends StatelessWidget {
  const MyAppointmentCard(
      {super.key, required this.appointment, required this.onTap});

  final MyAppointmentModel appointment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = getIt<AppLocalizations>();
    final start = appointment.startTime;
    final end = appointment.endTime;
    final bool needsCash = appointment.canConfirmCash;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(rounded10),
        side: needsCash
            ? const BorderSide(color: inProgressColorTheme, width: 1.5)
            : BorderSide.none,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(rounded10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      appointment.serviceName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: fontFamilyMontserrat,
                        fontWeight: FontWeight.bold,
                        fontSize: h4Size,
                        color: blackColorTheme,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  AppointmentPaymentBadge(appointment: appointment),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  AppointmentStatusChip(appointment: appointment),
                  if (needsCash) ...[
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        l10n.stylistCashPending,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: fontFamilyHind,
                          fontSize: 12,
                          color: grayTextColorTheme,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (start != null) ...[
                const SizedBox(height: 10),
                _InfoRow(
                  icon: Icons.event_outlined,
                  text: AppDateUtils.formatLongDate(start),
                ),
                const SizedBox(height: 4),
                _InfoRow(
                  icon: Icons.schedule_outlined,
                  text: end != null
                      ? '${AppDateUtils.formatTime12(start)} - ${AppDateUtils.formatTime12(end)}'
                      : AppDateUtils.formatTime12(start),
                ),
              ],
              if (appointment.clientName?.isNotEmpty ?? false) ...[
                const SizedBox(height: 4),
                _InfoRow(
                  icon: Icons.person_outline,
                  text: '${l10n.stylistClientLabel}: ${appointment.clientName}',
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: secondaryColorTheme),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: fontFamilyHind,
              fontSize: 14,
              color: blackColorTheme,
            ),
          ),
        ),
      ],
    );
  }
}
