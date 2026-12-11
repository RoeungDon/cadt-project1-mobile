import 'json.dart';

class UserModel {
  final int id;
  final String name;
  final String role;
  final String? roomNumber;

  const UserModel({
    required this.id,
    required this.name,
    required this.role,
    this.roomNumber,
  });

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
    id: asInt(j['id']),
    name: asStr(j['name']) ?? '',
    role: asStr(j['role']) ?? '',
    roomNumber: asStr(j['room_number']),
  );

  bool get isTenant => role == 'tenant';
}
