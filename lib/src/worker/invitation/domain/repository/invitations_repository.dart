import 'package:dartz/dartz.dart';
import 'package:ponte_glam/core/errors/failure.dart';
import 'package:ponte_glam/src/worker/invitation/data/model/worker_invitation_model.dart';

abstract class InvitationsRepository {
  Future<Either<Failure, List<WorkerInvitationModel>>> listInvitations(
      {required String authToken});

  Future<Either<Failure, void>> respondInvitation({
    required String authToken,
    required int invitationId,
    required bool accept,
  });
}
