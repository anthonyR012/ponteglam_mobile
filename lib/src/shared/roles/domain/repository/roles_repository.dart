import 'package:dartz/dartz.dart';
import 'package:ponte_glam/core/errors/failure.dart';
import 'package:ponte_glam/src/shared/roles/data/model/user_roles_model.dart';

abstract class RolesRepository {
  Future<Either<Failure, UserRolesModel>> getMyRoles(
      {required String authToken});
}
