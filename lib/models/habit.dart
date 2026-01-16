class Habit {
  final String id;
  final String userId;
  final String name;
  final String description;
  final String? icon;
  final String color;
  final DateTime createdAt;
  final bool isActive;
  final int streakCount;
  final DateTime? lastCompletedDate;

  Habit({
    required this.id,
    required this.userId,
    required this.name,
    required this.description,
    this.icon,
    required this.color,
    required this.createdAt,
    this.isActive = true,
    this.streakCount = 0,
    this.lastCompletedDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'description': description,
      'icon': icon,
      'color': color,
      'createdAt': createdAt.toIso8601String(),
      'isActive': isActive ? 1 : 0,
      'streakCount': streakCount,
      'lastCompletedDate': lastCompletedDate?.toIso8601String(),
    };
  }

  factory Habit.fromJson(Map<String, dynamic> json) {
    return Habit(
      id: json['id'],
      userId: json['userId'],
      name: json['name'],
      description: json['description'],
      icon: json['icon'],
      color: json['color'],
      createdAt: DateTime.parse(json['createdAt']),
      isActive: json['isActive'] == 1,
      streakCount: json['streakCount'] ?? 0,
      lastCompletedDate: json['lastCompletedDate'] != null
          ? DateTime.parse(json['lastCompletedDate'])
          : null,
    );
  }

  Habit copyWith({
    String? id,
    String? userId,
    String? name,
    String? description,
    String? icon,
    String? color,
    DateTime? createdAt,
    bool? isActive,
    int? streakCount,
    DateTime? lastCompletedDate,
  }) {
    return Habit(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
      streakCount: streakCount ?? this.streakCount,
      lastCompletedDate: lastCompletedDate ?? this.lastCompletedDate,
    );
  }
}

