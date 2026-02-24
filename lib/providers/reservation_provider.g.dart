// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reservation_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$isTableAvailableHash() => r'a22478a2b6f69b5c4607e7c1dd72f52248ad5e45';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// See also [isTableAvailable].
@ProviderFor(isTableAvailable)
const isTableAvailableProvider = IsTableAvailableFamily();

/// See also [isTableAvailable].
class IsTableAvailableFamily extends Family<bool> {
  /// See also [isTableAvailable].
  const IsTableAvailableFamily();

  /// See also [isTableAvailable].
  IsTableAvailableProvider call({
    required int tableNumber,
    required DateTime dateTime,
    String? excludeReservationId,
  }) {
    return IsTableAvailableProvider(
      tableNumber: tableNumber,
      dateTime: dateTime,
      excludeReservationId: excludeReservationId,
    );
  }

  @override
  IsTableAvailableProvider getProviderOverride(
    covariant IsTableAvailableProvider provider,
  ) {
    return call(
      tableNumber: provider.tableNumber,
      dateTime: provider.dateTime,
      excludeReservationId: provider.excludeReservationId,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'isTableAvailableProvider';
}

/// See also [isTableAvailable].
class IsTableAvailableProvider extends AutoDisposeProvider<bool> {
  /// See also [isTableAvailable].
  IsTableAvailableProvider({
    required int tableNumber,
    required DateTime dateTime,
    String? excludeReservationId,
  }) : this._internal(
         (ref) => isTableAvailable(
           ref as IsTableAvailableRef,
           tableNumber: tableNumber,
           dateTime: dateTime,
           excludeReservationId: excludeReservationId,
         ),
         from: isTableAvailableProvider,
         name: r'isTableAvailableProvider',
         debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
             ? null
             : _$isTableAvailableHash,
         dependencies: IsTableAvailableFamily._dependencies,
         allTransitiveDependencies:
             IsTableAvailableFamily._allTransitiveDependencies,
         tableNumber: tableNumber,
         dateTime: dateTime,
         excludeReservationId: excludeReservationId,
       );

  IsTableAvailableProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.tableNumber,
    required this.dateTime,
    required this.excludeReservationId,
  }) : super.internal();

  final int tableNumber;
  final DateTime dateTime;
  final String? excludeReservationId;

  @override
  Override overrideWith(bool Function(IsTableAvailableRef provider) create) {
    return ProviderOverride(
      origin: this,
      override: IsTableAvailableProvider._internal(
        (ref) => create(ref as IsTableAvailableRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        tableNumber: tableNumber,
        dateTime: dateTime,
        excludeReservationId: excludeReservationId,
      ),
    );
  }

  @override
  AutoDisposeProviderElement<bool> createElement() {
    return _IsTableAvailableProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is IsTableAvailableProvider &&
        other.tableNumber == tableNumber &&
        other.dateTime == dateTime &&
        other.excludeReservationId == excludeReservationId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, tableNumber.hashCode);
    hash = _SystemHash.combine(hash, dateTime.hashCode);
    hash = _SystemHash.combine(hash, excludeReservationId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin IsTableAvailableRef on AutoDisposeProviderRef<bool> {
  /// The parameter `tableNumber` of this provider.
  int get tableNumber;

  /// The parameter `dateTime` of this provider.
  DateTime get dateTime;

  /// The parameter `excludeReservationId` of this provider.
  String? get excludeReservationId;
}

class _IsTableAvailableProviderElement extends AutoDisposeProviderElement<bool>
    with IsTableAvailableRef {
  _IsTableAvailableProviderElement(super.provider);

  @override
  int get tableNumber => (origin as IsTableAvailableProvider).tableNumber;
  @override
  DateTime get dateTime => (origin as IsTableAvailableProvider).dateTime;
  @override
  String? get excludeReservationId =>
      (origin as IsTableAvailableProvider).excludeReservationId;
}

String _$reservationsHash() => r'aa986ec1600709f2766719b009320976053f7324';

/// See also [Reservations].
@ProviderFor(Reservations)
final reservationsProvider =
    StreamNotifierProvider<Reservations, List<Reservation>>.internal(
      Reservations.new,
      name: r'reservationsProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$reservationsHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$Reservations = StreamNotifier<List<Reservation>>;
String _$tablesHash() => r'2cc0203ac35101ce1ad74146b7af4af3d4655d4f';

/// See also [Tables].
@ProviderFor(Tables)
final tablesProvider = NotifierProvider<Tables, List<TableInfo>>.internal(
  Tables.new,
  name: r'tablesProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$tablesHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$Tables = Notifier<List<TableInfo>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
