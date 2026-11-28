import '../config/app_config.dart';

class ServiceStats {
  final double avgRating;
  final int ratingCount;
  final int totalDemands;

  ServiceStats({this.avgRating = 0.0, this.ratingCount = 0, this.totalDemands = 0});

  factory ServiceStats.fromJson(Map<String, dynamic> json) {
    return ServiceStats(
      avgRating: (json['avgRating'] ?? 0).toDouble(),
      ratingCount: json['ratingCount'] ?? 0,
      totalDemands: json['totalDemands'] ?? 0,
    );
  }
}

class ServiceModel {
  final String id;
  final String name;
  final String description;
  final String category;
  final String mode; // En ligne, Présentiel, Hybride
  final bool isActive;
  final List<String> requiredDocuments;
  final int processingDays;
  final ServiceStats stats;
  final String qrCodeUrl;
  final String address;
  final double? lat;
  final double? lng;

  ServiceModel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.mode,
    required this.isActive,
    required this.requiredDocuments,
    required this.processingDays,
    required this.stats,
    required this.qrCodeUrl,
    required this.address,
    this.lat,
    this.lng,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    var rawDocs = json['requiredDocuments'] as List? ?? [];
    
    return ServiceModel(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      mode: json['mode'] ?? 'En ligne',
      isActive: json['isActive'] ?? true,
      requiredDocuments: rawDocs.map((d) => d.toString()).toList(),
      processingDays: json['processingDays'] ?? 1,
      stats: json['stats'] != null ? ServiceStats.fromJson(json['stats']) : ServiceStats(),
      qrCodeUrl: json['qrCode']?['url'] != null ? AppConfig.getImageUrl(json['qrCode']['url']) : '',
      address: json['location']?['address'] ?? '',
      lat: json['location']?['coordinates']?[1]?.toDouble(),
      lng: json['location']?['coordinates']?[0]?.toDouble(),
    );
  }
}
