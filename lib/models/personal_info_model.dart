// lib/models/personal_info.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class PersonalInfo {
  final String? id;
  final String userId;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String street;
  final String city;
  final String state;
  final String zipCode;
  final String country;
  final String? profilePicture;
  final DateTime createdAt;
  final DateTime updatedAt;

  PersonalInfo({
    this.id,
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.street,
    required this.city,
    required this.state,
    required this.zipCode,
    required this.country,
    this.profilePicture,
    required this.createdAt,
    required this.updatedAt,
  });

  // Convert to Firebase document
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phone': phone,
      'street': street,
      'city': city,
      'state': state,
      'zipCode': zipCode,
      'country': country,
      'profilePicture': profilePicture,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  // Create from Firebase document
  factory PersonalInfo.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PersonalInfo(
      id: doc.id,
      userId: data['userId'] ?? '',
      firstName: data['firstName'] ?? '',
      lastName: data['lastName'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      street: data['street'] ?? '',
      city: data['city'] ?? '',
      state: data['state'] ?? '',
      zipCode: data['zipCode'] ?? '',
      country: data['country'] ?? '',
      profilePicture: data['profilePicture'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // Get full name
  String get fullName => '$firstName $lastName';

  // Get full address
  String get fullAddress {
    final parts = [street, city, state, zipCode, country]
        .where((part) => part.isNotEmpty)
        .toList();
    return parts.join(', ');
  }

  // Get initials for avatar
  String get initials {
    String firstInitial = firstName.isNotEmpty ? firstName[0].toUpperCase() : '';
    String lastInitial = lastName.isNotEmpty ? lastName[0].toUpperCase() : '';
    return '$firstInitial$lastInitial';
  }

  // Copy with method for updates
  PersonalInfo copyWith({
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    String? street,
    String? city,
    String? state,
    String? zipCode,
    String? country,
    String? profilePicture,
  }) {
    return PersonalInfo(
      id: id,
      userId: userId,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      street: street ?? this.street,
      city: city ?? this.city,
      state: state ?? this.state,
      zipCode: zipCode ?? this.zipCode,
      country: country ?? this.country,
      profilePicture: profilePicture ?? this.profilePicture,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }

  // Create empty personal info
  factory PersonalInfo.empty(String userId) {
    return PersonalInfo(
      userId: userId,
      firstName: '',
      lastName: '',
      email: '',
      phone: '',
      street: '',
      city: '',
      state: '',
      zipCode: '',
      country: '',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }
}