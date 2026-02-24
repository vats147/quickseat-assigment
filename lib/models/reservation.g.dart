// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reservation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ReservationImpl _$$ReservationImplFromJson(Map<String, dynamic> json) =>
    _$ReservationImpl(
      id: json['id'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      phoneNumber: json['phoneNumber'] as String,
      dateTime: DateTime.parse(json['dateTime'] as String),
      partySize: (json['partySize'] as num).toInt(),
      tableNumber: (json['tableNumber'] as num).toInt(),
      status: json['status'] as String? ?? 'Confirmed',
      notes: json['notes'] as String?,
    );

Map<String, dynamic> _$$ReservationImplToJson(_$ReservationImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'firstName': instance.firstName,
      'lastName': instance.lastName,
      'phoneNumber': instance.phoneNumber,
      'dateTime': instance.dateTime.toIso8601String(),
      'partySize': instance.partySize,
      'tableNumber': instance.tableNumber,
      'status': instance.status,
      'notes': instance.notes,
    };
