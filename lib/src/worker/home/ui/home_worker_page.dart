import 'package:fancy_drawer/fancy_drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ponte_glam/config/constant/assets_constant.dart';
import 'package:ponte_glam/config/constant/enum_constant.dart';
import 'package:ponte_glam/config/theme/theme.dart';
import 'package:ponte_glam/config/utils/alert_manage_util.dart';
import 'package:ponte_glam/config/utils/navigation_util.dart';
import 'package:ponte_glam/di/get_it_instance.dart';
import 'package:ponte_glam/l10n/app_localizations.dart';
import 'package:ponte_glam/shared/blocs/bloc_home/home_bloc.dart';
import 'package:ponte_glam/shared/model/company_model.dart';
import 'package:ponte_glam/shared/model/headquarter_model.dart';
import 'package:ponte_glam/shared/widgets/fancy_drawer_widget.dart';
import 'package:ponte_glam/shared/widgets/snack_bar_simple_widget.dart';
import 'package:ponte_glam/src/shared/roles/data/model/user_roles_model.dart';
import 'package:ponte_glam/src/supplier/notification/ui/supplier_notification_page.dart';
import 'package:ponte_glam/src/worker/appointment/ui/cubit/my_appointments_cubit.dart';
import 'package:ponte_glam/src/worker/appointment/ui/cubit/my_appointments_state.dart';
import 'package:ponte_glam/src/worker/appointment/ui/my_appointments_view.dart';
import 'package:ponte_glam/src/worker/invitation/ui/worker_invitations_page.dart';

class HomePageWorker extends StatefulWidget {
  const HomePageWorker({super.key, required this.profile});

  static const String routeName = 'home_worker';
  final WorkerProfileModel profile;

  @override
  State<HomePageWorker> createState() => _HomePageWorkerState();
}

class _HomePageWorkerState extends State<HomePageWorker>
    with SingleTickerProviderStateMixin {
  late final FancyDrawerController _controllerMenu;
  late final MyAppointmentsCubit _appointmentsCubit;
  final NotifierNav _notifierNav =
      NotifierNav(routeName: HomePageWorker.routeName);
  late final HeadquarterModel _headquarter;

  @override
  void initState() {
    super.initState();
    _controllerMenu = FancyDrawerController(
        vsync: this, duration: const Duration(milliseconds: 250))
      ..addListener(() {
        setState(() {});
      });
    _headquarter = HeadquarterModel.empty().copyWith(
      id: widget.profile.headquarterId,
      name: widget.profile.headquarterName,
      companyInfo:
          CompanyModel.empty().copyWith(name: widget.profile.companyName),
    );
    _appointmentsCubit = getIt<MyAppointmentsCubit>()
      ..load(headquarterId: widget.profile.headquarterId);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context
          .read<HomeBloc>()
          .add(DoGetUnreadCountEvent(companyId: widget.profile.companyId));
    });
  }

  @override
  void dispose() {
    _controllerMenu.dispose();
    _appointmentsCubit.close();
    super.dispose();
  }

  void _onActionChanged(BuildContext context, MyAppointmentsState state) {
    final AppLocalizations l10n = getIt<AppLocalizations>();
    final alerts = getIt<AlertManageUtil>();
    if (state.actionStatus == MyAppointmentsActionStatus.loading) {
      alerts.show(type: OverlayAlertType.load);
      return;
    }
    alerts.hide(type: OverlayAlertType.load);

    if (state.actionStatus == MyAppointmentsActionStatus.success) {
      PonteSnackBar.show(
        context,
        message: state.lastAction == MyAppointmentsAction.cancelled
            ? l10n.stylistBookingCancelled
            : l10n.stylistPaymentConfirmed,
        type: TypeAlert.success,
      );
    } else if (state.actionStatus == MyAppointmentsActionStatus.failure) {
      PonteSnackBar.show(
        context,
        message: state.actionErrorMessage ?? l10n.stylistLoadError,
        type: TypeAlert.error,
      );
    }
    _appointmentsCubit.resetAction();
  }

  Widget _buildBody() {
    switch (_notifierNav.routeName) {
      case SupplierNotificationPage.routeName:
        return SupplierNotificationPage(
          companyId: widget.profile.companyId,
          headquarter: _headquarter,
          controllerMenu: _controllerMenu,
        );
      case WorkerInvitationsPage.routeName:
        return WorkerInvitationsPage(
          controllerMenu: _controllerMenu,
          sessionRole: SessionRole.worker,
        );
      default:
        return MyAppointmentsView(
          profile: widget.profile,
          controllerMenu: _controllerMenu,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = getIt<AppLocalizations>();
    return PopScope(
      canPop: false,
      child: BlocProvider.value(
        value: _appointmentsCubit,
        child: BlocListener<MyAppointmentsCubit, MyAppointmentsState>(
          listenWhen: (previous, current) =>
              previous.actionStatus != current.actionStatus &&
              current.actionStatus != MyAppointmentsActionStatus.idle,
          listener: _onActionChanged,
          child: SafeArea(
            child: FancyDrawerWrapperCustom(
              sessionRole: SessionRole.worker,
              controller: _controllerMenu,
              notifierNav: _notifierNav,
              currentHeadquarter: _headquarter,
              listButtonNav: [
                ButtonNavModel(
                  description: l10n.stylistHomeTitle,
                  iconData: Icons.event_note_outlined,
                  goto: HomePageWorker.routeName,
                ),
                ButtonNavModel(
                  description: l10n.titleNotification,
                  icon: iconNotification,
                  goto: SupplierNotificationPage.routeName,
                  showBadge: true,
                ),
                ButtonNavModel(
                  description: l10n.titleWorkerInvitations,
                  iconData: Icons.mail_outline,
                  goto: WorkerInvitationsPage.routeName,
                ),
              ],
              child: Scaffold(
                backgroundColor: backgroundColorTheme,
                body: ListenableBuilder(
                  listenable: _notifierNav,
                  builder: (context, _) => _buildBody(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
