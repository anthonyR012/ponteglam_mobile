import 'package:fancy_drawer/fancy_drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ponte_glam/config/constant/assets_constant.dart';
import 'package:ponte_glam/config/constant/enum_constant.dart';
import 'package:ponte_glam/config/theme/theme.dart';
import 'package:ponte_glam/di/get_it_instance.dart';
import 'package:ponte_glam/l10n/app_localizations.dart';
import 'package:ponte_glam/shared/blocs/bloc_setting/setting_bloc.dart';
import 'package:ponte_glam/shared/model/user_model.dart';
import 'package:ponte_glam/shared/widgets/circle_image_profile_widget.dart';
import 'package:ponte_glam/shared/widgets/custom_main_app_bar_widget.dart';
import 'package:ponte_glam/src/shared/roles/data/model/user_roles_model.dart';
import 'package:ponte_glam/src/worker/appointment/data/model/my_appointment_model.dart';
import 'package:ponte_glam/src/worker/appointment/ui/cubit/my_appointments_cubit.dart';
import 'package:ponte_glam/src/worker/appointment/ui/cubit/my_appointments_state.dart';
import 'package:ponte_glam/src/worker/appointment/ui/widgets/my_appointment_detail_sheet.dart';
import 'package:ponte_glam/src/worker/appointment/ui/widgets/my_appointments_list.dart';

class MyAppointmentsView extends StatelessWidget {
  const MyAppointmentsView({
    super.key,
    required this.profile,
    required this.controllerMenu,
  });

  final WorkerProfileModel profile;
  final FancyDrawerController controllerMenu;

  void _openDetail(BuildContext context, MyAppointmentModel appointment) {
    final cubit = context.read<MyAppointmentsCubit>();
    showMyAppointmentDetailSheet(
      context: context,
      appointment: appointment,
      onAction: (action, reason) => switch (action) {
        MyAppointmentSheetResult.cancel =>
          cubit.cancel(appointment.appointmentId, reason ?? ''),
        MyAppointmentSheetResult.confirmCash =>
          cubit.confirmCash(appointment.appointmentId),
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = getIt<AppLocalizations>();
    final UserModel user = getIt<SettingBloc>().user ?? UserModel.empty();
    final cubit = context.read<MyAppointmentsCubit>();
    Future<void> refresh() => cubit.load(silent: true);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: backgroundColorTheme,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(116.0),
          child: CustomMainAppBar(
            iconMenu: true,
            controllerMenu: controllerMenu,
            sessionRole: SessionRole.worker,
            leftContent: 40,
            top: 20,
            textAppBar: l10n.stylistHomeTitle,
            subtitleAppBar: profile.headquarterName,
            trailingAppBar: CircleImageProfile(
              size: MediaQuery.of(context).size.width * 0.13,
              showSubIcon: false,
              typeSourceImage: TypeSourceImage.network,
              imageMain: user.picture,
            ),
          ),
        ),
        body: Column(
          children: [
            TabBar(
              labelColor: primaryColorTheme,
              unselectedLabelColor: grayTextColorTheme,
              indicatorColor: primaryColorTheme,
              labelStyle: const TextStyle(
                  fontFamily: fontFamilyMontserrat,
                  fontWeight: FontWeight.bold),
              tabs: [
                Tab(text: l10n.stylistTabUpcoming),
                Tab(text: l10n.stylistTabPast),
              ],
            ),
            Expanded(
              child: BlocBuilder<MyAppointmentsCubit, MyAppointmentsState>(
                builder: (context, state) => TabBarView(
                  children: [
                    MyAppointmentsList(
                      status: state.status,
                      appointments: state.upcoming,
                      emptyText: l10n.stylistNoPendingBookings,
                      errorText: state.errorMessage,
                      onRefresh: refresh,
                      onTapAppointment: (item) => _openDetail(context, item),
                    ),
                    MyAppointmentsList(
                      status: state.status,
                      appointments: state.past,
                      emptyText: l10n.stylistNoPastBookings,
                      errorText: state.errorMessage,
                      onRefresh: refresh,
                      onTapAppointment: (item) => _openDetail(context, item),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
