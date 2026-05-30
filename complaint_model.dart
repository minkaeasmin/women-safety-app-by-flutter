// lib/models/complaint_model.dart
// Represents a complaint filed by a user

class ComplaintModel {
  final String id;
  final String userId;
  final String userName;
  final String type;        // e.g. "Physical Harassment"
  final String description;
  final String location;
  final String status;      // "Pending", "Under Review", "Resolved"
  final DateTime createdAt;
  final String? imageUrl;   // optional proof image

  ComplaintModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.type,
    required this.description,
    required this.location,
    this.status = 'Pending',
    required this.createdAt,
    this.imageUrl,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'type': type,
      'description': description,
      'location': location,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'imageUrl': imageUrl,
    };
  }

  // Create from Firestore document
  factory ComplaintModel.fromMap(Map<String, dynamic> map) {
    return ComplaintModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      type: map['type'] ?? '',
      description: map['description'] ?? '',
      location: map['location'] ?? '',
      status: map['status'] ?? 'Pending',
      createdAt: DateTime.parse(map['createdAt']),
      imageUrl: map['imageUrl'],
    );
  }
}
