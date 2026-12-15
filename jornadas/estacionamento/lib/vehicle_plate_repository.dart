import 'package:flutter/services.dart';

abstract interface class VehiclePlateRepository {
  /// Returns the registered plate, or null when the user has no plate.
  Future<String?> findByUserId(String userId);

  /// Creates or replaces the user's plate and completes after persistence.
  Future<void> save(String userId, String plate);
}

class PosVehiclePlateRepository implements VehiclePlateRepository {
  const PosVehiclePlateRepository();

  static const _channel = MethodChannel('com.treeal.parking/vehicle_plates');

  @override
  Future<String?> findByUserId(String userId) =>
      _channel.invokeMethod<String>('find', {'userId': userId});

  @override
  Future<void> save(String userId, String plate) =>
      _channel.invokeMethod<void>('save', {'userId': userId, 'plate': plate});

  Future<({String name, String plate})?> findProfile(String userId) async {
    final profile = await _channel.invokeMapMethod<String, String>(
      'findProfile',
      {'userId': userId},
    );
    final plate = profile?['plate'];
    if (plate == null) return null;
    return (name: profile?['name'] ?? '', plate: plate);
  }

  Future<void> saveProfile(String userId, String name, String plate) =>
      _channel.invokeMethod<void>('saveProfile', {
        'userId': userId,
        'name': name,
        'plate': plate,
      });
}

String? normalizePlate(String value) {
  final plate = value.trim().toUpperCase();
  final previousFormat = RegExp(r'^[A-Z]{3}-?[0-9]{4}$');
  final mercosurFormat = RegExp(r'^[A-Z]{3}[0-9][A-Z][0-9]{2}$');
  if (previousFormat.hasMatch(plate)) {
    return plate.replaceFirst('-', '');
  }
  return mercosurFormat.hasMatch(plate) ? plate : null;
}
