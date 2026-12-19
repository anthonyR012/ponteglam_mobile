import 'dart:convert';

import 'package:equatable/equatable.dart';

UserRolesModel userRolesModelFromJson(String str) =>
    UserRolesModel.fromJson(json.decode(str));

class RoleHeadquarterModel extends Equatable {
  const RoleHeadquarterModel({
    required this.id,
    required this.name,
    required this.companyId,
    required this.companyName,
  });

  final int id;
  final String name;
  final int companyId;
  final String companyName;

  factory RoleHeadquarterModel.fromJson(Map<String, dynamic> json) =>
      RoleHeadquarterModel(
        id: json['id'] ?? 0,
        name: json['name'] ?? '',
        companyId: json['company_id'] ?? 0,
        companyName: json['company_name'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'company_id': companyId,
        'company_name': companyName,
      };

  @override
  List<Object?> get props => [id, name, companyId, companyName];
}

class WorkerProfileModel extends Equatable {
  const WorkerProfileModel({
    required this.workerId,
    required this.headquarterId,
    required this.headquarterName,
    required this.companyId,
    required this.companyName,
  });

  final int workerId;
  final int headquarterId;
  final String headquarterName;
  final int companyId;
  final String companyName;

  factory WorkerProfileModel.fromJson(Map<String, dynamic> json) =>
      WorkerProfileModel(
        workerId: json['worker_id'] ?? 0,
        headquarterId: json['headquarter_id'] ?? 0,
        headquarterName: json['headquarter_name'] ?? '',
        companyId: json['company_id'] ?? 0,
        companyName: json['company_name'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'worker_id': workerId,
        'headquarter_id': headquarterId,
        'headquarter_name': headquarterName,
        'company_id': companyId,
        'company_name': companyName,
      };

  @override
  List<Object?> get props =>
      [workerId, headquarterId, headquarterName, companyId, companyName];
}

class UserRolesModel extends Equatable {
  const UserRolesModel({
    this.isOwner = false,
    this.ownedHeadquarters = const [],
    this.workerProfiles = const [],
  });

  final bool isOwner;
  final List<RoleHeadquarterModel> ownedHeadquarters;
  final List<WorkerProfileModel> workerProfiles;

  bool get isWorker => workerProfiles.isNotEmpty;

  WorkerProfileModel? workerProfileFor(int headquarterId) {
    for (final profile in workerProfiles) {
      if (profile.headquarterId == headquarterId) return profile;
    }
    return null;
  }

  factory UserRolesModel.fromJson(Map<String, dynamic> json) => UserRolesModel(
        isOwner: json['is_owner'] ?? false,
        ownedHeadquarters: (json['owned_headquarters'] as List<dynamic>?)
                ?.map((e) =>
                    RoleHeadquarterModel.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
        workerProfiles: (json['worker_profiles'] as List<dynamic>?)
                ?.map(
                    (e) => WorkerProfileModel.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
      );

  Map<String, dynamic> toJson() => {
        'is_owner': isOwner,
        'owned_headquarters': ownedHeadquarters.map((e) => e.toJson()).toList(),
        'worker_profiles': workerProfiles.map((e) => e.toJson()).toList(),
      };

  @override
  List<Object?> get props => [isOwner, ownedHeadquarters, workerProfiles];
}
