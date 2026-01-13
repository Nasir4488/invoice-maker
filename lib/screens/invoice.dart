import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:invoice_maker/controllers/firebase_data_controller.dart';
import 'package:invoice_maker/models/invoice_data.dart';
import 'package:invoice_maker/models/InvoiceItem.dart';
import 'package:invoice_maker/widgets/cashReceiptTemplate.dart';
import 'package:invoice_maker/screens/settings/createBusinessInvoice/businessInvoiceTemplate.dart';
import 'package:invoice_maker/screens/settings/createBusinessInvoice/download_business_invoice.dart';
import 'package:invoice_maker/screens/settings/createCashReceipt/downloadCashRecipt.dart';
import 'package:invoice_maker/utils/invoice_type.dart';
import 'package:invoice_maker/screens/settings/CreateInvoiceScreen.dart';
import 'package:invoice_maker/screens/create_invoice.dart';
import 'package:invoice_maker/utils/invoice_currency_formatter.dart';
import 'package:invoice_maker/widgets/invoice_card_widget.dart';

class Invoice extends StatefulWidget {
  const Invoice({super.key});

  @override
  State<Invoice> createState() => _InvoiceState();
}

class _InvoiceState extends State<Invoice> with TickerProviderStateMixin {
  late TabController _tabController;
  String _selectedFilter = "All";
  String _searchQuery = "";
  String _sortBy = "Date";
  bool _isListView = true;
  bool _isLoading = false;

  final List<String> _filterOptions = ["All", "Draft", "Sent", "Paid", "Pending", "Overdue"];
  final List<String> _sortOptions = ["Date", "Amount", "Client", "Status"];
  final firebaseController = Get.find<FirebaseDataController>();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _filterOptions.length, vsync: this);
    // Start listening to invoices for real-time updates
    WidgetsBinding.instance.addPostFrameCallback((_) {
      firebaseController.startListeningToInvoices();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final filteredInvoices = _getFilteredInvoices();

      return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: _buildAppBar(),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF667EEA)))
          : Column(
        children: [
          // Summary Cards
          _buildSummaryCards(),

          // Filter Tabs
          _buildFilterTabs(),

          // Search and Sort Bar
          _buildSearchSortBar(),

          // Invoice List
          Expanded(
            child: filteredInvoices.isEmpty
                ? _buildEmptyState()
                : _isListView
                ? _buildListView(filteredInvoices)
                : _buildGridView(filteredInvoices),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createNewInvoice,
        backgroundColor: const Color(0xFF667EEA),
        foregroundColor: Colors.white,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        icon: const Icon(Icons.add_circle_outline, size: 24),
        label: const Text(
          "New Invoice",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
    });
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      // leading: IconButton(
      //   icon: const Icon(Icons.arrow_back_ios, color: Colors.black87),
      //   onPressed: (){
      //     Navigator.push(
      //       context,
      //       MaterialPageRoute(builder: (context) => InvoiceHomeScreen()),
      //     );
      //
      //   }
      // ),


      title: const Text(
        "Invoices",
        style: TextStyle(
          color: Colors.black87,
          fontSize: 24,
          fontWeight: FontWeight.w700,
        ),
      ),
      actions: [
        IconButton(
          icon: Icon(
            _isListView ? Icons.grid_view_outlined : Icons.list_outlined,
            color: const Color(0xFF667EEA),
          ),
          onPressed: () {
            setState(() => _isListView = !_isListView);
          },
        ),
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, color: Colors.black87),
          onSelected: _handleMenuSelection,
          itemBuilder: (context) => [
            const PopupMenuItem(value: "export", child: Text("Export Data")),
            const PopupMenuItem(value: "import", child: Text("Import Data")),
            const PopupMenuItem(value: "settings", child: Text("Invoice Settings")),
            const PopupMenuItem(value: "templates", child: Text("Templates")),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryCards() {
    final stats = _calculateStats();

    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard(
              title: "Total Amount",
              value: "\$${stats['totalAmount'].toStringAsFixed(0)}",
              icon: Icons.account_balance_wallet_outlined,
              color: Colors.green,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              title: "Pending",
              value: "${stats['pendingCount']}",
              icon: Icons.schedule_outlined,
              color: Colors.orange,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              title: "Overdue",
              value: "${stats['overdueCount']}",
              icon: Icons.warning_outlined,
              color: Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            spreadRadius: 1,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs() {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        labelColor: const Color(0xFF667EEA),
        unselectedLabelColor: Colors.grey,
        indicatorColor: const Color(0xFF667EEA),
        labelStyle: const TextStyle(fontWeight: FontWeight.w600),
        tabs: _filterOptions.map((filter) {
          final count = _getFilterCount(filter);
          return Tab(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(filter),
                if (count > 0) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: filter == "All"
                          ? const Color(0xFF667EEA)
                          : _getStatusColor(filter).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      count.toString(),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: filter == "All" ? Colors.white : _getStatusColor(filter),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        }).toList(),
        onTap: (index) {
          setState(() => _selectedFilter = _filterOptions[index]);
        },
      ),
    );
  }

  Widget _buildSearchSortBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: "Search invoices...",
                prefixIcon: const Icon(Icons.search, color: Color(0xFF667EEA)),
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButton<String>(
              value: _sortBy,
              underline: const SizedBox(),
              icon: const Icon(Icons.sort, color: Color(0xFF667EEA)),
              items: _sortOptions.map((String option) {
                return DropdownMenuItem<String>(
                  value: option,
                  child: Text(option),
                );
              }).toList(),
              onChanged: (String? newValue) {
                if (newValue != null) {
                  setState(() => _sortBy = newValue);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListView(List<Map<String, dynamic>> invoices) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: invoices.length,
      itemBuilder: (context, index) {
        final invoice = invoices[index];
        return InvoiceCardWidget(
          invoice: invoice,
          onAction: _handleInvoiceAction,
        );
      },
    );
  }

  Widget _buildGridView(List<Map<String, dynamic>> invoices) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.8,
      ),
      itemCount: invoices.length,
      itemBuilder: (context, index) {
        final invoice = invoices[index];
        return _buildInvoiceGridCard(invoice);
      },
    );
  }


  Widget _buildInvoiceGridCard(Map<String, dynamic> invoice) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            spreadRadius: 1,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: () => _viewInvoiceDetails(invoice),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFF667EEA).withOpacity(0.1),
                  child: Text(
                    _getClientInitials((invoice['clientName'] ?? invoice['client'] ?? 'Unknown').toString()),
                    style: const TextStyle(
                      color: Color(0xFF667EEA),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Spacer(),
                _buildStatusChip((invoice['status'] ?? 'draft').toString()),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              (invoice['invoiceNumber'] ?? invoice['id'] ?? 'N/A').toString(),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              (invoice['clientName'] ?? invoice['client'] ?? 'Unknown Client').toString(),
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
            const Spacer(),
            Text(
              _formatCurrency((invoice['total'] ?? invoice['amount'] ?? 0).toDouble(), invoice),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "Due: ${_formatDate(invoice['dueDate'])}",
              style: TextStyle(
                fontSize: 12,
                color: _isOverdue(invoice['dueDate']) ? Colors.red : Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    final statusLabel = _getStatusLabel(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _getStatusColor(status).withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        statusLabel,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: _getStatusColor(status),
        ),
      ),
    );
  }

  String _getStatusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'draft':
        return 'Draft';
      case 'sent':
        return 'Sent';
      case 'pending':
        return 'Pending';
      case 'paid':
        return 'Paid';
      case 'overdue':
        return 'Overdue';
      default:
        return status;
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            "No invoices found",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Create your first invoice to get started",
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _createNewInvoice,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF667EEA),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text(
              "Create Invoice",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getFilteredInvoices() {
    final allInvoices = firebaseController.invoices;
    
    var filtered = allInvoices.where((invoice) {
      final status = (invoice['status'] ?? 'draft').toString();
      
      // Filter by status
      bool statusMatch = _selectedFilter == "All" || 
          status.toLowerCase() == _selectedFilter.toLowerCase() ||
          (_selectedFilter == "Sent" && (status.toLowerCase() == 'sent' || status.toLowerCase() == 'pending')) ||
          (_selectedFilter == "Pending" && status.toLowerCase() == 'pending');

      // Filter by search query
      final invoiceNumber = (invoice['invoiceNumber'] ?? invoice['id'] ?? '').toString();
      final clientName = (invoice['clientName'] ?? invoice['client'] ?? '').toString();
      bool searchMatch = _searchQuery.isEmpty ||
          invoiceNumber.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          clientName.toLowerCase().contains(_searchQuery.toLowerCase());

      return statusMatch && searchMatch;
    }).toList();

    // Sort invoices
    filtered.sort((a, b) {
      switch (_sortBy) {
        case "Amount":
          final amountA = (a['total'] ?? a['amount'] ?? 0).toDouble();
          final amountB = (b['total'] ?? b['amount'] ?? 0).toDouble();
          return amountB.compareTo(amountA);
        case "Client":
          final clientA = (a['clientName'] ?? a['client'] ?? '').toString();
          final clientB = (b['clientName'] ?? b['client'] ?? '').toString();
          return clientA.compareTo(clientB);
        case "Status":
          final statusA = (a['status'] ?? 'draft').toString();
          final statusB = (b['status'] ?? 'draft').toString();
          return statusA.compareTo(statusB);
        case "Date":
        default:
          final dateA = _parseDate(a['createdAt'] ?? a['invoiceDate'] ?? a['date']);
          final dateB = _parseDate(b['createdAt'] ?? b['invoiceDate'] ?? b['date']);
          return dateB.compareTo(dateA);
      }
    });

    return filtered;
  }

  String _formatCurrency(double amount, Map<String, dynamic> invoice) {
    final invoiceCurrency = invoice['currency'] as String?;
    return formatInvoiceCurrency(amount, invoiceCurrency);
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'N/A';
    try {
      DateTime dateTime;
      if (date is Timestamp) {
        dateTime = date.toDate();
      } else if (date is String) {
        if (date.contains('/')) {
          final parts = date.split('/');
          if (parts.length == 3) {
            dateTime = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
          } else {
            return date;
          }
        } else {
          dateTime = DateTime.parse(date);
        }
      } else {
        return 'N/A';
      }
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${months[dateTime.month - 1]} ${dateTime.day.toString().padLeft(2, '0')}, ${dateTime.year}';
    } catch (e) {
      return date.toString();
    }
  }

  String _getClientInitials(String clientName) {
    if (clientName.isEmpty) return '?';
    final words = clientName.trim().split(' ');
    if (words.length >= 2) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    }
    return clientName[0].toUpperCase();
  }

  DateTime _parseDate(dynamic date) {
    if (date == null) return DateTime(1970);
    try {
      if (date is Timestamp) {
        return date.toDate();
      } else if (date is String) {
        if (date.contains('/')) {
          final parts = date.split('/');
          if (parts.length == 3) {
            return DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
          }
        }
        return DateTime.parse(date);
      }
    } catch (e) {
      return DateTime(1970);
    }
    return DateTime(1970);
  }

  int _getItemsCount(dynamic items) {
    if (items == null) return 0;
    if (items is List) return items.length;
    if (items is int) return items;
    return 0;
  }

  Map<String, dynamic> _calculateStats() {
    final dashboardStats = firebaseController.getDashboardStats();
    return {
      "totalAmount": dashboardStats['totalRevenue'] ?? 0.0,
      "pendingCount": dashboardStats['pendingInvoices'] ?? 0,
      "overdueCount": dashboardStats['overdueInvoices'] ?? 0,
    };
  }

  int _getFilterCount(String filter) {
    final invoices = firebaseController.invoices;
    if (filter == "All") return invoices.length;
    return invoices.where((inv) {
      final status = (inv['status'] ?? 'draft').toString();
      if (filter == "Sent" || filter == "Pending") {
        return status.toLowerCase() == filter.toLowerCase() || 
               status.toLowerCase() == 'sent' && filter == "Sent" ||
               status.toLowerCase() == 'pending' && filter == "Pending";
      }
      return status.toLowerCase() == filter.toLowerCase();
    }).length;
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case "paid":
        return Colors.green;
      case "sent":
        return Colors.blue;
      case "pending":
        return Colors.orange;
      case "overdue":
        return Colors.red;
      case "draft":
        return Colors.grey;
      default:
        return const Color(0xFF667EEA);
    }
  }

  bool _isOverdue(dynamic dueDate) {
    if (dueDate == null) return false;
    try {
      DateTime dateTime;
      if (dueDate is Timestamp) {
        dateTime = dueDate.toDate();
      } else if (dueDate is String) {
        if (dueDate.contains('/')) {
          final parts = dueDate.split('/');
          if (parts.length == 3) {
            dateTime = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
          } else {
            return false;
          }
        } else {
          dateTime = DateTime.parse(dueDate);
        }
      } else {
        return false;
      }
      return dateTime.isBefore(DateTime.now());
    } catch (e) {
      return false;
    }
  }

  void _createNewInvoice() {
    // Navigate to create invoice screen
    Get.to(() => const CreateInvoice());
  }

  InvoiceData _convertToInvoiceData(Map<String, dynamic> invoice) {
    // Convert items from Firebase format to InvoiceItem list
    List<InvoiceItem> items = [];
    if (invoice['items'] != null && invoice['items'] is List) {
      items = (invoice['items'] as List).map((item) {
        return InvoiceItem(
          description: item['description'] ?? '',
          details: item['details'] ?? '',
          quantity: item['quantity'] ?? 0,
          rate: (item['rate'] ?? 0.0).toDouble(),
        );
      }).toList();
    }

    // Parse dates
    String invoiceDate = _formatDateForInvoice(invoice['invoiceDate'] ?? invoice['createdAt']);
    String dueDate = _formatDateForInvoice(invoice['dueDate']);

    return InvoiceData(
      invoiceNumber: invoice['invoiceNumber'] ?? invoice['id'] ?? 'N/A',
      companyName: invoice['companyName'] ?? '',
      companyEmail: invoice['companyEmail'] ?? '',
      companyAddress: invoice['companyAddress'] ?? '',
      companyPhone: invoice['companyPhone'] ?? '',
      clientName: invoice['clientName'] ?? invoice['client'] ?? '',
      clientEmail: invoice['clientEmail'] ?? '',
      clientAddress: invoice['clientAddress'] ?? '',
      invoiceDate: invoiceDate,
      dueDate: dueDate,
      paymentTerms: invoice['paymentTerms'] ?? '',
      notes: invoice['notes'] ?? '',
      taxRate: (invoice['taxRate'] ?? 0.0).toDouble(),
      taxName: invoice['taxName'] as String? ?? "Tax",
      currency: invoice['currency'] as String? ?? "", // Empty string means use default from settings
      items: items,
    );
  }

  String _formatDateForInvoice(dynamic date) {
    if (date == null) {
      final now = DateTime.now();
      return "${now.day}/${now.month}/${now.year}";
    }
    try {
      DateTime dateTime;
      if (date is Timestamp) {
        dateTime = date.toDate();
      } else if (date is String) {
        if (date.contains('/')) {
          return date; // Already in correct format
        }
        dateTime = DateTime.parse(date);
      } else {
        final now = DateTime.now();
        return "${now.day}/${now.month}/${now.year}";
      }
      return "${dateTime.day}/${dateTime.month}/${dateTime.year}";
    } catch (e) {
      final now = DateTime.now();
      return "${now.day}/${now.month}/${now.year}";
    }
  }

  void _viewInvoiceDetails(Map<String, dynamic> invoice) {
    try {
      final invoiceData = _convertToInvoiceData(invoice);
      final invoiceType = invoice['invoiceType'] ?? 'business';
      
      if (invoiceType == 'cash') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CashReceiptTemplate(invoiceData: invoiceData),
          ),
        );
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BusinessInvoiceTemplate(
              invoiceData: invoiceData,
              isInvoice: false,
            ),
          ),
        );
      }
    } catch (e) {
      _showSnackBar("Error viewing invoice: $e", isError: true);
    }
  }

  void _editInvoice(Map<String, dynamic> invoice) {
    try {
      final invoiceData = _convertToInvoiceData(invoice);
      final invoiceType = invoice['invoiceType'] == 'cash' 
          ? InvoiceType.cash 
          : InvoiceType.business;
      
      // Navigate to edit screen with invoice data
      Get.to(() => CreateInvoiceScreen(
        invoiceType: invoiceType,
        initialInvoiceData: invoiceData,
        invoiceId: invoice['id'],
        initialStatus: invoice['status'] as String? ?? 'draft',
      ));
    } catch (e) {
      _showSnackBar("Error editing invoice: $e", isError: true);
    }
  }

  void _duplicateInvoice(Map<String, dynamic> invoice) async {
    try {
      final invoiceData = _convertToInvoiceData(invoice);
      final invoiceType = invoice['invoiceType'] == 'cash' 
          ? InvoiceType.cash 
          : InvoiceType.business;
      
      // Generate new invoice number
      final now = DateTime.now();
      final newInvoiceNumber = 'INV-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${now.millisecondsSinceEpoch.toString().substring(8)}';
      
      // Create new invoice data with new number
      final duplicatedInvoiceData = InvoiceData(
        invoiceNumber: newInvoiceNumber,
        companyName: invoiceData.companyName,
        companyEmail: invoiceData.companyEmail,
        companyAddress: invoiceData.companyAddress,
        companyPhone: invoiceData.companyPhone,
        clientName: invoiceData.clientName,
        clientEmail: invoiceData.clientEmail,
        clientAddress: invoiceData.clientAddress,
        invoiceDate: "${now.day}/${now.month}/${now.year}",
        dueDate: invoiceData.dueDate,
        paymentTerms: invoiceData.paymentTerms,
        notes: invoiceData.notes,
        taxRate: invoiceData.taxRate,
        items: invoiceData.items,
      );

      // Navigate to create screen with duplicated data
      Get.to(() => CreateInvoiceScreen(
        invoiceType: invoiceType,
        initialInvoiceData: duplicatedInvoiceData,
      ));
      
      _showSnackBar("Invoice duplicated. Edit and save to create new invoice.");
    } catch (e) {
      _showSnackBar("Error duplicating invoice: $e", isError: true);
    }
  }

  Future<void> _downloadInvoicePDF(Map<String, dynamic> invoice) async {
    try {
      final invoiceData = _convertToInvoiceData(invoice);
      final invoiceType = invoice['invoiceType'] ?? 'business';
      
      if (invoiceType == 'cash') {
        final pdfDownloader = CashReceiptPDFDownloader(
          context: context,
          invoiceData: invoiceData,
        );
        await pdfDownloader.downloadPDF();
      } else {
        final pdfDownloader = BusinessInvoicePDFDownloader(
          context: context,
          invoiceData: invoiceData,
        );
        await pdfDownloader.downloadPDF();
      }
      
      _showSnackBar("PDF downloaded successfully");
    } catch (e) {
      _showSnackBar("Error downloading PDF: $e", isError: true);
    }
  }

  void _handleInvoiceAction(String action, Map<String, dynamic> invoice) {
    switch (action) {
      case "view":
        _viewInvoiceDetails(invoice);
        break;
      case "change_status":
        _showChangeStatusDialog(invoice);
        break;
      case "edit":
        _editInvoice(invoice);
        break;
      case "duplicate":
        _duplicateInvoice(invoice);
        break;
      case "send":
        _showSnackBar("Send functionality coming soon");
        break;
      case "download":
        _downloadInvoicePDF(invoice);
        break;
      case "delete":
        _showDeleteConfirmation(invoice);
        break;
    }
  }

  void _showChangeStatusDialog(Map<String, dynamic> invoice) {
    final currentStatus = (invoice['status'] ?? 'draft').toString().toLowerCase();
    String? selectedStatus = currentStatus;
    
    final statusOptions = [
      {'value': 'draft', 'label': 'Draft', 'icon': Icons.edit_outlined, 'color': Colors.grey},
      {'value': 'sent', 'label': 'Sent', 'icon': Icons.send_outlined, 'color': Colors.blue},
      {'value': 'pending', 'label': 'Pending', 'icon': Icons.schedule_outlined, 'color': Colors.orange},
      {'value': 'paid', 'label': 'Paid', 'icon': Icons.check_circle_outline, 'color': Colors.green},
      {'value': 'overdue', 'label': 'Overdue', 'icon': Icons.warning_amber_outlined, 'color': Colors.red},
    ];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(Icons.info_outline, color: const Color(0xFF667EEA)),
              const SizedBox(width: 8),
              const Text("Change Invoice Status"),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Invoice: ${invoice['id'] ?? invoice['invoiceNumber'] ?? 'N/A'}",
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 20),
              ...statusOptions.map((status) {
                final isSelected = selectedStatus == status['value'];
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    onTap: () {
                      setDialogState(() {
                        selectedStatus = status['value'] as String;
                      });
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isSelected 
                            ? (status['color'] as Color).withOpacity(0.1)
                            : Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected 
                              ? status['color'] as Color
                              : Colors.grey.shade300,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            status['icon'] as IconData,
                            color: status['color'] as Color,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            status['label'] as String,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                              color: Colors.black87,
                            ),
                          ),
                          const Spacer(),
                          if (isSelected)
                            Icon(
                              Icons.check_circle,
                              color: status['color'] as Color,
                              size: 20,
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
              if (selectedStatus == 'paid')
                Container(
                  margin: const EdgeInsets.only(top: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.green[700], size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "Payment date will be set to today",
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.green[700],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                if (selectedStatus != null && selectedStatus != currentStatus) {
                  Navigator.pop(context);
                  await _updateInvoiceStatus(invoice, selectedStatus!);
                } else {
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF667EEA),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text("Update Status"),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _updateInvoiceStatus(Map<String, dynamic> invoice, String newStatus) async {
    final invoiceId = invoice['id'];
    if (invoiceId == null) {
      _showSnackBar("Error: Invoice ID not found", isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final success = await firebaseController.updateInvoiceStatus(
        invoiceId,
        newStatus,
        datePaid: newStatus == 'paid' ? DateTime.now() : null,
      );

      if (success) {
        _showSnackBar("Status updated to ${newStatus.toUpperCase()}");
        // Update local invoice data
        invoice['status'] = newStatus;
        if (newStatus == 'paid') {
          invoice['datePaid'] = DateTime.now();
        }
        setState(() {});
      } else {
        _showSnackBar("Failed to update status", isError: true);
      }
    } catch (e) {
      _showSnackBar("Error: $e", isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _handleMenuSelection(String selection) {
    switch (selection) {
      case "export":
        _showSnackBar("Export invoice data");
        break;
      case "import":
        _showSnackBar("Import invoice data");
        break;
      case "settings":
        _showSnackBar("Open invoice settings");
        break;
      case "templates":
        _showSnackBar("Manage templates");
        break;
    }
  }

  void _showDeleteConfirmation(Map<String, dynamic> invoice) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Delete Invoice"),
        content: Text("Are you sure you want to delete ${invoice['invoiceNumber'] ?? invoice['id'] ?? 'this invoice'}? This action cannot be undone."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final invoiceId = invoice['id'];
              if (invoiceId != null) {
                final success = await firebaseController.deleteInvoice(invoiceId);
                if (success) {
                  _showSnackBar("Invoice deleted successfully");
                } else {
                  _showSnackBar("Failed to delete invoice", isError: true);
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Delete", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : const Color(0xFF667EEA),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}