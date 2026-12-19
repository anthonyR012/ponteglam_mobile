import 'package:dartz/dartz.dart';
import 'package:ponte_glam/config/constant/keys_constant.dart';
import 'package:ponte_glam/core/errors/failure.dart';
import 'package:ponte_glam/device/storage/istorage.dart';
import 'package:ponte_glam/di/get_it_instance.dart';
import 'package:ponte_glam/src/shared/roles/domain/use_case/do_get_my_roles.dart';
import 'package:ponte_glam/src/worker/invitation/domain/repository/invitations_repository.dart';

class DoRespondInvitation {
  DoRespondInvitation({required this.repository});
  final InvitationsRepository repository;

  Future<Either<Failure, void>> call(
      {required int invitationId, required bool accept}) async {
    final String authToken =
        await getIt<IStorage>().read(key: keyAuthToken) ?? '';
    final result = await repository.respondInvitation(
      authToken: authToken,
      invitationId: invitationId,
      accept: accept,
    );
    if (accept && result.isRight()) {
      await getIt<DoGetMyRoles>()();
    }
    return result;
  }
}
