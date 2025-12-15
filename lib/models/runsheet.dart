enum ValidationStatus { pending, validated, failed }

class Coli {
  final String id;
  final String qrCode;
  final String description;
  ValidationStatus status;
  final DateTime createdAt;

  Coli({
    required this.id,
    required this.qrCode,
    required this.description,
    this.status = ValidationStatus.pending,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'qrCode': qrCode,
        'description': description,
        'status': status.toString(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory Coli.fromJson(Map<String, dynamic> json) {
    return Coli(
      id: json['id'] as String,
      qrCode: json['qrCode'] as String,
      description: json['description'] as String,
      status: ValidationStatus.values.firstWhere(
        (e) => e.toString() == json['status'],
        orElse: () => ValidationStatus.pending,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}

class Runsheet {
  final String id;
  final String driverId;
  final DateTime date;
  final List<Coli> items;
  final DateTime createdAt;

  Runsheet({
    required this.id,
    required this.driverId,
    required this.date,
    required this.items,
    required this.createdAt,
  });

  int get totalItems => items.length;

  int get validatedItems => items.where((e) => e.status == ValidationStatus.validated).length;

  int get failedItems => items.where((e) => e.status == ValidationStatus.failed).length;

  int get pendingItems => items.where((e) => e.status == ValidationStatus.pending).length;

  double get completionPercentage {
    if (totalItems == 0) return 0;
    return (validatedItems / totalItems) * 100;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'driverId': driverId,
        'date': date.toIso8601String(),
        'items': items.map((e) => e.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory Runsheet.fromJson(Map<String, dynamic> json) {
    return Runsheet(
      id: json['id'] as String,
      driverId: json['driverId'] as String,
      date: DateTime.parse(json['date'] as String),
      items: (json['items'] as List<dynamic>)
          .map((e) => Coli.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Runsheet copyWith({
    String? id,
    String? driverId,
    DateTime? date,
    List<Coli>? items,
    DateTime? createdAt,
  }) {
    return Runsheet(
      id: id ?? this.id,
      driverId: driverId ?? this.driverId,
      date: date ?? this.date,
      items: items ?? this.items,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
