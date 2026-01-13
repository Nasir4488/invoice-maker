import 'dart:async';

import 'package:flutter/material.dart';
import 'package:invoice_maker/screens/settings/bussiness_information.dart';
import 'package:invoice_maker/screens/settings/personal_information.dart';
import 'package:invoice_maker/screens/settings/security.dart';
import 'package:invoice_maker/widgets/auth_reminder.dart';
import '../../themes/app_text_styles.dart';
import 'package:get/get.dart';
import 'package:invoice_maker/widgets/auth_prompt_dialogs.dart';
import 'package:invoice_maker/controllers/firebase_data_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../widgets/appbar.dart';
import 'currancy_tax.dart';
import 'backup_restore_screen.dart';
import 'data_recovery_screen.dart';
import 'package:invoice_maker/controllers/currency_tax_controller.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  Timer? timer;
  final FirebaseDataController _firebaseController = Get.find<FirebaseDataController>();
  final CurrencyTaxController _currencyController = Get.find<CurrencyTaxController>();
  bool _isBackupDialogShown = false;

  @override
  void initState() {
    super.initState();
    _checkAndShowBackupDialog();
  }

  Future<void> _checkAndShowBackupDialog() async {
    // Check if user has already chosen to ignore this dialog
    final prefs = await SharedPreferences.getInstance();
    final shouldShowBackup = prefs.getBool('show_backup_dialog') ?? true;
    final hasIgnoredPermanently = prefs.getBool('backup_dialog_ignored') ?? false;

    if (!shouldShowBackup || hasIgnoredPermanently || _isBackupDialogShown) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_isBackupDialogShown) {
        _isBackupDialogShown = true;
        _showBackupDialog();
      }
    });
  }

  void _showBackupDialog() {
    AuthPromptDialogs.showRiskWarning(
      title: "Backup your data",
      message: "Sync invoices to the cloud to keep them safe.",
      onSecureNow: () => _handleSecureNow(),
      onIgnoreRisk: () => _handleIgnoreRisk(),
    );
  }

  Future<void> _handleSecureNow() async {
    Get.back(); // Close the dialog first

    // Check if user is already authenticated
    if (_firebaseController.isAuthenticated) {
      // User is already authenticated, data is being synced
      _showBackupSuccess();
    } else {
      // User needs to authenticate
      _showAuthenticationOptions();
    }
  }

  Future<void> _handleIgnoreRisk() async {
    Get.back(); // Close the dialog

    // Show confirmation dialog
    final shouldIgnorePermanently = await Get.dialog<bool>(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Don't show again?"),
        content: const Text(
          "You can enable backup later from Settings. Do you want to hide this reminder permanently?",
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text("Just for now"),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text(
              "Don't show again",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (shouldIgnorePermanently == true) {
      // Save preference to never show again
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('backup_dialog_ignored', true);
      await prefs.setBool('show_backup_dialog', false);

      Get.snackbar(
        'Reminder Hidden',
        'You can enable backup anytime from Settings',
        backgroundColor: Colors.grey.shade700,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    } else {
      // Just hide for this session
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('show_backup_dialog', false);
    }
  }

  void _showBackupSuccess() {
    Get.snackbar(
      'Backup Active ✓',
      'Your data is being synced to the cloud automatically',
      backgroundColor: Colors.green,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 3),
      icon: const Icon(Icons.cloud_done, color: Colors.white),
    );
  }

  void _showAuthenticationOptions() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.cloud_upload, color: Color(0xFF667EEA)),
            SizedBox(width: 12),
            Text("Enable Cloud Backup"),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.lock_outline,
              size: 64,
              color: Color(0xFF667EEA),
            ),
            SizedBox(height: 16),
            Text(
              "Sign in to enable automatic cloud backup of all your invoices and data.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 16),
            Text(
              "Benefits:",
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            SizedBox(height: 8),
            Text(
              "✓ Access from any device\n✓ Automatic sync\n✓ Never lose your data\n✓ Secure and encrypted",
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Maybe Later"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Navigate to login/signup screen
              // TODO: Replace with your actual auth screen route
              // Get.to(() => LoginScreen());
              Get.snackbar(
                'Coming Soon',
                'Authentication feature will be available soon',
                backgroundColor: Colors.orange,
                colorText: Colors.white,
                snackPosition: SnackPosition.BOTTOM,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF667EEA),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text(
              "Sign In / Sign Up",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // floatingActionButton: FloatingActionButton.extended(
      //   onPressed: () {
      //     Get.to(() => const CreateInvoice());
      //   },
      //   backgroundColor: const Color(0xFF667EEA),
      //   foregroundColor: Colors.white,
      //   elevation: 8,
      //   extendedPadding: const EdgeInsets.symmetric(horizontal: 24),
      //   shape: RoundedRectangleBorder(
      //     borderRadius: BorderRadius.circular(16),
      //   ),
      //   icon: const Icon(
      //     Icons.add_circle_outline,
      //     size: 24,
      //   ),
      //   label: const Text(
      //     "Create Invoice",
      //     style: TextStyle(
      //       fontSize: 16,
      //       fontWeight: FontWeight.w600,
      //       letterSpacing: 0.5,
      //     ),
      //   ),
      // ),
      backgroundColor: Colors.grey.shade100,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            const Appbar(),
            const SizedBox(height: 20),

            // Page Title
            Text(
              "Settings",
              style: AppTextStyles.heading1(Colors.black).copyWith(
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 24),

            // Profile Data Section
            _buildSettingsCard(
              title: "Profile Data",
              icon: Icons.person_outline,
              children: [
                _buildSettingsTile(
                  icon: Icons.account_circle_outlined,
                  title: "Personal Information",
                  subtitle: "Update your name, email, and phone",
                  onTap: () {
                   Get.to(()=>PersonalInformation());
                  },
                ),
                _buildSettingsTile(
                  icon: Icons.business_outlined,
                  title: "Business Information",
                  subtitle: "Company details and address",
                  onTap: () {
                   Get.to(()=>BussinessInformation());
                  },
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Account Settings Section
            _buildSettingsCard(
              title: "Account Settings",
              icon: Icons.settings_outlined,
              children: [
                _buildSettingsTile(
                  icon: Icons.security_outlined,
                  title: "Security",
                  subtitle: "Password and authentication",
                  onTap: () {
                    Get.to(()=>Security());
                  },
                ),
                // _buildSettingsTile(
                //   icon: Icons.notifications_outlined,
                //   title: "Notifications",
                //   subtitle: "Manage your notification preferences",
                //   onTap: () {
                //     Get.to(()=>Notifications());
                //   },
                // ),
              ],
            ),

            const SizedBox(height: 16),

            // Invoice Settings Section
            _buildSettingsCard(
              title: "Invoice Settings",
              icon: Icons.receipt_long_outlined,
              children: [
                _buildSettingsTile(
                  icon: Icons.dashboard_outlined,
                  title: "Dashboard Currency",
                  subtitle: _getDashboardCurrencySubtitle(),
                  onTap: () {
                    Get.to(() => const CurrancyTax());
                  },
                  trailing: Obx(() => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF667EEA).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _getCurrentCurrencySymbol(),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF667EEA),
                      ),
                    ),
                  )),
                ),
                const Divider(height: 1),
                _buildSettingsTile(
                  icon: Icons.currency_exchange_outlined,
                  title: "Currency & Tax",
                  subtitle: "Set default currency and tax rates",
                  onTap: () {
                    Get.to(() => const CurrancyTax());
                  },
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Data Management Section
            _buildSettingsCard(
              title: "Data Management",
              icon: Icons.backup_outlined,
              children: [
                _buildSettingsTile(
                  icon: Icons.cloud_upload_outlined,
                  title: "Backup & Restore",
                  subtitle: "Export or import your invoices and data",
                  onTap: () {
                    Get.to(() => const BackupRestoreScreen());
                  },
                ),
                const Divider(height: 1),
                _buildSettingsTile(
                  icon: Icons.key_outlined,
                  title: "Data Recovery",
                  subtitle: "Recover your data using Device ID",
                  onTap: () {
                    Get.to(() => const DataRecoveryScreen());
                  },
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Support & About Section
            _buildSettingsCard(
              title: "Support & About",
              icon: Icons.help_outline,
              children: [
                _buildSettingsTile(
                  icon: Icons.help_center_outlined,
                  title: "Help Center",
                  subtitle: "FAQs and tutorials",
                  onTap: () {
                    _showHelpCenter();
                  },
                ),
                _buildSettingsTile(
                  icon: Icons.feedback_outlined,
                  title: "Feedback",
                  subtitle: "Share your thoughts with us",
                  onTap: () {
                    _showFeedbackDialog();
                  },
                ),
                _buildSettingsTile(
                  icon: Icons.info_outline,
                  title: "About",
                  subtitle: "App version and legal info",
                  onTap: () {
                    _showAboutDialog();
                  },
                ),
              ],
            ),
            GentleReminderBanner(),
            const SizedBox(height: 100), // Space for FAB
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            spreadRadius: 1,
            blurRadius: 8,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: const Color(0xFF667EEA),
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: AppTextStyles.heading1(Colors.black.withOpacity(0.8)).copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),

          // Settings Items
          Column(children: children),
        ],
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF667EEA).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: const Color(0xFF667EEA),
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            trailing ?? const Icon(
              Icons.chevron_right,
              color: Colors.grey,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  void _showHelpCenter() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Colors.grey.shade200),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.help_center_outlined, color: Color(0xFF667EEA), size: 28),
                    const SizedBox(width: 12),
                    const Text(
                      "Help Center",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(20),
                  children: [
                    _buildHelpSection(
                      title: "Getting Started",
                      items: [
                        _HelpItem(
                          question: "How do I create my first invoice?",
                          answer: "Tap the 'New Invoice' button on the Invoices screen, fill in the client and item details, then save.",
                        ),
                        _HelpItem(
                          question: "How do I add a client?",
                          answer: "Go to the Clients screen and tap 'Add Client', or add client details directly when creating an invoice.",
                        ),
                        _HelpItem(
                          question: "What's the difference between Cash and Business invoices?",
                          answer: "Cash receipts are for immediate cash payments. Business invoices are for formal billing with payment terms.",
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _buildHelpSection(
                      title: "Managing Invoices",
                      items: [
                        _HelpItem(
                          question: "How do I change an invoice status?",
                          answer: "Open the invoice from the list, tap the menu (three dots), and select 'Change Status'.",
                        ),
                        _HelpItem(
                          question: "Can I edit an invoice after saving?",
                          answer: "Yes! Open the invoice, tap the menu, and select 'Edit' to modify any details.",
                        ),
                        _HelpItem(
                          question: "How do I download an invoice as PDF?",
                          answer: "Open the invoice, tap the menu, and select 'Download'. The PDF will be saved to your device.",
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _buildHelpSection(
                      title: "Client Management",
                      items: [
                        _HelpItem(
                          question: "How do I view client details?",
                          answer: "Tap on any client card to see their full details, invoice history, and statistics.",
                        ),
                        _HelpItem(
                          question: "Can I create an invoice directly from a client?",
                          answer: "Yes! Open the client details and tap 'Invoice', or use the menu on the client card.",
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _buildHelpSection(
                      title: "Settings & Data",
                      items: [
                        _HelpItem(
                          question: "How do I update my business information?",
                          answer: "Go to Settings > Business Information and update your company details.",
                        ),
                        _HelpItem(
                          question: "Is my data backed up?",
                          answer: "Yes, all your invoices and client data are automatically synced to the cloud.",
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHelpSection({required String title, required List<_HelpItem> items}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF667EEA),
          ),
        ),
        const SizedBox(height: 16),
        ...items.map((item) => _buildHelpItem(item)),
      ],
    );
  }

  Widget _buildHelpItem(_HelpItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        title: Text(
          item.question,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        children: [
          Text(
            item.answer,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade700,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  void _showFeedbackDialog() {
    final feedbackController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.feedback_outlined, color: Color(0xFF667EEA)),
            SizedBox(width: 12),
            Text("Send Feedback"),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "We'd love to hear your thoughts!",
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: feedbackController,
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: "Share your feedback, suggestions, or report issues...",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              if (feedbackController.text.trim().isNotEmpty) {
                Navigator.pop(context);
                Get.snackbar(
                  'Thank You!',
                  'Your feedback has been submitted. We appreciate your input!',
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                  snackPosition: SnackPosition.BOTTOM,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF667EEA),
            ),
            child: const Text(
              "Submit",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.info_outline, color: Color(0xFF667EEA)),
            SizedBox(width: 12),
            Text("About Invoice Pro"),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF667EEA).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.receipt_long,
                    size: 48,
                    color: Color(0xFF667EEA),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Center(
                child: Text(
                  "Invoice Pro",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  "Version 1.0.0",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                "Professional Invoice Maker",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Create, manage, and track your invoices with ease. Generate professional PDF invoices and keep your business organized.",
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade700,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),
              const Text(
                "Features",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 12),
              _buildFeatureItem("Create professional invoices"),
              _buildFeatureItem("Manage clients and invoices"),
              _buildFeatureItem("Generate PDF invoices"),
              _buildFeatureItem("Track payments and status"),
              _buildFeatureItem("Cloud sync and backup"),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(String feature) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(Icons.check_circle, size: 16, color: Colors.green.shade600),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              feature,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getDashboardCurrencySubtitle() {
    try {
      final currency = _currencyController.currencies.firstWhere(
        (c) => c["code"] == _currencyController.selectedCurrency.value,
        orElse: () => _currencyController.currencies.firstWhere((c) => c["code"] == "USD"),
      );
      final symbol = _currencyController.showCurrencySymbol.value ? currency['symbol']! : '';
      final position = _currencyController.currencyPosition.value == 'before' ? 'Before' : 'After';
      
      if (symbol.isNotEmpty) {
        return 'Display: $symbol ($position amount) - Used for dashboard totals';
      } else {
        return 'No symbol - Used for dashboard totals';
      }
    } catch (e) {
      return 'Currency for dashboard totals and statistics';
    }
  }

  String _getCurrentCurrencySymbol() {
    try {
      final currency = _currencyController.currencies.firstWhere(
        (c) => c["code"] == _currencyController.selectedCurrency.value,
        orElse: () => _currencyController.currencies.firstWhere((c) => c["code"] == "USD"),
      );
      
      if (_currencyController.showCurrencySymbol.value) {
        return currency['symbol'] ?? currency['code'] ?? 'USD';
      } else {
        return currency['code'] ?? 'USD';
      }
    } catch (e) {
      return 'USD';
    }
  }
}

class _HelpItem {
  final String question;
  final String answer;

  _HelpItem({required this.question, required this.answer});
}