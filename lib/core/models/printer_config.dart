
class PrinterConfig {
  final String id;
  final String name;
  final String ipAddress;
  final int port;
  final String model;
  final bool isEnabled;
  final DateTime createdAt;
  final DateTime? lastUsed;

  PrinterConfig({
    required this.id,
    required this.name,
    required this.ipAddress,
    this.port = 9100, // Default printer port
    required this.model,
    this.isEnabled = true,
    required this.createdAt,
    this.lastUsed,
  });

  PrinterConfig copyWith({
    String? id,
    String? name,
    String? ipAddress,
    int? port,
    String? model,
    bool? isEnabled,
    DateTime? createdAt,
    DateTime? lastUsed,
  }) {
    return PrinterConfig(
      id: id ?? this.id,
      name: name ?? this.name,
      ipAddress: ipAddress ?? this.ipAddress,
      port: port ?? this.port,
      model: model ?? this.model,
      isEnabled: isEnabled ?? this.isEnabled,
      createdAt: createdAt ?? this.createdAt,
      lastUsed: lastUsed ?? this.lastUsed,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'ipAddress': ipAddress,
        'port': port,
        'model': model,
        'isEnabled': isEnabled,
        'createdAt': createdAt.toIso8601String(),
        'lastUsed': lastUsed?.toIso8601String(),
      };

  factory PrinterConfig.fromJson(Map<String, dynamic> json) => PrinterConfig(
        id: json['id'],
        name: json['name'],
        ipAddress: json['ipAddress'],
        port: json['port'] ?? 9100,
        model: json['model'],
        isEnabled: json['isEnabled'] ?? true,
        createdAt: DateTime.parse(json['createdAt']),
        lastUsed: json['lastUsed'] != null
            ? DateTime.parse(json['lastUsed'])
            : null,
      );
}