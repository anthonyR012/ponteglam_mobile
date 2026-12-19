import 'package:fancy_drawer/fancy_drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ponte_glam/config/constant/assets_constant.dart';
import 'package:ponte_glam/config/constant/enum_constant.dart';
import 'package:ponte_glam/config/theme/theme.dart';
import 'package:ponte_glam/di/get_it_instance.dart';
import 'package:ponte_glam/l10n/app_localizations.dart';
import 'package:ponte_glam/shared/widgets/custom_main_app_bar_widget.dart';
import 'package:ponte_glam/shared/widgets/snack_bar_simple_widget.dart';
import 'package:ponte_glam/shared/widgets/unavailable_widget.dart';
import 'package:ponte_glam/src/worker/invitation/data/model/worker_invitation_model.dart';
import 'package:ponte_glam/src/worker/invitation/ui/cubit/invitations_cubit.dart';
import 'package:ponte_glam/src/worker/invitation/ui/cubit/invitations_state.dart';

class WorkerInvitationsPage extends StatelessWidget {
  const WorkerInvitationsPage({
    super.key,
    this.controllerMenu,
    this.sessionRole = SessionRole.client,
  });

  static const String routeName = 'worker_invitations';
  final FancyDrawerController? controllerMenu;
  final SessionRole sessionRole;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<InvitationsCubit>()..load(),
      child: _InvitationsView(
          controllerMenu: controllerMenu, sessionRole: sessionRole),
    );
  }
}

class _InvitationsView extends StatelessWidget {
  const _InvitationsView(
      {required this.controllerMenu, required this.sessionRole});
  final FancyDrawerController? controllerMenu;
  final SessionRole sessionRole;

  void _onStateChanged(BuildContext context, InvitationsState state) {
    final AppLocalizations l10n = getIt<AppLocalizations>();
    switch (state.actionStatus) {
      case InvitationsActionStatus.accepted:
        PonteSnackBar.show(context,
            message: l10n.invitationAccepted, type: TypeAlert.success);
      case InvitationsActionStatus.rejected:
        PonteSnackBar.show(context,
            message: l10n.invitationRejected, type: TypeAlert.info);
      case InvitationsActionStatus.failure:
        PonteSnackBar.show(context,
            message: state.actionErrorMessage ?? l10n.invitationsLoadError,
            type: TypeAlert.error);
      case InvitationsActionStatus.idle:
      case InvitationsActionStatus.loading:
        return;
    }
    context.read<InvitationsCubit>().resetAction();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = getIt<AppLocalizations>();
    return Scaffold(
      backgroundColor: backgroundColorTheme,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(116.0),
        child: CustomMainAppBar(
          iconMenu: controllerMenu != null,
          controllerMenu: controllerMenu,
          sessionRole: sessionRole,
          leftContent: 40,
          top: 20,
          textAppBar: l10n.titleWorkerInvitations,
        ),
      ),
      body: BlocConsumer<InvitationsCubit, InvitationsState>(
        listenWhen: (previous, current) =>
            previous.actionStatus != current.actionStatus,
        listener: _onStateChanged,
        builder: (context, state) {
          final cubit = context.read<InvitationsCubit>();
          final bool loadingFirst = state.invitations.isEmpty &&
              (state.status == InvitationsStatus.loading ||
                  state.status == InvitationsStatus.initial);
          if (loadingFirst) {
            return const Center(
                child: CircularProgressIndicator(color: primaryColorTheme));
          }
          final bool failed = state.status == InvitationsStatus.failure &&
              state.invitations.isEmpty;

          return RefreshIndicator(
            color: primaryColorTheme,
            onRefresh: () => cubit.load(silent: true),
            child: failed || state.invitations.isEmpty
                ? LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: ConstrainedBox(
                        constraints:
                            BoxConstraints(minHeight: constraints.maxHeight),
                        child: Center(
                          child: UnavailableWidget(
                            context: context,
                            textDescription: failed
                                ? state.errorMessage ?? l10n.invitationsLoadError
                                : l10n.invitationsEmpty,
                            retryTap: failed ? cubit.load : null,
                          ),
                        ),
                      ),
                    ),
                  )
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    itemCount: state.invitations.length,
                    itemBuilder: (context, index) {
                      final invitation = state.invitations[index];
                      return _InvitationCard(
                        invitation: invitation,
                        isBusy: state.actionStatus ==
                                InvitationsActionStatus.loading &&
                            state.respondingId == invitation.id,
                        onAccept: () =>
                            cubit.respond(invitation.id, accept: true),
                        onReject: () =>
                            cubit.respond(invitation.id, accept: false),
                      );
                    },
                  ),
          );
        },
      ),
    );
  }
}

class _InvitationCard extends StatelessWidget {
  const _InvitationCard({
    required this.invitation,
    required this.isBusy,
    required this.onAccept,
    required this.onReject,
  });

  final WorkerInvitationModel invitation;
  final bool isBusy;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = getIt<AppLocalizations>();
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.mail_outline, color: secondaryColorTheme),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.invitationsInvitedTo(invitation.headquarterName),
                    style: const TextStyle(
                      fontFamily: fontFamilyMontserrat,
                      fontWeight: FontWeight.bold,
                      color: blackColorTheme,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (isBusy)
              const Center(
                  child: CircularProgressIndicator(color: primaryColorTheme))
            else
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onReject,
                      child: Text(l10n.invitationReject),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColorTheme,
                        foregroundColor: whiteColorTheme,
                      ),
                      onPressed: onAccept,
                      child: Text(l10n.invitationAccept),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
