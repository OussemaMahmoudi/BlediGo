class NotificationModel {
  final String id;
  final String type;
  final String title;
  final String message;
  final bool isRead;
  final DateTime createdAt;
  final String? ref;

  NotificationModel({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.isRead,
    required this.createdAt,
    this.ref,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['_id'] ?? json['id'] ?? '',
      type: json['type'] ?? '',
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      isRead: json['isRead'] ?? false,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
      ref: json['ref'],
    );
  }
}

class DemandModel {
  final String id;
  final String serviceId;
  final String serviceName;
  final String status; // Pending, Accepted, Rejected, Cancelled
  final DateTime createdAt;
  final String? notes;

  DemandModel({
    required this.id,
    required this.serviceId,
    required this.serviceName,
    required this.status,
    required this.createdAt,
    this.notes,
  });

  factory DemandModel.fromJson(Map<String, dynamic> json) {
    return DemandModel(
      id: json['_id'] ?? json['id'] ?? '',
      serviceId: json['service']?['_id'] ?? json['service'] ?? '',
      serviceName: json['service']?['name'] ?? 'Service',
      status: json['status'] ?? 'Pending',
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
      notes: json['notes'],
    );
  }
}
