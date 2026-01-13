import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:invoice_maker/controllers/theme_controller.dart';
import 'package:invoice_maker/controllers/firebase_data_controller.dart';
import 'package:invoice_maker/screens/create_invoice.dart';
import 'package:invoice_maker/screens/settings/CreateInvoiceScreen.dart';
import 'package:invoice_maker/utils/invoice_type.dart';
import 'package:invoice_maker/widgets/card_wedgit.dart';
import 'package:invoice_maker/widgets/gradient_text.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:invoice_maker/models/InvoiceItem.dart';
import 'package:invoice_maker/models/invoice_data.dart';
import 'package:invoice_maker/widgets/cashReceiptTemplate.dart';
import 'package:invoice_maker/screens/settings/createBusinessInvoice/businessInvoiceTemplate.dart';

import '../themes/app_text_styles.dart';
import '../widgets/appbar.dart';
import '../utils/invoice_currency_formatter.dart';
import '../controllers/main_screen_controller.dart';
import '../widgets/invoice_card_widget.dart';

class InvoiceHomeScreen extends StatefulWidget {
  const InvoiceHomeScreen({super.key});

  @override
  State<InvoiceHomeScreen> createState() => _InvoiceHomeScreenState();
}

class _InvoiceHomeScreenState extends State<InvoiceHomeScreen> {
  final firebaseController = Get.find<FirebaseDataController>();

  @override
  void initState() {
    super.initState();
    // Load data when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      firebaseController.loadBusinessInfo();
      // Start listening to invoices for real-time updates
      firebaseController.startListeningToInvoices();
    });
  }

  String _formatCurrency(double amount, Map<String, dynamic>? invoice) {
    if (invoice != null) {
      final invoiceCurrency = invoice['currency'] as String?;
      return formatInvoiceCurrency(amount, invoiceCurrency);
    }
    // Fallback for dashboard stats (no specific invoice)
    return formatInvoiceCurrency(amount, null);
  }


  Color _getDarkerColor(Color color) {
    // Return a darker shade of the color
    return Color.fromRGBO(
      (color.red * 0.7).round().clamp(0, 255),
      (color.green * 0.7).round().clamp(0, 255),
      (color.blue * 0.7).round().clamp(0, 255),
      1.0,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(builder: (themeController) {
      // Use Obx to make it reactive to invoice changes
      return Obx(() {
        final stats = firebaseController.getDashboardStats();
        final recentInvoices = stats['recentInvoices'] as List;

      return Scaffold(
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {
            Get.to(() => const CreateInvoice());
          },
          backgroundColor: const Color(0xFF667EEA),
          foregroundColor: Colors.white,
          elevation: 8,
          extendedPadding: const EdgeInsets.symmetric(horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          icon: const Icon(
            Icons.add_circle_outline,
            size: 24,
          ),
          label: const Text(
            "Create Invoice",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ),
        backgroundColor: Colors.grey.shade100,
        body: RefreshIndicator(
          onRefresh: () async {
            await firebaseController.loadBusinessInfo();
            setState(() {});
          },
          child: ListView(
            children: [
              const Appbar(),
              const SizedBox(height: 8),

              // Quick Actions Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildQuickActionCard(
                        icon: Icons.receipt_long,
                        title: 'Cash Receipt',
                        color: Colors.blue,
                        onTap: () {
                          Get.to(() => CreateInvoiceScreen(invoiceType: InvoiceType.cash));
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildQuickActionCard(
                        icon: Icons.business,
                        title: 'Business Invoice',
                        color: Colors.purple,
                        onTap: () {
                          Get.to(() => CreateInvoiceScreen(invoiceType: InvoiceType.business));
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Statistics Cards Section - 2x2 Grid
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            icon: Icons.account_balance_wallet,
                            title: 'Total Revenue',
                            value: _formatCurrency(stats['totalRevenue'] as double? ?? 0.0, null),
                            gradient: [Colors.blue[600]!, Colors.blue[400]!],
                            iconColor: Colors.blue,
                            iconBg: Colors.blue.shade50,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildStatCard(
                            icon: Icons.check_circle,
                            title: 'Paid Invoices',
                            value: '${stats['paidInvoices'] ?? 0}',
                            subtitle: _formatCurrency(stats['totalPaidRevenue'] as double? ?? 0.0, null),
                            gradient: [Colors.green[600]!, Colors.green[400]!],
                            iconColor: Colors.green,
                            iconBg: Colors.green.shade50,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            icon: Icons.trending_up,
                            title: 'Paid This Month',
                            value: _formatCurrency(stats['paidThisMonth'] as double? ?? 0.0, null),
                            gradient: [Colors.teal[600]!, Colors.teal[400]!],
                            iconColor: Colors.teal,
                            iconBg: Colors.teal.shade50,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildStatCard(
                            icon: Icons.schedule,
                            title: 'Pending Invoices',
                            value: '${stats['pendingInvoices'] ?? 0}',
                            subtitle: stats['overdueInvoices'] != null && (stats['overdueInvoices'] as int) > 0
                                ? '${stats['overdueInvoices']} overdue'
                                : null,
                            gradient: [Colors.orange[600]!, Colors.orange[400]!],
                            iconColor: Colors.orange,
                            iconBg: Colors.orange.shade50,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Recent Invoices Section
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      offset: const Offset(0, 4),
                      blurRadius: 12,
                      spreadRadius: 0,
                    ),
                  ],
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF667EEA).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.receipt_long,
                                color: Color(0xFF667EEA),
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              "Recent Invoices",
                              style: AppTextStyles.heading1(Colors.black87).copyWith(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        TextButton.icon(
                          onPressed: () {
                            // Switch to Invoices tab (index 1) instead of navigating
                            final mainScreenController = Get.find<MainScreenController>();
                            mainScreenController.changeTab(1);
                          },
                          icon: const Icon(Icons.arrow_forward, size: 16),
                          label: const Text("See All"),
                          style: TextButton.styleFrom(

                            foregroundColor: const Color(0xFF667EEA),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    if (recentInvoices.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(
                                Icons.inbox_outlined,
                                size: 64,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                "No invoices yet",
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey[600],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "Create your first invoice to get started",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ...recentInvoices.map((invoice) => InvoiceCardWidget(
                        invoice: invoice,
                        onAction: _handleInvoiceAction,
                      )).toList(),
                  ],
                ),
              ),

              // Bottom padding for FAB
              const SizedBox(height: 100),
            ],
          ),
        ),
      );
      });
    });
  }

  Widget _buildQuickActionCard({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return HoverCard(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: color.withOpacity(0.3),
                width: 1.5,
              ),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 28),
                ),
                const SizedBox(height: 12),
                              Text(
                                title,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: _getDarkerColor(color),
                                ),
                                textAlign: TextAlign.center,
                              ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required List<Color> gradient,
    required Color iconColor,
    required Color iconBg,
    String? subtitle,
  }) {
    return HoverCard(
      hoverScale: 1.02,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              offset: const Offset(0, 4),
              blurRadius: 10,
              spreadRadius: 0,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 8),
            GradientText(
              text: value,
              gradient: LinearGradient(colors: gradient),
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _handleInvoiceAction(String action, Map<String, dynamic> invoice) {
    switch (action) {
      case 'view':
        _viewInvoiceDetails(invoice);
        break;
      case 'edit':
        _editInvoice(invoice);
        break;
      case 'duplicate':
        _duplicateInvoice(invoice);
        break;
      case 'download':
        _downloadInvoice(invoice);
        break;
      case 'change_status':
        _changeInvoiceStatus(invoice);
        break;
      case 'send':
        _sendInvoice(invoice);
        break;
      case 'delete':
        _deleteInvoice(invoice);
        break;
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
      Get.snackbar('Error', 'Failed to view invoice: $e');
    }
  }

  void _editInvoice(Map<String, dynamic> invoice) {
    try {
      final invoiceData = _convertToInvoiceData(invoice);
      final invoiceType = invoice['invoiceType'] == 'cash' 
          ? InvoiceType.cash 
          : InvoiceType.business;
      
      Get.to(() => CreateInvoiceScreen(
        invoiceType: invoiceType,
        initialInvoiceData: invoiceData,
        invoiceId: invoice['id'],
        initialStatus: invoice['status'] as String? ?? 'draft',
      ));
    } catch (e) {
      Get.snackbar('Error', 'Failed to edit invoice: $e');
    }
  }

  void _duplicateInvoice(Map<String, dynamic> invoice) {
    try {
      final invoiceData = _convertToInvoiceData(invoice);
      final invoiceType = invoice['invoiceType'] == 'cash' 
          ? InvoiceType.cash 
          : InvoiceType.business;
      
      final now = DateTime.now();
      final newInvoiceNumber = 'INV-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${now.millisecondsSinceEpoch.toString().substring(8)}';
      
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
        taxName: invoiceData.taxName,
        currency: invoiceData.currency,
        items: invoiceData.items,
      );

      Get.to(() => CreateInvoiceScreen(
        invoiceType: invoiceType,
        initialInvoiceData: duplicatedInvoiceData,
      ));
    } catch (e) {
      Get.snackbar('Error', 'Failed to duplicate invoice: $e');
    }
  }

  void _downloadInvoice(Map<String, dynamic> invoice) {
    Get.snackbar('Info', 'Download feature - navigate to invoice screen for full functionality');
  }

  void _changeInvoiceStatus(Map<String, dynamic> invoice) {
    final currentStatus = (invoice['status'] ?? 'draft').toString();
    final statusOptions = ['draft', 'pending', 'sent', 'paid'];
    
    Get.dialog(
      AlertDialog(
        title: const Text('Change Status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: statusOptions.map((status) {
            return ListTile(
              title: Text(status.toUpperCase()),
              selected: status == currentStatus,
              onTap: () {
                Get.back();
                firebaseController.updateInvoiceStatus(
                  invoice['id'],
                  status,
                );
                Get.snackbar('Success', 'Status updated');
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _sendInvoice(Map<String, dynamic> invoice) {
    Get.snackbar('Info', 'Send feature - navigate to invoice screen for full functionality');
  }

  void _deleteInvoice(Map<String, dynamic> invoice) {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete Invoice'),
        content: const Text('Are you sure you want to delete this invoice?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              firebaseController.deleteInvoice(invoice['id']);
              Get.snackbar('Success', 'Invoice deleted');
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  InvoiceData _convertToInvoiceData(Map<String, dynamic> invoice) {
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
      currency: invoice['currency'] as String? ?? "USD",
      items: items,
    );
  }

  String _formatDateForInvoice(dynamic date) {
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
      return "${dateTime.day}/${dateTime.month}/${dateTime.year}";
    } catch (e) {
      final now = DateTime.now();
      return "${now.day}/${now.month}/${now.year}";
    }
  }
}
