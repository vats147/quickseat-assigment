import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../models/reservation.dart';
import '../models/table_info.dart';

part 'reservation_provider.g.dart';

@Riverpod(keepAlive: true)
class Reservations extends _$Reservations {
  @override
  Stream<List<Reservation>> build() {
    return FirebaseFirestore.instance
        .collection('reservations')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map((doc) {
            final data = doc.data();
            // Firestore Timestamp to ISO-8601 string for Freezed compatibility
            if (data['dateTime'] is Timestamp) {
              data['dateTime'] = (data['dateTime'] as Timestamp)
                  .toDate()
                  .toIso8601String();
            }
            return Reservation.fromJson({...data, 'id': doc.id});
          }).toList(),
        );
  }

  Future<void> addReservation(Reservation reservation) async {
    final data = reservation.toJson();
    // Convert DateTime back to Timestamp for Firestore
    data['dateTime'] = Timestamp.fromDate(reservation.dateTime);
    await FirebaseFirestore.instance
        .collection('reservations')
        .doc(reservation.id)
        .set(data);
  }

  Future<void> cancelReservation(String id) async {
    final docRef = FirebaseFirestore.instance
        .collection('reservations')
        .doc(id);
    final docSnap = await docRef.get();

    await docRef.update({'status': 'Cancelled'});

    if (docSnap.exists) {
      final data = docSnap.data()!;
      final tableNumber = data['tableNumber'];
      final dateTime = (data['dateTime'] as Timestamp).toDate();

      final waitlistedQuery = await FirebaseFirestore.instance
          .collection('reservations')
          .where('status', isEqualTo: 'Waitlisted')
          .where('tableNumber', isEqualTo: tableNumber)
          .get();

      for (var doc in waitlistedQuery.docs) {
        final wlDateTime = (doc.data()['dateTime'] as Timestamp).toDate();
        if (wlDateTime.difference(dateTime).abs().inMinutes < 60) {
          await doc.reference.update({'status': 'Confirmed'});
          break; // Promote the first overlapping waitlist and stop
        }
      }
    }
  }

  Future<void> deleteReservation(String id) async {
    await FirebaseFirestore.instance
        .collection('reservations')
        .doc(id)
        .delete();
  }

  Future<void> updateReservation(Reservation reservation) async {
    final data = reservation.toJson();
    data['dateTime'] = Timestamp.fromDate(reservation.dateTime);
    await FirebaseFirestore.instance
        .collection('reservations')
        .doc(reservation.id)
        .update(data);
  }
}

@Riverpod(keepAlive: true)
class Tables extends _$Tables {
  @override
  List<TableInfo> build() {
    return List.generate(
      10,
      (index) => TableInfo(
        tableNumber: index + 1,
        capacity: (index % 3 + 1) * 2, // 2, 4, 6 seater tables
      ),
    );
  }
}

@riverpod
bool isTableAvailable(
  IsTableAvailableRef ref, {
  required int tableNumber,
  required DateTime dateTime,
  String? excludeReservationId,
}) {
  final asyncReservations = ref.watch(reservationsProvider);
  final reservations = asyncReservations.valueOrNull ?? [];

  final hasOverlap = reservations.any(
    (r) =>
        r.id != excludeReservationId &&
        r.tableNumber == tableNumber &&
        r.status == 'Confirmed' &&
        r.dateTime.difference(dateTime).abs().inMinutes < 60,
  );

  return !hasOverlap;
}
