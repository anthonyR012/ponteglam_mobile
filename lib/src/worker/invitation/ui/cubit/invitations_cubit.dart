import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ponte_glam/src/worker/invitation/domain/use_case/do_list_invitations.dart';
import 'package:ponte_glam/src/worker/invitation/domain/use_case/do_respond_invitation.dart';
import 'package:ponte_glam/src/worker/invitation/ui/cubit/invitations_state.dart';

class InvitationsCubit extends Cubit<InvitationsState> {
  InvitationsCubit({
    required this.doListInvitations,
    required this.doRespondInvitation,
  }) : super(const InvitationsState());

  final DoListInvitations doListInvitations;
  final DoRespondInvitation doRespondInvitation;

  Future<void> load({bool silent = false}) async {
    if (!silent || state.status != InvitationsStatus.success) {
      emit(state.copyWith(
        status: InvitationsStatus.loading,
        invitations: state.invitations,
      ));
    }
    final result = await doListInvitations();
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(
        status: InvitationsStatus.failure,
        errorMessage: failure.message,
      )),
      (invitations) => emit(state.copyWith(
        status: InvitationsStatus.success,
        invitations: invitations,
      )),
    );
  }

  Future<void> respond(int invitationId, {required bool accept}) async {
    emit(state.copyWith(
      status: state.status,
      actionStatus: InvitationsActionStatus.loading,
      respondingId: invitationId,
    ));
    final result = await doRespondInvitation(
        invitationId: invitationId, accept: accept);
    if (isClosed) return;
    await result.fold(
      (failure) async => emit(state.copyWith(
        actionStatus: InvitationsActionStatus.failure,
        actionErrorMessage: failure.message,
      )),
      (_) async {
        emit(state.copyWith(
          actionStatus: accept
              ? InvitationsActionStatus.accepted
              : InvitationsActionStatus.rejected,
        ));
        await load(silent: true);
      },
    );
  }

  void resetAction() => emit(
      state.copyWith(actionStatus: InvitationsActionStatus.idle));
}
