class CommitteeMember {
  final int id;
  final int adminId;
  final String name;
  final String phone;
  final String postName;
  final int sortOrder;
  final String? imagePath;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? password;
  final String? state;
  final String? image;
  final String? groupState;

  CommitteeMember({
    required this.id,
    required this.adminId,
    required this.name,
    required this.phone,
    required this.postName,
    required this.sortOrder,
    this.imagePath,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.password,
    this.state,
    this.image,
    this.groupState,
  });

  CommitteeMember copyWith({
    int? id,
    int? adminId,
    String? name,
    String? phone,
    String? postName,
    int? sortOrder,
    String? imagePath,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? password,
    String? state,
    String? image,
    String? groupState,
  }) {
    return CommitteeMember(
      id: id ?? this.id,
      adminId: adminId ?? this.adminId,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      postName: postName ?? this.postName,
      sortOrder: sortOrder ?? this.sortOrder,
      imagePath: imagePath ?? this.imagePath,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      password: password ?? this.password,
      state: state ?? this.state,
      image: image ?? this.image,
      groupState: groupState ?? this.groupState,
    );
  }

  factory CommitteeMember.fromJson(Map<String, dynamic> json) {
    return CommitteeMember(
      id: json['id'] ?? 0,
      adminId: json['admin_id'] ?? 0,
      name: json['name'] ?? '',
      phone: json['phone']?.toString() ?? '',
      postName: json['post_name'] ?? '',
      sortOrder: json['sort_order'] ?? 0,
      imagePath: json['image_path'],
      status: json['status'] ?? '',
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      password: json['password'],
      state: json['state'],
      image: json['image'],
      groupState: json['group_state'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'admin_id': adminId,
      'name': name,
      'phone': phone,
      'post_name': postName,
      'sort_order': sortOrder,
      'image_path': imagePath,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'password': password,
      'state': state,
      'image': image,
      'group_state': groupState,
    };
  }
}
