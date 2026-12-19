import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:ponte_glam/core/utils/date_utils.dart';
import 'package:ponte_glam/shared/model/address_model.dart';
import 'package:ponte_glam/shared/model/appointment_addon_model.dart';

List<MyAppointmentModel> myAppointmentsFromJson(String str) =>
    List<MyAppointmentModel>.from(
        json.decode(str).map((x) => MyAppointmentModel.fromJson(x)));

class MyAppointmentModel extends Equatable {
  const MyAppointmentModel({
    required this.id,
    required this.appointmentId,
    required this.serviceName,
    required this.status,
    required this.paymentMethod,
    this.startTime,
    this.endTime,
    this.statusDescription,
    this.cashPaymentRegistered = false,
    this.canConfirmCash = false,
    this.canCancel = false,
    this.clientName,
    this.addons = const [],
    this.isHomeService = false,
    this.homeAddress,
    this.cancelledBy,
    this.cancelledByName,
    this.cancellationReason,
  });

  final int id;
  final int appointmentId;
  final String serviceName;
  final DateTime? startTime;
  final DateTime? endTime;
  final String status;
  final String? statusDescription;
  final String paymentMethod;
  final bool cashPaymentRegistered;
  final bool canConfirmCash;
  final bool canCancel;
  final String? clientName;
  final List<AppointmentAddonModel> addons;
  final bool isHomeService;
  final AddressModel? homeAddress;
  final String? cancelledBy;
  final String? cancelledByName;
  final String? cancellationReason;

  bool get isCash => paymentMethod == 'cash';
  bool get isCancelled => status == 'cancelled';

  factory MyAppointmentModel.fromJson(Map<String, dynamic> json) =>
      MyAppointmentModel(
        id: json['id'] ?? 0,
        appointmentId: json['appointment_id'] ?? 0,
        serviceName: json['service_name'] ?? '',
        startTime: json['start_time'] != null
            ? AppDateUtils.fromUtc(DateTime.parse(json['start_time']))
            : null,
        endTime: json['end_time'] != null
            ? AppDateUtils.fromUtc(DateTime.parse(json['end_time']))
            : null,
        status: json['status'] ?? '',
        statusDescription: json['status_description'],
        paymentMethod: json['payment_method'] ?? 'card',
        cashPaymentRegistered: json['cash_payment_registered'] ?? false,
        canConfirmCash: json['can_confirm_cash'] ?? false,
        canCancel: json['can_cancel'] ?? false,
        clientName: json['client_name'],
        addons: (json['addons'] as List<dynamic>?)
                ?.map((e) =>
                    AppointmentAddonModel.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
        isHomeService: json['is_home_service'] ?? false,
        homeAddress: json['home_address'] != null
            ? AddressModel.fromJson(json['home_address'])
            : null,
        cancelledBy: json['cancelled_by'],
        cancelledByName: json['cancelled_by_name'],
        cancellationReason: json['cancellation_reason'],
      );

  @override
  List<Object?> get props => [
        id,
        appointmentId,
        serviceName,
        startTime,
        endTime,
        status,
        statusDescription,
        paymentMethod,
        cashPaymentRegistered,
        canConfirmCash,
        canCancel,
        clientName,
        addons,
        isHomeService,
        homeAddress,
        cancelledBy,
        cancelledByName,
        cancellationReason,
      ];
}
