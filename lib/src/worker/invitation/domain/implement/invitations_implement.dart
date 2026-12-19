import 'package:dartz/dartz.dart';
import 'package:ponte_glam/core/errors/failure.dart';
import 'package:ponte_glam/src/worker/invitation/data/datasource/invitations_datasource.dart';
import 'package:ponte_glam/src/worker/invitation/data/model/worker_invitation_model.dart';
import 'package:ponte_glam/src/worker/invitation/domain/repository/invitations_repository.dart';

class InvitationsImplement extends InvitationsRepository {
  InvitationsImplement(this._datasource);
  final InvitationsDatasource _datasource;

  Left<Failure, T> _left<T>(Object e, StackTrace stackTrace) {
    if (e is! Failure) {
      catchError(e.toString(), stackTrace.toString());
    }
    return Left(e is Failure ? e : UnknownFailure(e.toString()));
  }

  @override
  Future<Either<Failure, List<WorkerInvitationModel>>> listInvitations(
      {required String authToken}) async {
    try {
      return Right(await _datasource.listInvitations(authToken: authToken));
    } catch (e, stackTrace) {
      return _left(e, stackTrace);
    }
  }

  @override
  Future<Either<Failure, void>> respondInvitation({
    required String authToken,
    required int invitationId,
    required bool accept,
  }) async {
    try {
      await _datasource.respondInvitation(
        authToken: authToken,
        invitationId: invitationId,
        accept: accept,
      );
      return const Right(null);
    } catch (e, stackTrace) {
      return _left(e, stackTrace);
    }
  }
}
