enum AddressType {
  home,
  work,
  other,
}

class Address {
  final String id;
  final String userId;
  final String title;
  final String fullAddress;
  final String landmark;
  final double latitude;
  final double longitude;
  final AddressType type;
  final bool isDefault;

  Address({
    required this.id,
    required this.userId,
    required this.title,
    required this.fullAddress,
    required this.landmark,
    required this.latitude,
    required this.longitude,
    required this.type,
    required this.isDefault,
  });

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      id: json['id'],
      userId: json['userId'],
      title: json['title'],
      fullAddress: json['fullAddress'],
      landmark: json['landmark'],
      latitude: json['latitude'].toDouble(),
      longitude: json['longitude'].toDouble(),
      type: AddressType.values.byName(json['type']),
      isDefault: json['isDefault'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'fullAddress': fullAddress,
      'landmark': landmark,
      'latitude': latitude,
      'longitude': longitude,
      'type': type.name,
      'isDefault': isDefault,
    };
  }

  Address copyWith({
    String? id,
    String? userId,
    String? title,
    String? fullAddress,
    String? landmark,
    double? latitude,
    double? longitude,
    AddressType? type,
    bool? isDefault,
  }) {
    return Address(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      fullAddress: fullAddress ?? this.fullAddress,
      landmark: landmark ?? this.landmark,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      type: type ?? this.type,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}
