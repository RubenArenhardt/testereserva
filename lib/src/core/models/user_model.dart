import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String gender;
  final DateTime birthDate;
  final String city;
  final List<String> practicedSports;
  final Map<String, dynamic> invites;
  final Map<String, dynamic> groupInvites;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.gender,
    required this.birthDate,
    required this.city,
    required this.practicedSports,
    this.invites = const {},
    this.groupInvites = const {},
  });

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? gender,
    DateTime? birthDate,
    String? city,
    List<String>? practicedSports,
    Map<String, dynamic>? invites,
    Map<String, dynamic>? groupInvites,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      gender: gender ?? this.gender,
      birthDate: birthDate ?? this.birthDate,
      city: city ?? this.city,
      practicedSports: practicedSports ?? this.practicedSports,
      invites: invites ?? this.invites,
      groupInvites: groupInvites ?? this.groupInvites,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'gender': gender,
      'birthDate': Timestamp.fromDate(birthDate),
      'city': city,
      'practicedSports': practicedSports,
      'invites': invites,
      'groupInvites': groupInvites,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map, {required String id}) {
    final ts = map['birthDate'];
    final DateTime bd = ts is Timestamp
        ? ts.toDate()
        : DateTime.parse(ts.toString());
    return UserModel(
      id: id,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      gender: map['gender'] ?? 'other',
      birthDate: bd,
      city: map['city'] ?? '',
      practicedSports: List<String>.from(map['practicedSports'] ?? const []),
      invites: map['invites'] as Map<String, dynamic>? ?? const {},
      groupInvites: map['groupInvites'] as Map<String, dynamic>? ?? const {},
    );
  }
}
