import 'dart:convert';

class NotificationsModel {
  final List<NotificationModel> notifications;
  final String? nextPageUrl;

  NotificationsModel({required this.notifications, required this.nextPageUrl});

  NotificationsModel copyWith({
    List<NotificationModel>? notifications,
    String? nextPageUrl,
  }) => NotificationsModel(
    notifications: notifications ?? this.notifications,
    nextPageUrl: nextPageUrl ?? this.nextPageUrl,
  );

  factory NotificationsModel.fromJson(String str) =>
      NotificationsModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory NotificationsModel.fromMap(Map<String, dynamic> json) =>
      NotificationsModel(
        notifications: List<NotificationModel>.from(
          json["data"].map((x) => NotificationModel.fromMap(x)),
        ),
        nextPageUrl: json["next_page_url"],
      );

  Map<String, dynamic> toMap() => {
    "data": List<dynamic>.from(notifications.map((x) => x.toMap())),
    "next_page_url": nextPageUrl,
  };
}

class NotificationModel {
  final int id;
  final int? userId;
  final String title;
  final String message;
  final bool isBroadcast;
  final int? campusAreaId;
  final bool isRead;
  final dynamic readAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String humanizedTime;

  NotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.isBroadcast,
    required this.campusAreaId,
    required this.isRead,
    required this.readAt,
    required this.createdAt,
    required this.updatedAt,
    required this.humanizedTime,
  });

  NotificationModel copyWith({
    int? id,
    int? userId,
    String? title,
    String? message,
    bool? isBroadcast,
    int? campusAreaId,
    bool? isRead,
    dynamic readAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? humanizedTime,
  }) => NotificationModel(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    title: title ?? this.title,
    message: message ?? this.message,
    isBroadcast: isBroadcast ?? this.isBroadcast,
    campusAreaId: campusAreaId ?? this.campusAreaId,
    isRead: isRead ?? this.isRead,
    readAt: readAt ?? this.readAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    humanizedTime: humanizedTime ?? this.humanizedTime,
  );

  factory NotificationModel.fromJson(String str) =>
      NotificationModel.fromMap(json.decode(str)['notification']);

  String toJson() => json.encode(toMap());

  factory NotificationModel.fromMap(Map<String, dynamic> json) =>
      NotificationModel(
        id: json["id"],
        userId: json["user_id"],
        title: json["title"],
        message: json["message"],
        isBroadcast: json["is_broadcast"],
        campusAreaId: json["campus_area_id"],
        isRead: json["is_read"],
        readAt: json["read_at"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        humanizedTime: json["humanized_time"],
      );

  Map<String, dynamic> toMap() => {
    "id": id,
    "user_id": userId,
    "title": title,
    "message": message,
    "is_broadcast": isBroadcast,
    "campus_area_id": campusAreaId,
    "is_read": isRead,
    "read_at": readAt,
    "created_at": createdAt.toIso8601String(),
    "updated_at": updatedAt.toIso8601String(),
    "humanized_time": humanizedTime,
  };
}
