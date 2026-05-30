// lib/models/user_model.dart
// Represents a user in our app

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final List<String> trustedContacts; // phone numbers of trusted people

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    this.trustedContacts = const [],
  });

  // Convert UserModel to a Map so we can save it to Firestore
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'trustedContacts': trustedContacts,
    };
  }

  // Create a UserModel from a Firestore document
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      trustedContacts: List<String>.from(map['trustedContacts'] ?? []),
    );
  }
}
