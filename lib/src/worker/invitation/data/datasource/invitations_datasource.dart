import 'package:ponte_glam/src/worker/invitation/data/model/worker_invitation_model.dart';

abstract class InvitationsDatasource {
  Future<List<WorkerInvitationModel>> listInvitations(
      {required String authToken});

  Future<void> respondInvitation({
    required String authToken,
    required int invitationId,
    required bool accept,
  });
}
