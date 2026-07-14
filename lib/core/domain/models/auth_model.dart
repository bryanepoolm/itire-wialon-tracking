class AuthModel {
  final String host;
  final String eid;
  final String au;

  AuthModel({required this.host, required this.eid, required this.au});

  factory AuthModel.fromJson(Map<String, dynamic> json) => AuthModel(
    host: json['host'],
    eid: json['eid'],
    au: json['au'],
  );

  Map<String, dynamic> toJson() => {
    'host': host,
    'eid': eid,
    'au': au,
  };
}