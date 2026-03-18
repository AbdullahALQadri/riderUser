class NotificationListModel {
  int? status;
  String? message;
  NotificationListData? data;
  String? error;

  NotificationListModel({this.status, this.message, this.data, this.error});

  NotificationListModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    data = json['data'] != null
        ? NotificationListData.fromJson(json['data'])
        : null;
    error = json['error'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    data['error'] = error;
    return data;
  }
}

class NotificationListData {
  List<NotificationItem>? notifications;
  int? offset;
  int? limit;
  int? unreadCount;

  NotificationListData({
    this.notifications,
    this.offset,
    this.limit,
    this.unreadCount,
  });

  NotificationListData.fromJson(Map<String, dynamic> json) {
    if (json['notifications'] != null) {
      notifications = <NotificationItem>[];
      json['notifications'].forEach((v) {
        notifications!.add(NotificationItem.fromJson(v));
      });
    }
    offset = json['offset'];
    limit = json['limit'];
    unreadCount = json['unreadCount'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (notifications != null) {
      data['notifications'] = notifications!.map((v) => v.toJson()).toList();
    }
    data['offset'] = offset;
    data['limit'] = limit;
    data['unreadCount'] = unreadCount;
    return data;
  }
}

class NotificationItem {
  String? id;
  String? title;
  String? message;
  String? type;
  String? createdAt;
  bool? isRead;
  Map<String, dynamic>? additionalData;

  NotificationItem({
    this.id,
    this.title,
    this.message,
    this.type,
    this.createdAt,
    this.isRead,
    this.additionalData,
  });

  NotificationItem.fromJson(Map<String, dynamic> json) {
    id = json['id']?.toString();
    title = json['title'];
    message = json['message'];
    type = json['type'];
    createdAt = json['createdAt'];
    isRead = json['isRead'];
    additionalData = json['additionalData'] != null
        ? Map<String, dynamic>.from(json['additionalData'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['message'] = message;
    data['type'] = type;
    data['createdAt'] = createdAt;
    data['isRead'] = isRead;
    data['additionalData'] = additionalData;
    return data;
  }
}
