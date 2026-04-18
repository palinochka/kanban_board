class TaskModel {
  final int indicatorToMoId;
  final String name;
  int parentId;
  int order;

  TaskModel({
    required this.indicatorToMoId,
    required this.parentId,
    required this.name,
    required this.order,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      indicatorToMoId: _parseInt(json['indicator_to_mo_id']),
      parentId: json['parent_id'] != null ? _parseInt(json['parent_id']) : 0,
      name: json['name']?.toString() ?? 'Без названия',
      order: _parseInt(json['order']),
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  Map<String, dynamic> toJson() {
    return {
      'indicator_to_mo_id': indicatorToMoId,
      'parent_id': parentId,
      'name': name,
      'order': order,
    };
  }

  TaskModel copyWith({
    int? indicatorToMoId,
    int? parentId,
    String? name,
    int? order,
  }) {
    return TaskModel(
      indicatorToMoId: indicatorToMoId ?? this.indicatorToMoId,
      parentId: parentId ?? this.parentId,
      name: name ?? this.name,
      order: order ?? this.order,
    );
  }

  @override
  bool operator ==(Object other) {
    if (other is TaskModel) {
      return other.parentId == parentId &&
          other.indicatorToMoId == indicatorToMoId &&
          other.name == name &&
          other.order == order;
    }
    return super == other;
  }

  @override
  int get hashCode => Object.hash(parentId, order, name, indicatorToMoId);
}
