import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:ponte_glam/core/utils/date_utils.dart';

List<WorkerInvitationModel> workerInvitationsFromJson(String str) =>
    List<WorkerInvitationModel>.from(
        json.decode(str).map((x) => WorkerInvitationModel.fromJson(x)));

class WorkerInvitationModel extends Equatable {
  const WorkerInvitationModel({
    required this.id,
    required this.headquarterId,
    required this.headquarterName,
    required this.status,
    this.createdAt,
  });

  final int id;
  final int headquarterId;
  final String headquarterName;
  final String status;
  final DateTime? createdAt;

  factory WorkerInvitationModel.fromJson(Map<String, dynamic> json) =>
      WorkerInvitationModel(
        id: json['id'] ?? 0,
        headquarterId: json['headquarter'] ?? 0,
        headquarterName: json['headquarter_name'] ?? '',
        status: json['status'] ?? 'pending',
        createdAt: json['created_at'] != null
            ? AppDateUtils.fromUtc(DateTime.parse(json['created_at']))
            : null,
      );

  @override
  List<Object?> get props =>
      [id, headquarterId, headquarterName, status, createdAt];
}
