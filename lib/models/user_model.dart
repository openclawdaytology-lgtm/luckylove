class UserModel {
  final String birthDate; // yyyy-MM-dd
  final String birthTime; // HH:mm
  final String gender;    // male/female

  UserModel({
    required this.birthDate,
    required this.birthTime,
    required this.gender,
  });

  Map<String, dynamic> toJson() => {
    'birthDate': birthDate,
    'birthTime': birthTime,
    'gender': gender,
  };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    birthDate: json['birthDate'],
    birthTime: json['birthTime'],
    gender: json['gender'],
  );
}
