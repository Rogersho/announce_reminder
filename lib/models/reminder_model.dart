enum ReminderCategory { cat, quiz, test, assignment, announcement }

class CommentModel {
  final String id;
  final String text;
  final DateTime timestamp;
  final String userName;

  CommentModel({
    required this.id,
    required this.text,
    required this.timestamp,
    required this.userName,
  });

  factory CommentModel.fromJson(Map<String, dynamic> json, String id) {
    return CommentModel(
      id: id,
      text: json['text'] ?? '',
      timestamp: DateTime.parse(
        json['timestamp'] ?? DateTime.now().toIso8601String(),
      ),
      userName: json['user_name'] ?? 'Student',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'timestamp': timestamp.toIso8601String(),
      'user_name': userName,
    };
  }
}

class ReminderModel {
  final String id;
  final String title;
  final String description;
  final ReminderCategory category;
  final DateTime dateTime;
  final String createdBy;
  final String? createdByEmail;
  final String? createdByClass;
  final String? targetClassName;
  final bool isDone;
  final List<CommentModel> comments;
  final Map<String, int> reactions;
  final bool allowComments;
  final bool allowReactions;

  ReminderModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.dateTime,
    required this.createdBy,
    this.createdByEmail,
    this.createdByClass,
    this.targetClassName,
    this.isDone = false,
    this.comments = const [],
    this.reactions = const {},
    this.allowComments = true,
    this.allowReactions = true,
  });

  factory ReminderModel.fromJson(Map<String, dynamic> json, String id) {
    return ReminderModel(
      id: id,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      category: _parseCategory(json['category']),
      dateTime: DateTime.parse(
        json['date_time'] ?? DateTime.now().toIso8601String(),
      ),
      createdBy: json['created_by'] ?? '',
      createdByEmail: json['created_by_email'],
      createdByClass: json['created_by_class'],
      targetClassName: json['target_class'],
      isDone: false,
      comments:
          (json['comments'] as Map<String, dynamic>?)?.entries
              .map(
                (e) => CommentModel.fromJson(
                  Map<String, dynamic>.from(e.value),
                  e.key,
                ),
              )
              .toList() ??
          [],
      reactions: Map<String, int>.from(json['reactions'] ?? {}),
      allowComments: json['allow_comments'] ?? true,
      allowReactions: json['allow_reactions'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'category': category.name,
      'date_time': dateTime.toIso8601String(),
      'created_by': createdBy,
      'created_by_email': createdByEmail,
      'created_by_class': createdByClass,
      'target_class': targetClassName,
      'reactions': reactions,
      'allow_comments': allowComments,
      'allow_reactions': allowReactions,
    };
  }

  static ReminderCategory _parseCategory(String? category) {
    switch (category?.toLowerCase()) {
      case 'cat':
        return ReminderCategory.cat;
      case 'quiz':
        return ReminderCategory.quiz;
      case 'test':
        return ReminderCategory.test;
      case 'assignment':
        return ReminderCategory.assignment;
      case 'announcement':
        return ReminderCategory.announcement;
      default:
        return ReminderCategory.assignment;
    }
  }

  ReminderModel copyWith({
    String? title,
    String? description,
    ReminderCategory? category,
    DateTime? dateTime,
    bool? isDone,
    List<CommentModel>? comments,
    Map<String, int>? reactions,
    bool? allowComments,
    bool? allowReactions,
  }) {
    return ReminderModel(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      dateTime: dateTime ?? this.dateTime,
      createdBy: createdBy,
      createdByEmail: createdByEmail,
      createdByClass: createdByClass,
      targetClassName: targetClassName,
      isDone: isDone ?? this.isDone,
      comments: comments ?? this.comments,
      reactions: reactions ?? this.reactions,
      allowComments: allowComments ?? this.allowComments,
      allowReactions: allowReactions ?? this.allowReactions,
    );
  }
}

class UserModel {
  final String uid;
  final String email;
  final String role;
  final String? className;
  final String status;

  UserModel({
    required this.uid,
    required this.email,
    required this.role,
    this.className,
    this.status = 'approved',
  });

  factory UserModel.fromJson(Map<String, dynamic> json, String uid) {
    return UserModel(
      uid: uid,
      email: json['email'] ?? '',
      role: json['role'] ?? 'student',
      className: json['class_name'],
      status: json['status'] ?? 'approved',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'role': role,
      'class_name': className,
      'status': status,
    };
  }

  UserModel copyWith({
    String? uid,
    String? email,
    String? role,
    String? className,
    String? status,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      role: role ?? this.role,
      className: className ?? this.className,
      status: status ?? this.status,
    );
  }

  bool get isChief => role == 'chief';
  bool get isAdmin => role == 'admin';
  bool get isApproved => status == 'approved';
  bool get isPending => status == 'pending';
  bool get isSuspended => status == 'suspended';
}
