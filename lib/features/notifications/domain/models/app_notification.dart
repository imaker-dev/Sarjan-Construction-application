import 'package:equatable/equatable.dart';

class AppNotification extends Equatable {
  final String id;
  final String? companyId;
  final String? recipientPrincipalId;
  final String eventType;
  final String title;
  final String? body;
  final String? resourceType;
  final String? resourceId;
  final String? eventKey;
  final DateTime? readAt;
  final DateTime? publishedAt;
  final DateTime? createdAt;
  final int version;

  const AppNotification({
    required this.id,
    this.companyId,
    this.recipientPrincipalId,
    required this.eventType,
    required this.title,
    this.body,
    this.resourceType,
    this.resourceId,
    this.eventKey,
    this.readAt,
    this.publishedAt,
    this.createdAt,
    this.version = 0,
  });

  bool get isUnread => readAt == null;

  factory AppNotification.fromInboxJson(Map<String, dynamic> json) {
    return AppNotification(
      id: (json['id'] ?? json['notificationId'] ?? '').toString(),
      companyId: json['companyId']?.toString(),
      recipientPrincipalId: json['recipientPrincipalId']?.toString(),
      eventType: (json['eventType'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      body: json['body']?.toString(),
      resourceType: json['resourceType']?.toString(),
      resourceId: json['resourceId']?.toString(),
      eventKey: json['eventKey']?.toString(),
      readAt: json['readAt'] != null
          ? DateTime.tryParse(json['readAt'].toString())
          : null,
      publishedAt: json['publishedAt'] != null
          ? DateTime.tryParse(json['publishedAt'].toString())
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      version: (json['version'] as num?)?.toInt() ?? 0,
    );
  }

  factory AppNotification.fromSocketJson(Map<String, dynamic> json) {
    return AppNotification(
      id: (json['notificationId'] ?? json['id'] ?? '').toString(),
      eventType: (json['eventType'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      body: json['body']?.toString(),
      resourceType: json['resourceType']?.toString(),
      resourceId: json['resourceId']?.toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : DateTime.now(),
    );
  }

  AppNotification copyWith({
    DateTime? readAt,
    int? version,
  }) {
    return AppNotification(
      id: id,
      companyId: companyId,
      recipientPrincipalId: recipientPrincipalId,
      eventType: eventType,
      title: title,
      body: body,
      resourceType: resourceType,
      resourceId: resourceId,
      eventKey: eventKey,
      readAt: readAt ?? this.readAt,
      publishedAt: publishedAt,
      createdAt: createdAt,
      version: version ?? this.version,
    );
  }

  @override
  List<Object?> get props => [
        id,
        companyId,
        recipientPrincipalId,
        eventType,
        title,
        body,
        resourceType,
        resourceId,
        eventKey,
        readAt,
        publishedAt,
        createdAt,
        version,
      ];
}
