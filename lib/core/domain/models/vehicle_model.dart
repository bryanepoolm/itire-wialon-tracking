class VehicleModel {
  final int id;
  final String name;
  final VehiclePosition? position;
  final double? mileage;
  final double? engineHours;

  VehicleModel({
    required this.id,
    required this.name,
    this.position,
    this.mileage,
    this.engineHours,
  });

  factory VehicleModel.fromJson(Map<String, dynamic> json) {
    return VehicleModel(
      id: json['id'] as int,
      name: json['nm'] as String? ?? 'Sin nombre',
      position: json['pos'] != null
          ? VehiclePosition.fromJson(json['pos'] as Map<String, dynamic>)
          : null,
      mileage:
          (json['cnm_km'] as num?)?.toDouble() ??
          (json['cnm'] as num?)?.toDouble(),
      engineHours: (json['cneh'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nm': name,
      'pos': position?.toJson(),
      'cnm_km': mileage,
      'cneh': engineHours,
    };
  }
}

class VehiclePosition {
  final int? time;

  VehiclePosition({this.time});

  factory VehiclePosition.fromJson(Map<String, dynamic> json) {
    return VehiclePosition(time: json['t'] as int?);
  }

  Map<String, dynamic> toJson() {
    return {'t': time};
  }

  DateTime? get dateTime =>
      time != null ? DateTime.fromMillisecondsSinceEpoch(time! * 1000) : null;
}
