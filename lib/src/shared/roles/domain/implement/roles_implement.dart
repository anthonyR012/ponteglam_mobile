import 'package:dartz/dartz.dart';
import 'package:ponte_glam/core/errors/failure.dart';
import 'package:ponte_glam/src/shared/roles/data/datasource/roles_datasource.dart';
import 'package:ponte_glam/src/shared/roles/data/model/user_roles_model.dart';
import 'package:ponte_glam/src/shared/roles/domain/repository/roles_repository.dart';

class RolesImplement extends RolesRepository {
  RolesImplement(this._datasource);
  final RolesDatasource _datasource;

  @override
  Future<Either<Failure, UserRolesModel>> getMyRoles(
      {required String authToken}) async {
    try {
      return Right(await _datasource.getMyRoles(authToken: authToken));
    } catch (e, stackTrace) {
      if (e is! Failure) {
        catchError(e.toString(), stackTrace.toString());
      }
      return Left(e is Failure ? e : UnknownFailure(e.toString()));
    }
  }
}
