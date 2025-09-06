
class NetworkPrinter {
  final String id;
  final String name;
  final String ipAddress;
  final int port;
  final String model;
  final String protocol;
  final bool isReachable;
  final DateTime discoveredAt;

  NetworkPrinter({
    required this.id,
    required this.name,
    required this.ipAddress,
    this.port = 9100,
    required this.model,
    required this.protocol,
    this.isReachable = false,
    required this.discoveredAt,
  });

  NetworkPrinter copyWith({
    String? id,
    String? name,
    String? ipAddress,
    int? port,
    String? model,
    String? protocol,
    bool? isReachable,
    DateTime? discoveredAt,
  }) {
    return NetworkPrinter(
      id: id ?? this.id,
      name: name ?? this.name,
      ipAddress: ipAddress ?? this.ipAddress,
      port: port ?? this.port,
      model: model ?? this.model,
      protocol: protocol ?? this.protocol,
      isReachable: isReachable ?? this.isReachable,
      discoveredAt: discoveredAt ?? this.discoveredAt,
    );
  }

  factory NetworkPrinter.fromPlatformData(Map<dynamic, dynamic> data) {
    return NetworkPrinter(
      id: data['id'] ?? '',
      name: data['name'] ?? 'Unknown Printer',
      ipAddress: data['ipAddress'] ?? '',
      port: data['port'] ?? 9100,
      model: data['model'] ?? 'Unknown Model',
      protocol: data['protocol'] ?? 'Unknown',
      isReachable: data['isReachable'] ?? false,
      discoveredAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'ipAddress': ipAddress,
        'port': port,
        'model': model,
        'protocol': protocol,
        'isReachable': isReachable,
        'discoveredAt': discoveredAt.toIso8601String(),
      };

  factory NetworkPrinter.fromJson(Map<String, dynamic> json) => NetworkPrinter(
        id: json['id'],
        name: json['name'],
        ipAddress: json['ipAddress'],
        port: json['port'] ?? 9100,
        model: json['model'],
        protocol: json['protocol'],
        isReachable: json['isReachable'] ?? false,
        discoveredAt: DateTime.parse(json['discoveredAt']),
      );
}