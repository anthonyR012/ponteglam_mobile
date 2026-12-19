import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:ponte_glam/config/constant/keys_constant.dart';
import 'package:ponte_glam/core/errors/failure.dart';
import 'package:ponte_glam/device/storage/istorage.dart';
import 'package:ponte_glam/di/get_it_instance.dart';
import 'package:ponte_glam/shared/blocs/bloc_setting/setting_bloc.dart';
import 'package:ponte_glam/src/shared/roles/data/model/user_roles_model.dart';
import 'package:ponte_glam/src/shared/roles/domain/repository/roles_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DoGetMyRoles {
  DoGetMyRoles({required this.repository});
  final RolesRepository repository;

  Future<Either<Failure, UserRolesModel>> call() async {
    final String authToken =
        await getIt<IStorage>().read(key: keyAuthToken) ?? '';
    final prefs = getIt<SharedPreferences>();

    final result = await repository.getMyRoles(authToken: authToken);
    return result.fold(
      (failure) {
        final cached = _readCached(prefs);
        if (cached == null) return Left(failure);
        getIt<SettingBloc>().roles = cached;
        return Right(cached);
      },
      (roles) {
        prefs.setString(keyUserRoles, jsonEncode(roles.toJson()));
        getIt<SettingBloc>().roles = roles;
        return Right(roles);
      },
    );
  }

  UserRolesModel? _readCached(SharedPreferences prefs) {
    final raw = prefs.getString(keyUserRoles);
    if (raw == null) return null;
    try {
      return userRolesModelFromJson(raw);
    } catch (_) {
      return null;
    }
  }
}
