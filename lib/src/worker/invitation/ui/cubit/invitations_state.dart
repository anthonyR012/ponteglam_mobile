import 'package:equatable/equatable.dart';
import 'package:ponte_glam/src/worker/invitation/data/model/worker_invitation_model.dart';

enum InvitationsStatus { initial, loading, success, failure }

enum InvitationsActionStatus { idle, loading, accepted, rejected, failure }

class InvitationsState extends Equatable {
  const InvitationsState({
    this.status = InvitationsStatus.initial,
    this.invitations = const [],
    this.errorMessage,
    this.actionStatus = InvitationsActionStatus.idle,
    this.actionErrorMessage,
    this.respondingId,
  });

  final InvitationsStatus status;
  final List<WorkerInvitationModel> invitations;
  final String? errorMessage;
  final InvitationsActionStatus actionStatus;
  final String? actionErrorMessage;
  final int? respondingId;

  InvitationsState copyWith({
    InvitationsStatus? status,
    List<WorkerInvitationModel>? invitations,
    String? errorMessage,
    InvitationsActionStatus? actionStatus,
    String? actionErrorMessage,
    int? respondingId,
  }) =>
      InvitationsState(
        status: status ?? this.status,
        invitations: invitations ?? this.invitations,
        errorMessage: errorMessage,
        actionStatus: actionStatus ?? this.actionStatus,
        actionErrorMessage: actionErrorMessage,
        respondingId: respondingId,
      );

  @override
  List<Object?> get props => [
        status,
        invitations,
        errorMessage,
        actionStatus,
        actionErrorMessage,
        respondingId,
      ];
}
