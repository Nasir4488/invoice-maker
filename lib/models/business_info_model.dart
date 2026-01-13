// lib/models/business_info_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class BusinessInfo {
  final String userId;
  final String companyName;
  final String businessType;
  final String taxId;
  final String registrationNumber;
  final String website;
  final String email;
  final String phone;
  final String fax;
  final String address;
  final String suite;
  final String city;
  final String state;
  final String zipCode;
  final String country;
  final String bankName;
  final String accountNumber;
  final String routingNumber;
  final String swiftCode;
  final DateTime createdAt;
  final DateTime updatedAt;

  BusinessInfo({
    required this.userId,
    required this.companyName,
    required this.businessType,
    required this.taxId,
    required this.registrationNumber,
    required this.website,
    required this.email,
    required this.phone,
    required this.fax,
    required this.address,
    required this.suite,
    required this.city,
    required this.state,
    required this.zipCode,
    required this.country,
    required this.bankName,
    required this.accountNumber,
    required this.routingNumber,
    required this.swiftCode,
    required this.createdAt,
    required this.updatedAt,
  });

  // Create BusinessInfo from Firestore DocumentSnapshot
  factory BusinessInfo.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return BusinessInfo(
      userId: data['userId'] ?? '',
      companyName: data['companyName'] ?? '',
      businessType: data['businessType'] ?? '',
      taxId: data['taxId'] ?? '',
      registrationNumber: data['registrationNumber'] ?? '',
      website: data['website'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      fax: data['fax'] ?? '',
      address: data['address'] ?? '',
      suite: data['suite'] ?? '',
      city: data['city'] ?? '',
      state: data['state'] ?? '',
      zipCode: data['zipCode'] ?? '',
      country: data['country'] ?? '',
      bankName: data['bankName'] ?? '',
      accountNumber: data['accountNumber'] ?? '',
      routingNumber: data['routingNumber'] ?? '',
      swiftCode: data['swiftCode'] ?? '',
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  // Convert BusinessInfo to Map for Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'companyName': companyName,
      'businessType': businessType,
      'taxId': taxId,
      'registrationNumber': registrationNumber,
      'website': website,
      'email': email,
      'phone': phone,
      'fax': fax,
      'address': address,
      'suite': suite,
      'city': city,
      'state': state,
      'zipCode': zipCode,
      'country': country,
      'bankName': bankName,
      'accountNumber': accountNumber,
      'routingNumber': routingNumber,
      'swiftCode': swiftCode,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  // Create a copy with updated values
  BusinessInfo copyWith({
    String? userId,
    String? companyName,
    String? businessType,
    String? taxId,
    String? registrationNumber,
    String? website,
    String? email,
    String? phone,
    String? fax,
    String? address,
    String? suite,
    String? city,
    String? state,
    String? zipCode,
    String? country,
    String? bankName,
    String? accountNumber,
    String? routingNumber,
    String? swiftCode,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BusinessInfo(
      userId: userId ?? this.userId,
      companyName: companyName ?? this.companyName,
      businessType: businessType ?? this.businessType,
      taxId: taxId ?? this.taxId,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      website: website ?? this.website,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      fax: fax ?? this.fax,
      address: address ?? this.address,
      suite: suite ?? this.suite,
      city: city ?? this.city,
      state: state ?? this.state,
      zipCode: zipCode ?? this.zipCode,
      country: country ?? this.country,
      bankName: bankName ?? this.bankName,
      accountNumber: accountNumber ?? this.accountNumber,
      routingNumber: routingNumber ?? this.routingNumber,
      swiftCode: swiftCode ?? this.swiftCode,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'BusinessInfo(userId: $userId, companyName: $companyName, businessType: $businessType, email: $email)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is BusinessInfo &&
        other.userId == userId &&
        other.companyName == companyName &&
        other.businessType == businessType &&
        other.taxId == taxId &&
        other.email == email;
  }

  @override
  int get hashCode {
    return userId.hashCode ^
    companyName.hashCode ^
    businessType.hashCode ^
    taxId.hashCode ^
    email.hashCode;
  }
}