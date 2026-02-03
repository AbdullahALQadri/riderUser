class Driver {
  final String id;
  final String itemTypeName;
  final double? latitude;
  final double? longitude;
  final String status;
  final String vehicleImage;
  final String timestamp;
  final String driverVehicleTypeId;
  final String? driverName;
  final String? driverNumber;
  final String? driverPhoneCountryCode;

  Driver({
    required this.id,
    required this.itemTypeName,
    required this.vehicleImage,
    this.latitude,
    this.longitude,
    required this.status,
    required this.timestamp,
    required this.driverVehicleTypeId,
    this.driverName,
    this.driverNumber,
    this.driverPhoneCountryCode,
  });

  factory Driver.fromMap(String id, Map<String, dynamic> data) {
    final location = data['location'] as Map<String, dynamic>? ?? {};
    return Driver(
      id: id,
      itemTypeName: data['itemTypeName']?.toString() ?? 'No vehicle type',
      vehicleImage: data['itemImage']?.toString() ?? '',
      latitude: _safeParseDouble(location['latitude']),
      longitude: _safeParseDouble(location['longitude']),
      status: data['driverStatus']?.toString() ?? 'inactive',
      timestamp:
          data['timestamp']?.toString() ?? DateTime.now().toIso8601String(),
      driverVehicleTypeId: data['itemTypeId']?.toString() ?? '0',
      driverName: data['driverName']?.toString(),
      driverNumber: data['driverNumber']?.toString(),
      driverPhoneCountryCode: data['phoneCountry']?.toString(),
    );
  }

  static double? _safeParseDouble(dynamic value) {
    if (value == null) return null;
    return double.tryParse(value.toString());
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'itemTypeName': itemTypeName,
      'latitude': latitude,
      'longitude': longitude,
      'status': status,
      'vehicleImage': vehicleImage,
      'timestamp': timestamp,
      'driverVehicleTypeId': driverVehicleTypeId,
      'driverName': driverName,
      'driverNumber': driverNumber,
      'phoneCountry': driverPhoneCountryCode,
    };
  }

  @override
  String toString() {
    return 'Driver{id: $id, type: $itemTypeName, lat: $latitude, lng: $longitude, '
        'status: $status, name: $driverName, number: $driverNumber}';
  }
}
