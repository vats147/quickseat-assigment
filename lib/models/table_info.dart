import 'package:freezed_annotation/freezed_annotation.dart';

part 'table_info.freezed.dart';
part 'table_info.g.dart';

@freezed
class TableInfo with _$TableInfo {
  const factory TableInfo({
    required int tableNumber,
    required int capacity,
    @Default(true) bool isActive,
  }) = _TableInfo;

  factory TableInfo.fromJson(Map<String, dynamic> json) =>
      _$TableInfoFromJson(json);
}
