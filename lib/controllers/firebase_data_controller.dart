// lib/controllers/firebase_data_controller.dart
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/business_info_model.dart';
import '../models/personal_info_model.dart';
import '../utils/device_id_generator.dart';

// Helper function to convert Firestore data to JSON-encodable format
dynamic _convertToJsonEncodable(dynamic data) {
  if (data == null) return null;
  
  // Handle Timestamp objects
  if (data is Timestamp) {
    return data.toDate().toIso8601String();
  }
  
  // Handle DateTime objects
  if (data is DateTime) {
    return data.toIso8601String();
  }
  
  // Handle FieldValue (shouldn't be in exported data, but handle it)
  if (data is FieldValue) {
    return null;
  }
  
  // Handle Map
  if (data is Map) {
    return data.map((key, value) => MapEntry(
      key.toString(),
      _convertToJsonEncodable(value),
    ));
  }
  
  // Handle List
  if (data is List) {
    return data.map((item) => _convertToJsonEncodable(item)).toList();
  }
  
  // Handle other types (String, int, double, bool, etc.)
  return data;
}

class FirebaseDataController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Device-based user ID (no authentication required)
  late String deviceUserId;
  String? authenticatedUserId;

  // Observable data
  Rx<PersonalInfo?> personalInfo = Rx<PersonalInfo?>(null);
  RxList<Map<String, dynamic>> invoices = <Map<String, dynamic>>[].obs;
  RxList<Map<String, dynamic>> clients = <Map<String, dynamic>>[].obs;
  Rx<BusinessInfo?> businessInfo = Rx<BusinessInfo?>(null);

  RxBool isFirstTime = true.obs;
  RxBool isLoading = false.obs;

  // Getters
  bool get isAuthenticated => authenticatedUserId != null;
  String get currentUserId => authenticatedUserId ?? deviceUserId;

  @override
  void onInit() {
    super.onInit();
      initializeDeviceUser();
  }

  Future<bool> saveBusinessInfo(BusinessInfo info) async {
    try {
      print("Saving business info for user: $currentUserId");

      final updatedInfo = BusinessInfo(
        userId: currentUserId,
        companyName: info.companyName,
        businessType: info.businessType,
        taxId: info.taxId,
        registrationNumber: info.registrationNumber,
        website: info.website,
        email: info.email,
        phone: info.phone,
        fax: info.fax,
        address: info.address,
        suite: info.suite,
        city: info.city,
        state: info.state,
        zipCode: info.zipCode,
        country: info.country,
        bankName: info.bankName,
        accountNumber: info.accountNumber,
        routingNumber: info.routingNumber,
        swiftCode: info.swiftCode,
        createdAt: info.createdAt,
        updatedAt: DateTime.now(),
      );

      await _firestore
          .collection('users')
          .doc(currentUserId)
          .collection('businessInfo')
          .doc('info')
          .set(updatedInfo.toFirestore(), SetOptions(merge: true));

      businessInfo.value = updatedInfo;
      print("Business info saved successfully");
      return true;
    } catch (e) {
      print('Error saving business info: $e');
      return false;
    }
  }

  Future<void> loadBusinessInfo() async {
    try {
      print("Loading business info for user: $currentUserId");
      final doc = await _firestore
          .collection('users')
          .doc(currentUserId)
          .collection('businessInfo')
          .doc('info')
          .get();

      if (doc.exists) {
        print("Business info found in Firestore");
        businessInfo.value = BusinessInfo.fromFirestore(doc);
      } else {
        print("No business info found in Firestore");
        businessInfo.value = null;
      }
    } catch (e) {
      print('Error loading business info: $e');
      businessInfo.value = null;
    }
  }

  Future<void> initializeDeviceUser() async {
    isLoading.value = true;

    try {
      // Get or create device-based user ID
      deviceUserId = await DeviceIdGenerator.getDeviceUserId();

      // Check if first time
      await _checkFirstTime();

      // Load existing data
      await loadPersonalInfo();
      await loadInvoices();

    } catch (e) {
      print('Error initializing device user: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _checkFirstTime() async {
    final prefs = await SharedPreferences.getInstance();
    isFirstTime.value = prefs.getBool('isFirstTime') ?? true;

    if (isFirstTime.value) {
      Get.offAllNamed('/onboarding');
    } else {
      Get.offAllNamed('/home');
    }
  }

  Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isFirstTime', false);
    isFirstTime.value = false;
    Get.offAllNamed('/home');
  }

  // Personal Info Methods
  Future<void> loadPersonalInfo() async {
    try {
      final doc = await _firestore
          .collection('users')
          .doc(currentUserId)
          .collection('personalInfo')
          .doc('info')
          .get();

      if (doc.exists) {
        personalInfo.value = PersonalInfo.fromFirestore(doc);
      }
    } catch (e) {
      print('Error loading personal info: $e');
    }
  }

  Future<bool> savePersonalInfo(PersonalInfo info) async {
    try {
      // Update info with current user ID
      final updatedInfo = info.copyWith();

      await _firestore
          .collection('users')
          .doc(currentUserId)
          .collection('personalInfo')
          .doc('info')
          .set(updatedInfo.toFirestore(), SetOptions(merge: true));

      personalInfo.value = updatedInfo;
      return true;
    } catch (e) {
      print('Error saving personal info: $e');
      Get.snackbar('Error', 'Failed to save personal information');
      return false;
    }
  }

  // Invoice Methods
  Future<void> loadInvoices() async {
    try {
      final querySnapshot = await _firestore
          .collection('users')
          .doc(currentUserId)
          .collection('invoices')
          .orderBy('createdAt', descending: true)
          .get();

      invoices.value = querySnapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data()})
          .toList();
    } catch (e) {
      print('Error loading invoices: $e');
    }
  }

  Future<bool> saveInvoice(Map<String, dynamic> invoice) async {
    try {
      // Generate ID if new invoice
      String invoiceId = invoice['id'] ?? _firestore.collection('temp').doc().id;

      // Add metadata
      final invoiceData = {
        ...invoice,
        'id': invoiceId,
        'userId': currentUserId,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await _firestore
          .collection('users')
          .doc(currentUserId)
          .collection('invoices')
          .doc(invoiceId)
          .set(invoiceData);

      // Refresh invoice list
      await loadInvoices();
      return true;
    } catch (e) {
      print('Error saving invoice: $e');
      Get.snackbar('Error', 'Failed to save invoice');
      return false;
    }
  }

  Future<bool> deleteInvoice(String invoiceId) async {
    try {
      await _firestore
          .collection('users')
          .doc(currentUserId)
          .collection('invoices')
          .doc(invoiceId)
          .delete();

      // Refresh invoice list
      await loadInvoices();
      return true;
    } catch (e) {
      print('Error deleting invoice: $e');
      Get.snackbar('Error', 'Failed to delete invoice');
      return false;
    }
  }

  Future<bool> updateInvoiceStatus(String invoiceId, String status, {DateTime? datePaid}) async {
    try {
      final updateData = {
        'status': status.toLowerCase(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (status.toLowerCase() == 'paid' && datePaid != null) {
        updateData['datePaid'] = Timestamp.fromDate(datePaid);
      } else if (status.toLowerCase() == 'paid' && datePaid == null) {
        // If marking as paid without date, use current date
        updateData['datePaid'] = FieldValue.serverTimestamp();
      }

      await _firestore
          .collection('users')
          .doc(currentUserId)
          .collection('invoices')
          .doc(invoiceId)
          .update(updateData);

      // Refresh invoice list
      await loadInvoices();
      return true;
    } catch (e) {
      print('Error updating invoice status: $e');
      Get.snackbar('Error', 'Failed to update invoice status');
      return false;
    }
  }

  // Client Methods
  Future<void> loadClients() async {
    try {
      final querySnapshot = await _firestore
          .collection('users')
          .doc(currentUserId)
          .collection('clients')
          .orderBy('createdAt', descending: true)
          .get();

      clients.value = querySnapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data()})
          .toList();
    } catch (e) {
      print('Error loading clients: $e');
    }
  }

  Future<bool> saveClient(Map<String, dynamic> client) async {
    try {
      String clientId = client['id'] ?? _firestore.collection('temp').doc().id;

      final clientData = {
        ...client,
        'id': clientId,
        'userId': currentUserId,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await _firestore
          .collection('users')
          .doc(currentUserId)
          .collection('clients')
          .doc(clientId)
          .set(clientData);

      await loadClients();
      return true;
    } catch (e) {
      print('Error saving client: $e');
      Get.snackbar('Error', 'Failed to save client');
      return false;
    }
  }

  Future<bool> deleteClient(String clientId) async {
    try {
      await _firestore
          .collection('users')
          .doc(currentUserId)
          .collection('clients')
          .doc(clientId)
          .delete();

      await loadClients();
      return true;
    } catch (e) {
      print('Error deleting client: $e');
      Get.snackbar('Error', 'Failed to delete client');
      return false;
    }
  }

  // Dashboard Statistics
  Map<String, dynamic> getDashboardStats() {
    final allInvoices = invoices;

    double totalRevenue = 0;
    double totalPaidRevenue = 0;
    int pendingCount = 0;
    int paidCount = 0;
    int overdueCount = 0;
    double paidThisMonth = 0;
    double overdueAmount = 0;

    final now = DateTime.now();
    final thisMonth = DateTime(now.year, now.month, 1);
    final thisMonthEnd = DateTime(now.year, now.month + 1, 0, 23, 59, 59);

    for (var invoice in allInvoices) {
      final amount = (invoice['total'] ?? invoice['amount'] ?? 0).toDouble();
      final status = (invoice['status'] ?? 'draft').toString().toLowerCase();

      // Total revenue (all invoices)
      totalRevenue += amount;

      // Count invoices by status
      if (status == 'paid') {
        paidCount++;
        totalPaidRevenue += amount;

        // Check if paid this month
        final paidDate = invoice['datePaid'];
        if (paidDate != null) {
          DateTime? date;
          if (paidDate is Timestamp) {
            date = paidDate.toDate();
          } else if (paidDate is String) {
            date = DateTime.tryParse(paidDate);
          }

          if (date != null && date.isAfter(thisMonth.subtract(const Duration(days: 1))) && date.isBefore(thisMonthEnd.add(const Duration(days: 1)))) {
            paidThisMonth += amount;
          }
        } else {
          // If no datePaid but status is paid, check createdAt
          final createdAt = invoice['createdAt'];
          if (createdAt != null) {
            DateTime? date;
            if (createdAt is Timestamp) {
              date = createdAt.toDate();
            } else if (createdAt is String) {
              date = DateTime.tryParse(createdAt);
            }
            if (date != null && date.isAfter(thisMonth.subtract(const Duration(days: 1))) && date.isBefore(thisMonthEnd.add(const Duration(days: 1)))) {
              paidThisMonth += amount;
            }
          }
        }
      } else if (status == 'sent' || status == 'pending') {
        pendingCount++;
      } else if (status == 'overdue') {
        pendingCount++;
        overdueCount++;
        overdueAmount += amount;
      } else if (status == 'draft') {
        // Draft invoices don't count as pending
      }
    }

    return {
      'totalRevenue': totalRevenue,
      'totalPaidRevenue': totalPaidRevenue,
      'pendingInvoices': pendingCount,
      'paidInvoices': paidCount,
      'overdueInvoices': overdueCount,
      'overdueAmount': overdueAmount,
      'paidThisMonth': paidThisMonth,
      'totalClients': clients.length,
      'totalInvoices': allInvoices.length,
      'recentInvoices': allInvoices.take(5).toList(),
    };
  }

  // Authentication Methods (for future use)
  void switchToAuthenticatedUser(String userId) {
    authenticatedUserId = userId;

    // Reload data for the new user
    loadPersonalInfo();
    loadInvoices();
    loadClients();

    update(); // Notify GetX widgets
  }

  void signOut() {
    authenticatedUserId = null;
    _auth.signOut();

    // Reload device data
    loadPersonalInfo();
    loadInvoices();
    loadClients();

    update();
  }

  // Real-time listeners (optional)
  void startListeningToInvoices() {
    _firestore
        .collection('users')
        .doc(currentUserId)
        .collection('invoices')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snapshot) {
      invoices.value = snapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data()})
          .toList();
    });
  }

  // Data export
  Future<Map<String, dynamic>> exportAllData() async {
    try {
      final personalDoc = await _firestore
          .collection('users')
          .doc(currentUserId)
          .collection('personalInfo')
          .doc('info')
          .get();

      final invoicesSnapshot = await _firestore
          .collection('users')
          .doc(currentUserId)
          .collection('invoices')
          .get();

      final clientsSnapshot = await _firestore
          .collection('users')
          .doc(currentUserId)
          .collection('clients')
          .get();

      // Convert all data to JSON-encodable format
      final personalInfoData = personalDoc.exists 
          ? _convertToJsonEncodable(personalDoc.data()) 
          : null;
      
      final invoicesData = invoicesSnapshot.docs
          .map((doc) => _convertToJsonEncodable({'id': doc.id, ...doc.data()}))
          .toList();
      
      final clientsData = clientsSnapshot.docs
          .map((doc) => _convertToJsonEncodable({'id': doc.id, ...doc.data()}))
          .toList();

      return {
        'deviceUserId': deviceUserId,
        'personalInfo': personalInfoData,
        'invoices': invoicesData,
        'clients': clientsData,
        'exportDate': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      print('Error exporting data: $e');
      rethrow; // Re-throw to show the actual error
    }
  }
}