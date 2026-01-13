// lib/screens/create_invoice_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:invoice_maker/utils/invoice_type.dart';
import 'package:invoice_maker/screens/settings/createBusinessInvoice/businessInvoiceTemplate.dart';
import '../../controllers/firebase_data_controller.dart';
import '../../models/InvoiceItem.dart';
import '../../models/invoice_data.dart';
import '../../widgets/cashReceiptTemplate.dart';
import 'createBusinessInvoice/download_business_invoice.dart';
import 'createCashReceipt/downloadCashRecipt.dart';
import '../../controllers/currency_tax_controller.dart';


class CreateInvoiceScreen extends StatefulWidget {
  final InvoiceType invoiceType;
  final InvoiceData? initialInvoiceData;
  final String? invoiceId; // For editing existing invoice
  final Map<String, dynamic>? initialClientData; // For pre-filling client info
  final String? initialStatus; // For loading existing status when editing
  
  const CreateInvoiceScreen({
    super.key,
    required this.invoiceType,
    this.initialInvoiceData,
    this.invoiceId,
    this.initialClientData,
    this.initialStatus,
  });

  @override
  State<CreateInvoiceScreen> createState() => _CreateInvoiceScreenState();
}

class _CreateInvoiceScreenState extends State<CreateInvoiceScreen> {
  final _formKey = GlobalKey<FormState>();
  final firebase_controller = Get.put(FirebaseDataController());
  final currencyTaxController = Get.find<CurrencyTaxController>();

  bool _isLoading = false;
  bool _useBusinessInfo = true;
  bool _usePersonalInfo = false;
  
  // Currency and Tax
  String _selectedCurrency = "USD";
  final _taxNameController = TextEditingController();
  
  // Status
  String _selectedStatus = "draft"; // Default to draft

  // Invoice Controllers
  final _invoiceNumberController = TextEditingController();
  final _companyNameController = TextEditingController();
  final _companyEmailController = TextEditingController();
  final _companyAddressController = TextEditingController();
  final _companyPhoneController = TextEditingController();

  // Client Controllers
  final _clientNameController = TextEditingController();
  final _clientEmailController = TextEditingController();
  final _clientAddressController = TextEditingController();

  // Invoice Details
  final _paymentTermsController = TextEditingController();
  final _notesController = TextEditingController();
  final _taxRateController = TextEditingController(text: "0.0");

  DateTime _invoiceDate = DateTime.now();
  DateTime _dueDate = DateTime.now().add(const Duration(days: 30));

  // Invoice Items
  List<InvoiceItem> _items = [];

  //loadData


  @override
  void initState() {
    super.initState();
    // Initialize currency and tax from settings
    _selectedCurrency = currencyTaxController.selectedCurrency.value;
    _taxRateController.text = currencyTaxController.defaultTaxRate.value.toStringAsFixed(1);
    _taxNameController.text = currencyTaxController.defaultTaxName.value;
    
    if (widget.initialInvoiceData != null) {
      _loadInvoiceData(widget.initialInvoiceData!);
      // Load status if provided
      if (widget.initialStatus != null) {
        _selectedStatus = widget.initialStatus!.toLowerCase();
      }
    } else {
      _generateInvoiceNumber();
    }
    _loadCompanyInfo();
    loadPersonal_BussinessInfor();
    
    // Pre-fill client data if provided (when creating invoice from client screen)
    // Use post-frame callback to ensure controllers are ready
    if (widget.initialClientData != null && widget.initialInvoiceData == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _clientNameController.text = widget.initialClientData!['clientName'] ?? '';
          _clientEmailController.text = widget.initialClientData!['clientEmail'] ?? '';
          _clientAddressController.text = widget.initialClientData!['clientAddress'] ?? '';
        }
      });
    }
  }

  void _loadInvoiceData(InvoiceData invoiceData) {
    _invoiceNumberController.text = invoiceData.invoiceNumber;
    _companyNameController.text = invoiceData.companyName;
    _companyEmailController.text = invoiceData.companyEmail;
    _companyAddressController.text = invoiceData.companyAddress;
    _companyPhoneController.text = invoiceData.companyPhone;
    _clientNameController.text = invoiceData.clientName;
    _clientEmailController.text = invoiceData.clientEmail;
    _clientAddressController.text = invoiceData.clientAddress;
    _paymentTermsController.text = invoiceData.paymentTerms;
    _notesController.text = invoiceData.notes;
    _taxRateController.text = invoiceData.taxRate.toString();
    _taxNameController.text = invoiceData.taxName;
    _selectedCurrency = invoiceData.currency;
    _items = List.from(invoiceData.items);
    
    // Parse dates
    try {
      if (invoiceData.invoiceDate.contains('/')) {
        final parts = invoiceData.invoiceDate.split('/');
        if (parts.length == 3) {
          _invoiceDate = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
        }
      }
      if (invoiceData.dueDate.contains('/')) {
        final parts = invoiceData.dueDate.split('/');
        if (parts.length == 3) {
          _dueDate = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
        }
      }
    } catch (e) {
      // Keep default dates if parsing fails
    }
  }

  void _generateInvoiceNumber() {
    final now = DateTime.now();
    final invoiceNumber = 'INV-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${now.millisecondsSinceEpoch.toString().substring(8)}';
    _invoiceNumberController.text = invoiceNumber;
  }
  void loadPersonal_BussinessInfor(){
    final businessInfo = firebase_controller.businessInfo.value;
    final personalInfo = firebase_controller.personalInfo.value;
    if(personalInfo  ==null || businessInfo == null ){
      firebase_controller.loadBusinessInfo();
      firebase_controller.loadPersonalInfo();
    }

 }
  void _loadCompanyInfo() {
    if (_useBusinessInfo) {

      final businessInfo = firebase_controller.businessInfo.value;
      if(businessInfo==null || businessInfo == ''){
        firebase_controller.loadBusinessInfo();
      }
      if (businessInfo != null) {
        _companyNameController.text = businessInfo.companyName;
        _companyEmailController.text = businessInfo.email;
        _companyAddressController.text = "${businessInfo.address}\n${businessInfo.city}, ${businessInfo.state} ${businessInfo.zipCode}";
        _companyPhoneController.text = businessInfo.phone;
      }
    } else if (_usePersonalInfo) {
      final personalInfo = firebase_controller.personalInfo.value;
      if (personalInfo != null) {
        _companyNameController.text = "${personalInfo.firstName} ${personalInfo.lastName}";
        _companyEmailController.text = personalInfo.email;
        _companyAddressController.text = "${personalInfo.street}\n${personalInfo.city}, ${personalInfo.state} ${personalInfo.zipCode}";
        _companyPhoneController.text = personalInfo.phone;
      }
    }
  }

  void _addItem() {
    setState(() {
      _items.add(InvoiceItem(
        description: '',
        details: '',
        quantity: 1,
        rate: 0.0,
      ));
    });
  }

  void _removeItem(int index) {
    setState(() {
      _items.removeAt(index);
    });
  }

  double _calculateSubtotal() {
    return _items.fold(0.0, (sum, item) => sum + (item.quantity * item.rate));
  }

  double _calculateTax() {
    final taxRate = double.tryParse(_taxRateController.text) ?? 0.0;
    return _calculateSubtotal() * (taxRate / 100);
  }

  double _calculateTotal() {
    return _calculateSubtotal() + _calculateTax();
  }

  @override
  void dispose() {
    _invoiceNumberController.dispose();
    _companyNameController.dispose();
    _companyEmailController.dispose();
    _companyAddressController.dispose();
    _companyPhoneController.dispose();
    _clientNameController.dispose();
    _clientEmailController.dispose();
    _clientAddressController.dispose();
    _paymentTermsController.dispose();
    _notesController.dispose();
    _taxRateController.dispose();
    _taxNameController.dispose();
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
              // Header Section
              _buildHeaderSection(),
              const SizedBox(height: 24),

              // Invoice Details
              _buildInvoiceDetailsCard(),
              const SizedBox(height: 24),

              // Company Information
              _buildCompanyInfoCard(),
              const SizedBox(height: 24),

              // Client Information
              _buildClientInfoCard(),
              const SizedBox(height: 24),

              // Invoice Items
              _buildItemsCard(),
              const SizedBox(height: 24),

              // Payment Terms & Notes
              _buildPaymentTermsCard(),
              const SizedBox(height: 24),

              // Total Summary
              _buildTotalSummaryCard(),
              const SizedBox(height: 32),

              // Action Buttons
              _buildActionButtons(),
              const SizedBox(height: 100),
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
        "Create Invoice",
        style: TextStyle(
          color: Colors.black87,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF667EEA).withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.description,
              size: 32,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Create Invoice",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Generate professional invoices",
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInvoiceDetailsCard() {
    return _buildSectionCard(
      title: "Invoice Details",
      icon: Icons.receipt_outlined,
      children: [
        Row(
          children: [
            Expanded(
              child: _buildTextField(
                controller: _invoiceNumberController,
                label: "Invoice Number",
                icon: Icons.numbers,
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Invoice number is required';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildCurrencySelector(),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _buildTextField(
                controller: _taxNameController,
                label: "Tax Name",
                icon: Icons.label_outlined,
                hintText: "e.g., Sales Tax, VAT, GST",
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildTextField(
                controller: _taxRateController,
                label: "Tax Rate (%)",
                icon: Icons.percent,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                onChanged: (value) => setState(() {}),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(child: _buildDateField("Invoice Date", _invoiceDate, (date) {
              setState(() => _invoiceDate = date);
            })),
            const SizedBox(width: 16),
            Expanded(child: _buildDateField("Due Date", _dueDate, (date) {
              setState(() => _dueDate = date);
            })),
          ],
        ),
      ],
    );
  }


  Widget _buildCompanyInfoCard() {
    return _buildSectionCard(
      title: "From (Company/Personal Info)",
      icon: Icons.business_outlined,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Checkbox(
              value: _useBusinessInfo,
              onChanged: (value) {
                setState(() {
                  _useBusinessInfo = value!;
                  _usePersonalInfo = false;
                  _loadCompanyInfo();
                  print(_companyNameController.text);
                  print(_clientNameController.text);
                });
              },
              activeColor: const Color(0xFF667EEA),
            ),
            const Text("business info"),
            SizedBox(width: 10,),
            Checkbox(
              value: _usePersonalInfo,
              onChanged: (value) {
                setState(() {
                  _usePersonalInfo = value!;
                  _useBusinessInfo = false;
                  _loadCompanyInfo();
                });
              },
              activeColor: const Color(0xFF667EEA),
            ),
            const Text("personal info"),
          ],
        ),
        const SizedBox(height: 16),
        _buildTextField(
          controller: _companyNameController,
          label: "Company/Name",
          icon: Icons.business,
          enabled: !_useBusinessInfo && !_usePersonalInfo,
          validator: (value) {
            if (value?.isEmpty ?? true) {
              return 'Company name is required';
            }
            return null;
          },
        ),
        const SizedBox(height: 20),
        _buildTextField(
          controller: _companyEmailController,
          label: "Email",
          icon: Icons.email,
          enabled: !_useBusinessInfo && !_usePersonalInfo,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 20),
        _buildTextField(
          controller: _companyAddressController,
          label: "Address",
          icon: Icons.location_on,
          enabled: !_useBusinessInfo && !_usePersonalInfo,
          maxLines: 2,
        ),
        const SizedBox(height: 20),
        _buildTextField(
          controller: _companyPhoneController,
          label: "Phone",
          icon: Icons.phone,
          enabled: !_useBusinessInfo && !_usePersonalInfo,
          keyboardType: TextInputType.phone,
        ),
      ],
    );
  }

  Widget _buildClientInfoCard() {
    return _buildSectionCard(
      title: "Bill To (Client Information)",
      icon: Icons.person_outline,
      children: [
        _buildTextField(
          controller: _clientNameController,
          label: "Client Name",
          icon: Icons.person,
          validator: (value) {
            if (value?.isEmpty ?? true) {
              return 'Client name is required';
            }
            return null;
          },
        ),
        const SizedBox(height: 20),
        _buildTextField(
          controller: _clientEmailController,
          label: "Client Email",
          icon: Icons.email,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 20),
        _buildTextField(
          controller: _clientAddressController,
          label: "Client Address",
          icon: Icons.location_on,
          maxLines: 2,
        ),
      ],
    );
  }

  Widget _buildItemsCard() {
    return _buildSectionCard(
      title: "Invoice Items",
      icon: Icons.list_alt,
      children: [
        ..._items.asMap().entries.map((entry) {
          int index = entry.key;
          return _buildItemRow(index);
        }).toList(),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: _addItem,
          icon: const Icon(Icons.add),
          label: const Text("Add Item"),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.grey.shade100,
            foregroundColor: const Color(0xFF667EEA),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildItemRow(int index) {
    final item = _items[index];
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Item ${index + 1}",
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF667EEA),
                ),
              ),
              IconButton(
                onPressed: () => _removeItem(index),
                icon: const Icon(Icons.delete_outline, color: Colors.red),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            initialValue: item.description,
            onChanged: (value) {
              setState(() {
                _items[index] = InvoiceItem(
                  description: value,
                  details: item.details,
                  quantity: item.quantity,
                  rate: item.rate,
                );
              });
            },
            decoration: const InputDecoration(
              labelText: "Description",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            initialValue: item.details,
            onChanged: (value) {
              setState(() {
                _items[index] = InvoiceItem(
                  description: item.description,
                  details: value,
                  quantity: item.quantity,
                  rate: item.rate,
                );
              });
            },
            decoration: const InputDecoration(
              labelText: "Details (Optional)",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  // initialValue: 1.toString(),
                  onChanged: (value) {
                    setState(() {
                      print(value);
                      _items[index] = InvoiceItem(
                        description: item.description,
                        details: item.details,
                        quantity: int.parse(value) ,
                        rate: item.rate,
                      );
                    });
                  },
                  keyboardType: TextInputType.numberWithOptions(decimal: false),
                  decoration: const InputDecoration(
                    labelText: "Quantity",
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  initialValue: item.rate.toString(),
                  onChanged: (value) {
                    setState(() {
                      _items[index] = InvoiceItem(
                        description: item.description,
                        details: item.details,
                        quantity: item.quantity,
                        rate: double.tryParse(value) ?? 0.0,
                      );
                    });
                  },
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: "Rate",
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF667EEA),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _formatInvoiceCurrency(item.quantity * item.rate),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentTermsCard() {
    return _buildSectionCard(
      title: "Payment Terms & Status",
      icon: Icons.payment,
      children: [
        _buildTextField(
          controller: _paymentTermsController,
          label: "Payment Terms",
          icon: Icons.schedule,
          hintText: "e.g., Net 30 days",
        ),
        const SizedBox(height: 20),
        _buildStatusSelector(),
        const SizedBox(height: 20),
        _buildTextField(
          controller: _notesController,
          label: "Notes",
          icon: Icons.note,
          maxLines: 3,
          hintText: "Additional notes or terms...",
        ),
      ],
    );
  }

  Widget _buildStatusSelector() {
    final statusOptions = [
      {"value": "draft", "label": "Draft", "icon": Icons.edit_outlined},
      {"value": "pending", "label": "Pending", "icon": Icons.pending_outlined},
      {"value": "sent", "label": "Sent", "icon": Icons.send_outlined},
      {"value": "paid", "label": "Paid", "icon": Icons.check_circle_outline},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.label_outline, color: const Color(0xFF667EEA), size: 20),
            const SizedBox(width: 8),
            const Text(
              "Status",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: InkWell(
            onTap: () => _showStatusSelector(statusOptions),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Icon(
                    statusOptions.firstWhere(
                      (s) => s["value"] == _selectedStatus,
                      orElse: () => statusOptions[0],
                    )["icon"] as IconData,
                    color: const Color(0xFF667EEA),
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      statusOptions.firstWhere(
                        (s) => s["value"] == _selectedStatus,
                        orElse: () => statusOptions[0],
                      )["label"] as String,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  Icon(Icons.arrow_drop_down, color: Colors.grey.shade600),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showStatusSelector(List<Map<String, dynamic>> statusOptions) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Text(
              "Select Status",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 20),
            ...statusOptions.map((status) => ListTile(
              leading: Icon(
                status["icon"] as IconData,
                color: const Color(0xFF667EEA),
              ),
              title: Text(
                status["label"] as String,
                style: TextStyle(
                  fontWeight: _selectedStatus == status["value"]
                      ? FontWeight.w600
                      : FontWeight.normal,
                ),
              ),
              trailing: _selectedStatus == status["value"]
                  ? const Icon(Icons.check, color: Color(0xFF667EEA))
                  : null,
              onTap: () {
                setState(() {
                  _selectedStatus = status["value"] as String;
                });
                Navigator.pop(context);
              },
            )),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalSummaryCard() {
    final subtotal = _calculateSubtotal();
    final tax = _calculateTax();
    final total = _calculateTotal();

    return Container(
      padding: const EdgeInsets.all(24),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Summary",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          _buildSummaryRow("Subtotal", subtotal),
          _buildSummaryRow("Tax", tax),
          const Divider(),
          _buildSummaryRow("Total", total, isTotal: true),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, double amount, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 18 : 16,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
              color: isTotal ? const Color(0xFF667EEA) : Colors.black87,
            ),
          ),
          Text(
            _formatInvoiceCurrency(amount),
            style: TextStyle(
              fontSize: isTotal ? 18 : 16,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
              color: isTotal ? const Color(0xFF667EEA) : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _previewInvoice,
                icon: const Icon(Icons.visibility),
                label: const Text("Preview"),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: const BorderSide(color: Color(0xFF667EEA)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _saveInvoice,
                icon: const Icon(Icons.save),
                label: const Text("Save Invoice"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF667EEA),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(

                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                ),
              ),
            ),
          ],
        ),
      ],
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
                Icon(icon, color: const Color(0xFF667EEA), size: 24),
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
    int maxLines = 1,
    TextInputType? keyboardType,
    String? hintText,
    Function(String)? onChanged,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
      onChanged: onChanged,
      style: TextStyle(
        color: enabled ? Colors.black87 : Colors.grey.shade600,
        fontSize: 16,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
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
      ),
    );
  }

  Widget _buildCurrencySelector() {
    final currency = currencyTaxController.currencies.firstWhere(
      (c) => c["code"] == _selectedCurrency,
      orElse: () => currencyTaxController.currencies.firstWhere((c) => c["code"] == "USD"),
    );
    
    return InkWell(
      onTap: _showCurrencyPicker,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            // const Icon(Icons.currency_exchange, color: Color(0xFF667EEA)),
            // const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Currency",
                    style: TextStyle(
                      color: Color(0xFF667EEA),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  // Text(
                  //   "${currency['name']} (${_selectedCurrency})",
                  //   style: const TextStyle(
                  //     fontSize: 16,
                  //     color: Colors.black87,
                  //   ),
                  // ),
                ],
              ),
            ),
            Text(
              currency['symbol']!,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF667EEA),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  void _showCurrencyPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                "Select Currency",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: currencyTaxController.currencies.length,
                  itemBuilder: (context, index) {
                    final currency = currencyTaxController.currencies[index];
                    final isSelected = currency['code'] == _selectedCurrency;

                    return ListTile(
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF667EEA)
                              : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            currency['symbol']!,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: isSelected ? Colors.white : Colors.black87,
                            ),
                          ),
                        ),
                      ),
                      title: Text(
                        currency['name']!,
                        style: TextStyle(
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                          color: isSelected ? const Color(0xFF667EEA) : Colors.black87,
                        ),
                      ),
                      subtitle: Text(currency['code']!),
                      trailing: isSelected
                          ? const Icon(Icons.check, color: Color(0xFF667EEA))
                          : null,
                      onTap: () {
                        setState(() {
                          _selectedCurrency = currency['code']!;
                        });
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatInvoiceCurrency(double amount) {
    // Format currency without modifying controller state
    final currency = currencyTaxController.currencies.firstWhere(
      (c) => c["code"] == _selectedCurrency,
      orElse: () => currencyTaxController.currencies.firstWhere((c) => c["code"] == "USD"),
    );
    final symbol = currencyTaxController.showCurrencySymbol.value ? currency['symbol']! : '';

    // Format the number with separators
    String formattedAmount = amount.toStringAsFixed(currencyTaxController.decimalPlaces.value);

    // Split into whole and decimal parts
    List<String> parts = formattedAmount.split('.');
    String wholePart = parts[0];
    String decimalPart = parts.length > 1 ? parts[1] : '';

    // Add thousands separators
    String reversedWhole = wholePart.split('').reversed.join('');
    String formattedWhole = '';
    for (int i = 0; i < reversedWhole.length; i++) {
      if (i > 0 && i % 3 == 0) {
        formattedWhole += currencyTaxController.thousandsSeparator.value;
      }
      formattedWhole += reversedWhole[i];
    }
    formattedWhole = formattedWhole.split('').reversed.join('');

    // Combine parts
    String result = formattedWhole;
    if (currencyTaxController.decimalPlaces.value > 0 && decimalPart.isNotEmpty) {
      result += currencyTaxController.decimalSeparator.value + decimalPart;
    }

    // Add currency symbol
    if (currencyTaxController.currencyPosition.value == 'before') {
      return '$symbol$result';
    } else {
      return '$result $symbol';
    }
  }

  Widget _buildDateField(String label, DateTime date, Function(DateTime) onChanged) {
    return InkWell(
      onTap: () async {
        final selectedDate = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
        );
        if (selectedDate != null) {
          onChanged(selectedDate);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today, color: Color(0xFF667EEA)),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: const Color(0xFF667EEA),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  "${date.day}/${date.month}/${date.year}",
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _previewInvoice() {
    if (_formKey.currentState?.validate() ?? false) {
      final invoiceData = _createInvoiceData();

      switch(widget.invoiceType){
        case InvoiceType.cash:
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CashReceiptTemplate(invoiceData: invoiceData),
            ),
          );
          break;
        case InvoiceType.business:
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => BusinessInvoiceTemplate(invoiceData: invoiceData,isInvoice: false,),
            ),
          );
          break;
      }
    }
  }

  void _saveInvoice() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);

      final invoiceData = _createInvoiceData();
      final total = _calculateTotal();
      final subtotal = _calculateSubtotal();
      final tax = _calculateTax();

      // Prepare invoice data for Firebase
      final invoiceMap = {
        'invoiceNumber': invoiceData.invoiceNumber,
        'clientName': invoiceData.clientName,
        'clientEmail': invoiceData.clientEmail,
        'clientAddress': invoiceData.clientAddress,
        'companyName': invoiceData.companyName,
        'companyEmail': invoiceData.companyEmail,
        'companyAddress': invoiceData.companyAddress,
        'companyPhone': invoiceData.companyPhone,
        'invoiceDate': invoiceData.invoiceDate,
        'dueDate': invoiceData.dueDate,
        'paymentTerms': invoiceData.paymentTerms,
        'notes': invoiceData.notes,
        'taxRate': invoiceData.taxRate,
        'taxName': invoiceData.taxName,
        'currency': invoiceData.currency,
        'subtotal': subtotal,
        'tax': tax,
        'total': total,
        'amount': total, // For backward compatibility
        'status': _selectedStatus, // Use selected status
        'invoiceType': widget.invoiceType.toString().split('.').last,
        'items': invoiceData.items.map((item) => {
          'description': item.description,
          'details': item.details,
          'quantity': item.quantity,
          'rate': item.rate,
        }).toList(),
      };

      // If editing, include the invoice ID
      if (widget.invoiceId != null) {
        invoiceMap['id'] = widget.invoiceId!;
      }

      // Save to Firebase
      final success = await firebase_controller.saveInvoice(invoiceMap);

      setState(() => _isLoading = false);

      if (success) {
        // Show success snackbar
        Get.snackbar(
          'Success',
          'Invoice saved successfully!',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        // Generate and download PDF
        try {
          switch(widget.invoiceType){
            case InvoiceType.cash:
              final pdfDownloader = CashReceiptPDFDownloader(
                context: context,
                invoiceData: invoiceData,
              );
              await pdfDownloader.downloadPDF();
              // Navigate to preview after PDF download
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CashReceiptTemplate(invoiceData: invoiceData),
                ),
              );
              break;
            case InvoiceType.business:
              final pdfDownloader = BusinessInvoicePDFDownloader(
                context: context,
                invoiceData: invoiceData,
              );
              await pdfDownloader.downloadPDF();
              // Navigate to preview after PDF download
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BusinessInvoiceTemplate(invoiceData: invoiceData, isInvoice: false),
                ),
              );
              break;
          }
        } catch (e) {
          // Show error if PDF generation fails
          Get.snackbar(
            'Error',
            'Failed to generate PDF: $e',
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      } else {
        Get.snackbar(
          'Error',
          'Failed to save invoice',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    }
  }

  InvoiceData _createInvoiceData() {
    return InvoiceData(
      invoiceNumber: _invoiceNumberController.text,
      companyName: _companyNameController.text,
      companyEmail: _companyEmailController.text,
      companyAddress: _companyAddressController.text,
      companyPhone: _companyPhoneController.text,
      clientName: _clientNameController.text,
      clientEmail: _clientEmailController.text,
      clientAddress: _clientAddressController.text,
      invoiceDate: "${_invoiceDate.day}/${_invoiceDate.month}/${_invoiceDate.year}",
      dueDate: "${_dueDate.day}/${_dueDate.month}/${_dueDate.year}",
      paymentTerms: _paymentTermsController.text,
      notes: _notesController.text,
      taxRate: double.tryParse(_taxRateController.text) ?? 0.0,
      taxName: _taxNameController.text.isEmpty ? "Tax" : _taxNameController.text,
      currency: _selectedCurrency,
      items: _items,
    );
  }
}