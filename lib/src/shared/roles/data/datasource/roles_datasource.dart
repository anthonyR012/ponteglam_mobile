import 'package:ponte_glam/src/shared/roles/data/model/user_roles_model.dart';

abstract class RolesDatasource {
  Future<UserRolesModel> getMyRoles({required String authToken});
}
