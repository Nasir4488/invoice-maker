import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/personal_info_model.dart';

class PersonalInfoService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user's personal info
  Future<PersonalInfo?> getPersonalInfo() async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) return null;

      final doc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('personalInfo')
          .doc('info')
          .get();

      if (doc.exists) {
        return PersonalInfo.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting personal info: $e');
      return null;
    }
  }

  // Save/Update personal info
  Future<bool> savePersonalInfo(PersonalInfo personalInfo) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) return false;

      await _firestore
          .collection('users')
          .doc(userId)
          .collection('personalInfo')
          .doc('info')
          .set(personalInfo.toFirestore(), SetOptions(merge: true));

      return true;
    } catch (e) {
      print('Error saving personal info: $e');
      return false;
    }
  }

  // Stream personal info (for real-time updates)
  Stream<PersonalInfo?> watchPersonalInfo() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) {
      return Stream.value(null);
    }

    return _firestore
        .collection('users')
        .doc(userId)
        .collection('personalInfo')
        .doc('info')
        .snapshots()
        .map((snapshot) {
      if (snapshot.exists) {
        return PersonalInfo.fromFirestore(snapshot);
      }
      return null;
    });
  }

  // Delete personal info
  Future<bool> deletePersonalInfo() async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) return false;

      await _firestore
          .collection('users')
          .doc(userId)
          .collection('personalInfo')
          .doc('info')
          .delete();

      return true;
    } catch (e) {
      print('Error deleting personal info: $e');
      return false;
    }
  }
}

// lib/models/validation_result.dart (For form validation)
class ValidationResult {
  final bool isValid;
  final String? errorMessage;

  ValidationResult({required this.isValid, this.errorMessage});

  factory ValidationResult.valid() => ValidationResult(isValid: true);
  factory ValidationResult.error(String message) =>
      ValidationResult(isValid: false, errorMessage: message);
}

// lib/utils/validators.dart (Validation helpers)
class PersonalInfoValidators {
  static ValidationResult validateFirstName(String value) {
    if (value.trim().isEmpty) {
      return ValidationResult.error('First name is required');
    }
    if (value.trim().length < 2) {
      return ValidationResult.error('First name must be at least 2 characters');
    }
    return ValidationResult.valid();
  }

  static ValidationResult validateLastName(String value) {
    if (value.trim().isEmpty) {
      return ValidationResult.error('Last name is required');
    }
    if (value.trim().length < 2) {
      return ValidationResult.error('Last name must be at least 2 characters');
    }
    return ValidationResult.valid();
  }

  static ValidationResult validateEmail(String value) {
    if (value.trim().isEmpty) {
      return ValidationResult.error('Email is required');
    }

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return ValidationResult.error('Please enter a valid email address');
    }

    return ValidationResult.valid();
  }

  static ValidationResult validatePhone(String value) {
    if (value.trim().isEmpty) {
      return ValidationResult.error('Phone number is required');
    }

    // Remove all non-digits
    final digitsOnly = value.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length < 10) {
      return ValidationResult.error('Phone number must be at least 10 digits');
    }

    return ValidationResult.valid();
  }

  static ValidationResult validateAddress(PersonalInfo address) {
    if (address.street.trim().isEmpty) {
      return ValidationResult.error('Street address is required');
    }
    if (address.city.trim().isEmpty) {
      return ValidationResult.error('City is required');
    }
    if (address.state.trim().isEmpty) {
      return ValidationResult.error('State is required');
    }
    if (address.zipCode.trim().isEmpty) {
      return ValidationResult.error('ZIP code is required');
    }
    if (address.country.trim().isEmpty) {
      return ValidationResult.error('Country is required');
    }

    return ValidationResult.valid();
  }
}