import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../controllers/firebase_data_controller.dart';
import '../../models/business_info_model.dart';

class BussinessInformation extends StatefulWidget {
  const BussinessInformation({super.key});

  @override
  State<BussinessInformation> createState() => _BussinessInformationState();
}

class _BussinessInformationState extends State<BussinessInformation> {
  final _formKey = GlobalKey<FormState>();
  final firebase_controller = Get.put(FirebaseDataController());
  bool _isEditing = false;
  bool _isLoading = false;
  bool _dataLoaded = false;

  // Text Controllers - Initialize empty
  final _companyNameController = TextEditingController();
  final _businessTypeController = TextEditingController();
  final _taxIdController = TextEditingController();
  final _registrationNumberController = TextEditingController();
  final _websiteController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _faxController = TextEditingController();
  final _addressController = TextEditingController();
  final _suiteController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _zipController = TextEditingController();
  final _countryController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _routingNumberController = TextEditingController();
  final _swiftController = TextEditingController();

  String _selectedBusinessType = "Technology";
  final List<String> _businessTypes = [
    "Technology",
    "Healthcare",
    "Finance",
    "Education",
    "Manufacturing",
    "Retail",
    "Consulting",
    "Other"
  ];
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadExistingData();
    ever(firebase_controller.businessInfo, (BusinessInfo? info) {
      if (info != null && !_dataLoaded) {
        _populateFields(info);
        _dataLoaded = true;
      }
    });
  }
  void _loadExistingData() async {
    setState(() => _isLoading = true);

    if (!firebase_controller.isLoading.value) {
      await firebase_controller.loadBusinessInfo();
    }

    final existingInfo = firebase_controller.businessInfo.value;
    if (existingInfo != null) {
      _populateFields(existingInfo);
      _dataLoaded = true;
    } else {
      _setDefaultValues();
    }

    setState(() => _isLoading = false);
  }

  void _setDefaultValues() {
    setState(() {
      _companyNameController.text = "Acme Corporation";
      _businessTypeController.text = "Technology";
      _selectedBusinessType = "Technology";
      _taxIdController.text = "12-3456789";
      _registrationNumberController.text = "REG123456";
      _websiteController.text = "www.acmecorp.com";
      _emailController.text = "contact@acmecorp.com";
      _phoneController.text = "+1 555 123 4567";
      _faxController.text = "+1 555 123 4568";
      _addressController.text = "123 Business Plaza";
      _suiteController.text = "Suite 100";
      _cityController.text = "New York";
      _stateController.text = "NY";
      _zipController.text = "10001";
      _countryController.text = "United States";
      _bankNameController.text = "Chase Bank";
      _accountNumberController.text = "****1234";
      _routingNumberController.text = "****5678";
      _swiftController.text = "CHASUS33";
    });
  }
  void _populateFields(BusinessInfo info) {
    setState(() {
      _companyNameController.text = info.companyName;
      _businessTypeController.text = info.businessType;
      _selectedBusinessType = info.businessType;
      _taxIdController.text = info.taxId;
      _registrationNumberController.text = info.registrationNumber;
      _websiteController.text = info.website;
      _emailController.text = info.email;
      _phoneController.text = info.phone;
      _faxController.text = info.fax;
      _addressController.text = info.address;
      _suiteController.text = info.suite;
      _cityController.text = info.city;
      _stateController.text = info.state;
      _zipController.text = info.zipCode;
      _countryController.text = info.country;
      _bankNameController.text = info.bankName;
      _accountNumberController.text = info.accountNumber;
      _routingNumberController.text = info.routingNumber;
      _swiftController.text = info.swiftCode;
    });
  }
  Future<bool> _saveBusinessInfo(BusinessInfo businessInfo) async {
    final success = await firebase_controller.saveBusinessInfo(businessInfo);

    if (success) {
      Get.snackbar(
        'Success',
        'Business information saved successfully!',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } else {
      Get.snackbar(
        'Error',
        'Failed to save business information',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }

    return success; // Add this line
  }
  void _saveChanges() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);

      final businessInfo = BusinessInfo(
        userId: firebase_controller.currentUserId,
        companyName: _companyNameController.text.trim(),
        businessType: _selectedBusinessType,
        taxId: _taxIdController.text.trim(),
        registrationNumber: _registrationNumberController.text.trim(),
        website: _websiteController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        fax: _faxController.text.trim(),
        address: _addressController.text.trim(),
        suite: _suiteController.text.trim(),
        city: _cityController.text.trim(),
        state: _stateController.text.trim(),
        zipCode: _zipController.text.trim(),
        country: _countryController.text.trim(),
        bankName: _bankNameController.text.trim(),
        accountNumber: _accountNumberController.text.trim(),
        routingNumber: _routingNumberController.text.trim(),
        swiftCode: _swiftController.text.trim(),
        createdAt: firebase_controller.businessInfo.value?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _saveBusinessInfo(businessInfo);

      setState(() {
        _isLoading = false;
        _isEditing = false;
      });
    }
  }
  @override
  void dispose() {
    _companyNameController.dispose();
    _businessTypeController.dispose();
    _taxIdController.dispose();
    _registrationNumberController.dispose();
    _websiteController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _faxController.dispose();
    _addressController.dispose();
    _suiteController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _zipController.dispose();
    _countryController.dispose();
    _bankNameController.dispose();
    _accountNumberController.dispose();
    _routingNumberController.dispose();
    _swiftController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: _buildAppBar(),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF667EEA)))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Company Logo Section
              _buildCompanyLogoSection(),
              const SizedBox(height: 32),

              // Company Information Card
              _buildSectionCard(
                title: "Company Information",
                icon: Icons.business_outlined,
                children: [
                  _buildTextField(
                    controller: _companyNameController,
                    label: "Company Name",
                    icon: Icons.business,
                    enabled: _isEditing,
                    validator: (value) {
                      if (value?.isEmpty ?? true) {
                        return 'Company name is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  _buildDropdownField(
                    value: _selectedBusinessType,
                    items: _businessTypes,
                    label: "Business Type",
                    icon: Icons.category_outlined,
                    enabled: _isEditing,
                    onChanged: (value) {
                      setState(() {
                        _selectedBusinessType = value!;
                        _businessTypeController.text = value;
                      });
                    },
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          controller: _taxIdController,
                          label: "Tax ID / EIN",
                          icon: Icons.receipt_long_outlined,
                          enabled: _isEditing,
                          validator: (value) {
                            if (value?.isEmpty ?? true) {
                              return 'Tax ID is required';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildTextField(
                          controller: _registrationNumberController,
                          label: "Registration Number",
                          icon: Icons.confirmation_number_outlined,
                          enabled: _isEditing,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Contact Information Card
              _buildSectionCard(
                title: "Contact Information",
                icon: Icons.contact_phone_outlined,
                children: [
                  _buildTextField(
                    controller: _websiteController,
                    label: "Website",
                    icon: Icons.language_outlined,
                    enabled: _isEditing,
                    keyboardType: TextInputType.url,
                  ),
                  const SizedBox(height: 20),
                  _buildTextField(
                    controller: _emailController,
                    label: "Business Email",
                    icon: Icons.email_outlined,
                    enabled: _isEditing,
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value?.isEmpty ?? true) {
                        return 'Business email is required';
                      }
                      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value!)) {
                        return 'Please enter a valid email';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          controller: _phoneController,
                          label: "Phone Number",
                          icon: Icons.phone_outlined,
                          enabled: _isEditing,
                          keyboardType: TextInputType.phone,
                          validator: (value) {
                            if (value?.isEmpty ?? true) {
                              return 'Phone number is required';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildTextField(
                          controller: _faxController,
                          label: "Fax Number",
                          icon: Icons.fax_outlined,
                          enabled: _isEditing,
                          keyboardType: TextInputType.phone,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Business Address Card
              _buildSectionCard(
                title: "Business Address",
                icon: Icons.location_on_outlined,
                children: [
                  _buildTextField(
                    controller: _addressController,
                    label: "Street Address",
                    icon: Icons.home_outlined,
                    enabled: _isEditing,
                    validator: (value) {
                      if (value?.isEmpty ?? true) {
                        return 'Street address is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  _buildTextField(
                    controller: _suiteController,
                    label: "Suite / Unit Number",
                    icon: Icons.apartment_outlined,
                    enabled: _isEditing,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: _buildTextField(
                          controller: _cityController,
                          label: "City",
                          icon: Icons.location_city_outlined,
                          enabled: _isEditing,
                          validator: (value) {
                            if (value?.isEmpty ?? true) {
                              return 'City is required';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildTextField(
                          controller: _stateController,
                          label: "State",
                          icon: Icons.map_outlined,
                          enabled: _isEditing,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          controller: _zipController,
                          label: "ZIP Code",
                          icon: Icons.pin_drop_outlined,
                          enabled: _isEditing,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 2,
                        child: _buildTextField(
                          controller: _countryController,
                          label: "Country",
                          icon: Icons.public_outlined,
                          enabled: _isEditing,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Banking Information Card
              // _buildSectionCard(
              //   title: "Banking Information",
              //   icon: Icons.account_balance_outlined,
              //   children: [
              //     _buildTextField(
              //       controller: _bankNameController,
              //       label: "Bank Name",
              //       icon: Icons.account_balance,
              //       enabled: _isEditing,
              //     ),
              //     const SizedBox(height: 20),
              //     _buildTextField(
              //       controller: _accountNumberController,
              //       label: "Account Number",
              //       icon: Icons.credit_card_outlined,
              //       enabled: _isEditing,
              //       obscureText: !_isEditing,
              //       keyboardType: TextInputType.number,
              //     ),
              //     const SizedBox(height: 20),
              //     Row(
              //       children: [
              //         Expanded(
              //           child: _buildTextField(
              //             controller: _routingNumberController,
              //             label: "Routing Number",
              //             icon: Icons.numbers_outlined,
              //             enabled: _isEditing,
              //             obscureText: !_isEditing,
              //             keyboardType: TextInputType.number,
              //           ),
              //         ),
              //         const SizedBox(width: 16),
              //         Expanded(
              //           child: _buildTextField(
              //             controller: _swiftController,
              //             label: "SWIFT Code",
              //             icon: Icons.code_outlined,
              //             enabled: _isEditing,
              //           ),
              //         ),
              //       ],
              //     ),
              //   ],
              // ),


              const SizedBox(height: 32),

              // Action Buttons
              if (_isEditing) _buildActionButtons(),

              const SizedBox(height: 100), // Bottom padding
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: Colors.black87),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text(
        "Business Information",
        style: TextStyle(
          color: Colors.black87,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      actions: [
        if (!_isEditing)
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: Color(0xFF667EEA)),
            onPressed: () => setState(() => _isEditing = true),
          )
        else
          TextButton(
            onPressed: () => setState(() => _isEditing = false),
            child: const Text(
              "Cancel",
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCompanyLogoSection() {
    return Center(
      child: Stack(
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF667EEA).withOpacity(0.3),
                  spreadRadius: 2,
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(
              Icons.business,
              size: 60,
              color: Colors.white,
            ),
          ),
          if (_isEditing)
            Positioned(
              right: 0,
              bottom: 0,
              child: GestureDetector(
                onTap: () {
                  _showLogoSourceDialog();
                },
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF667EEA),
                  ),
                  child: const Icon(
                    Icons.camera_alt_outlined,
                    size: 20,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  color: const Color(0xFF667EEA),
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool enabled = true,
    bool obscureText = false,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      style: TextStyle(
        color: enabled ? Colors.black87 : Colors.grey.shade600,
        fontSize: 16,
      ),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(
          icon,
          color: enabled ? const Color(0xFF667EEA) : Colors.grey.shade400,
        ),
        labelStyle: TextStyle(
          color: enabled ? const Color(0xFF667EEA) : Colors.grey.shade500,
          fontWeight: FontWeight.w500,
        ),
        filled: true,
        fillColor: enabled ? Colors.grey.shade50 : Colors.grey.shade100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF667EEA), width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
      ),
    );
  }

  Widget _buildDropdownField({
    required String value,
    required List<String> items,
    required String label,
    required IconData icon,
    bool enabled = true,
    required void Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      items: items.map((String item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(item),
        );
      }).toList(),
      onChanged: enabled ? onChanged : null,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(
          icon,
          color: enabled ? const Color(0xFF667EEA) : Colors.grey.shade400,
        ),
        labelStyle: TextStyle(
          color: enabled ? const Color(0xFF667EEA) : Colors.grey.shade500,
          fontWeight: FontWeight.w500,
        ),
        filled: true,
        fillColor: enabled ? Colors.grey.shade50 : Colors.grey.shade100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF667EEA), width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      style: TextStyle(
        color: enabled ? Colors.black87 : Colors.grey.shade600,
        fontSize: 16,
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => setState(() => _isEditing = false),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              side: const BorderSide(color: Colors.grey),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              "Cancel",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton(
            onPressed: _saveChanges,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF667EEA),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 4,
            ),
            child: const Text(
              "Save Changes",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }


  void _showLogoSourceDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Select Company Logo",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildLogoSourceOption(
                  icon: Icons.camera_alt_outlined,
                  label: "Camera",
                  onTap: () {
                    Navigator.pop(context);
                    // Handle camera selection
                  },
                ),
                _buildLogoSourceOption(
                  icon: Icons.photo_library_outlined,
                  label: "Gallery",
                  onTap: () {
                    Navigator.pop(context);
                    // Handle gallery selection
                  },
                ),
                _buildLogoSourceOption(
                  icon: Icons.delete_outline,
                  label: "Remove",
                  onTap: () {
                    Navigator.pop(context);
                    // Handle remove logo
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoSourceOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xFF667EEA).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: const Color(0xFF667EEA),
              size: 30,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}