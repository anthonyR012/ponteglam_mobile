import 'package:dartz/dartz.dart';
import 'package:ponte_glam/config/constant/keys_constant.dart';
import 'package:ponte_glam/core/errors/failure.dart';
import 'package:ponte_glam/device/storage/istorage.dart';
import 'package:ponte_glam/di/get_it_instance.dart';
import 'package:ponte_glam/src/worker/invitation/data/model/worker_invitation_model.dart';
import 'package:ponte_glam/src/worker/invitation/domain/repository/invitations_repository.dart';

class DoListInvitations {
  DoListInvitations({required this.repository});
  final InvitationsRepository repository;

  Future<Either<Failure, List<WorkerInvitationModel>>> call() async {
    final String authToken =
        await getIt<IStorage>().read(key: keyAuthToken) ?? '';
    return repository.listInvitations(authToken: authToken);
  }
}
