class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String role;
  final String? address;
  final String? bio;
  final String? ssn;
  final String? avatar;
  final bool isVerified;
  final bool isEmailVerified;
  final String identityStatus;
  final double rating;
  final List<String> categories;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.address,
    this.bio,
    this.ssn,
    this.avatar,
    this.isVerified = false,
    this.isEmailVerified = false,
    this.identityStatus = 'unverified',
    this.rating = 0.0,
    this.categories = const [],
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    String parsedName = '';
    if (json['name'] != null) {
      if (json['name'] is Map) {
        final Map<String, dynamic> nameMap = Map<String, dynamic>.from(json['name']);
        parsedName = "${nameMap['first'] ?? ''} ${nameMap['last'] ?? ''}".trim();
      } else {
        parsedName = json['name'].toString();
      }
    }

    return UserModel(
      id: json['_id'] ?? json['id'] ?? '',
      name: parsedName,
      email: json['email'] ?? '',
      phone: json['phoneNumber'] ?? json['phone'] ?? '',
      role: json['role'] ?? 'User',
      address: json['address'] is Map 
          ? "${json['address']['government'] ?? ''} ${json['address']['city'] ?? ''} ${json['address']['street'] ?? ''}".trim()
          : json['address']?.toString(),
      bio: json['bio'],
      ssn: json['ssn'],
      avatar: json['profileImage'] ?? json['avatar'],
      isVerified: json['isVerified'] == true || (json['identityVerification']?['status'] == 'verified'),
      isEmailVerified: json['verifiedAt'] != null || json['isEmailVerified'] == true,
      identityStatus: json['identityVerification']?['status'] ?? 'unverified',
      rating: (json['rating'] ?? 0).toDouble(),
      categories: List<String>.from(json['categories'] ?? []),
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'phone': phone,
        'role': role,
        'address': address,
        'bio': bio,
      };

  String get initials {
    final parts = name.split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : 'FP';
  }

  UserModel copyWith({
    String? name,
    String? email,
    String? phone,
    String? address,
    String? bio,
    bool? isVerified,
    List<String>? categories,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role,
      address: address ?? this.address,
      bio: bio ?? this.bio,
      ssn: ssn,
      avatar: avatar,
      isVerified: isVerified ?? this.isVerified,
      rating: rating,
      categories: categories ?? this.categories,
    );
  }
}
