import 'package:freezed_annotation/freezed_annotation.dart';

part 'reservation.freezed.dart';
part 'reservation.g.dart';

@freezed
class Reservation with _$Reservation {
  const factory Reservation({
    required String id,
    required String firstName,
    required String lastName,
    required String phoneNumber,
    required DateTime dateTime,
    required int partySize,
    required int tableNumber,
    @Default('Confirmed') String status, // Confirmed, Cancelled
    String? notes,
  }) = _Reservation;

  factory Reservation.fromJson(Map<String, dynamic> json) =>
      _$ReservationFromJson(json);
}
