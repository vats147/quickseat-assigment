// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'table_info.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$TableInfoImpl _$$TableInfoImplFromJson(Map<String, dynamic> json) =>
    _$TableInfoImpl(
      tableNumber: (json['tableNumber'] as num).toInt(),
      capacity: (json['capacity'] as num).toInt(),
      isActive: json['isActive'] as bool? ?? true,
    );

Map<String, dynamic> _$$TableInfoImplToJson(_$TableInfoImpl instance) =>
    <String, dynamic>{
      'tableNumber': instance.tableNumber,
      'capacity': instance.capacity,
      'isActive': instance.isActive,
    };
