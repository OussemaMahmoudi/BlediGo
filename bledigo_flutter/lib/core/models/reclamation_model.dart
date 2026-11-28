import 'user_model.dart';
import '../config/app_config.dart';

class UrgencyModel {
  final String level;
  final int confidence;
  final String reason;

  UrgencyModel({this.level = 'Low', this.confidence = 0, this.reason = ''});

  factory UrgencyModel.fromJson(Map<String, dynamic> json) {
    return UrgencyModel(
      level: json['level'] ?? 'Low',
      confidence: json['confidence'] ?? 0,
      reason: json['reason'] ?? '',
    );
  }
}

class CommentModel {
  final String id;
  final String text;
  final UserModel author;
  final DateTime createdAt;

  CommentModel({required this.id, required this.text, required this.author, required this.createdAt});

  factory CommentModel.fromJson(Map<String, dynamic> json) {
    return CommentModel(
      id: json['_id'] ?? json['id'] ?? '',
      text: json['text'] ?? '',
      author: UserModel.fromJson(json['author'] ?? {}),
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
    );
  }
}

class TimelineModel {
  final String status;
  final DateTime date;
  final String? note;

  TimelineModel({required this.status, required this.date, this.note});

  factory TimelineModel.fromJson(Map<String, dynamic> json) {
    return TimelineModel(
      status: json['status'] ?? '',
      date: json['date'] != null ? DateTime.parse(json['date']) : DateTime.now(),
      note: json['note'],
    );
  }
}

class ReclamationModel {
  final String id;
  final String title;
  final String description;
  final String category;
  final String status; // Pending, In Progress, Resolved, Rejected, Cancelled
  final UrgencyModel? urgency;
  final List<String> images;
  final UserModel? citizen;
  final UserModel? assignedAgent;
  final List<CommentModel> comments;
  final List<TimelineModel> timeline;
  final DateTime createdAt;
  final String address;

  ReclamationModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.status,
    this.urgency,
    required this.images,
    this.citizen,
    this.assignedAgent,
    required this.comments,
    required this.timeline,
    required this.createdAt,
    required this.address,
  });

  factory ReclamationModel.fromJson(Map<String, dynamic> json) {
    var rawImages = json['images'] as List? ?? [];
    List<String> parsedImages = rawImages.map((img) => AppConfig.getImageUrl(img.toString())).toList();

    var rawComments = json['comments'] as List? ?? [];
    var rawTimeline = json['timeline'] as List? ?? [];

    return ReclamationModel(
      id: json['_id'] ?? json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      status: json['status'] ?? 'Pending',
      urgency: json['urgency'] != null ? UrgencyModel.fromJson(json['urgency']) : null,
      images: parsedImages,
      citizen: json['citizen'] != null ? UserModel.fromJson(json['citizen']) : null,
      assignedAgent: json['assignedAgent'] != null ? UserModel.fromJson(json['assignedAgent']) : null,
      comments: rawComments.map((c) => CommentModel.fromJson(c)).toList(),
      timeline: rawTimeline.map((t) => TimelineModel.fromJson(t)).toList(),
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
      address: json['location']?['address'] ?? '',
    );
  }
}
