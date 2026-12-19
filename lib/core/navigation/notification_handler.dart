import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ponte_glam/src/client/appointment/ui/appointment_detail_page.dart';
import 'package:ponte_glam/src/client/history/ui/history_page.dart';
import 'package:ponte_glam/config/constant/enum_constant.dart';
import 'package:ponte_glam/config/utils/session_mode_util.dart';
import 'package:ponte_glam/di/get_it_instance.dart';
import 'package:ponte_glam/shared/blocs/bloc_setting/setting_bloc.dart';
import 'package:ponte_glam/src/shared/roles/data/model/user_roles_model.dart';
import 'package:ponte_glam/src/supplier/home/ui/home_supplier_page.dart';
import 'package:ponte_glam/src/worker/home/ui/home_worker_page.dart';
import 'package:ponte_glam/src/worker/invitation/ui/worker_invitations_page.dart';

class NotificationHandler {
  static void handleNotificationTap(
      BuildContext context, Map<String, dynamic> data) {
    final String? goTo = data['go_to'] ?? data['action'];
    if (goTo == null) return;

    final String? appointmentIdStr = data['appointment_id'];
    final int? appointmentId =
        appointmentIdStr != null ? int.tryParse(appointmentIdStr) : null;

    final bool autoOpenRating = data['prompt_rating'] == 'true';

    switch (goTo) {
      case 'history':
      case 'client_appointments':
        context.pushNamed(AppointmentHistory.routeName);
        break;

      case 'appointment_detail':
        if (appointmentId != null) {
          context.pushNamed(
            AppointmentDetailPage.routeName,
            extra: {
              'appointmentId': appointmentId,
              'autoOpenRating': autoOpenRating,
            },
          );
        }
        break;

      case 'supplier_appointments':
        final workerProfile = _workerProfileForNotification();
        if (workerProfile != null) {
          context.goNamed(HomePageWorker.routeName,
              extra: workerProfile.toJson());
        } else {
          context.pushNamed(HomePageSupplier.routeName);
        }
        break;

      case 'worker_invitations':
        context.pushNamed(WorkerInvitationsPage.routeName);
        break;

      default:
        // go_to desconocido: no navegar a ningún lado para evitar crashes.
        break;
    }
  }

  static WorkerProfileModel? _workerProfileForNotification() {
    final roles = getIt<SettingBloc>().roles;
    if (SessionModeStore.mode == UserMode.worker) {
      final savedId = SessionModeStore.workerPlaceId;
      return savedId == null ? null : roles.workerProfileFor(savedId);
    }
    if (!roles.isOwner && roles.isWorker) return roles.workerProfiles.first;
    return null;
  }
}
