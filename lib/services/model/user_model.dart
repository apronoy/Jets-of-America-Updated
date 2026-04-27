class UserModel {
  final String uid;
  final String name;
  final String email;
  final String photo;
  final String phone;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.photo,
    required this.phone,
  });

  factory UserModel.fromMap(String uid, Map<String, dynamic> data) {
    return UserModel(
      uid: uid,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      photo: data['photo'] ?? '',
      phone: data['phone'] ?? '',
    );
  }
  
}
