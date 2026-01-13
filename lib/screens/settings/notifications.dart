import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Notifications extends StatefulWidget {
  const Notifications({super.key});

  @override
  State<Notifications> createState() => _NotificationsState();
}

class _NotificationsState extends State<Notifications> {
  // Invoice Notifications (functional - can check and show in-app alerts)
  bool _invoiceOverdue = true;
  bool _paymentReminders = true;
  bool _backupComplete = true;

  // Notification Preferences (stored locally)
  bool _vibrationEnabled = true;
  bool _soundEnabled = true;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadNotificationSettings();
  }

  Future<void> _loadNotificationSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _invoiceOverdue = prefs.getBool('notif_invoice_overdue') ?? true;
      _paymentReminders = prefs.getBool('notif_payment_reminders') ?? true;
      _backupComplete = prefs.getBool('notif_backup_complete') ?? true;
      _vibrationEnabled = prefs.getBool('notif_vibration') ?? true;
      _soundEnabled = prefs.getBool('notif_sound') ?? true;
    });
  }

  Future<void> _saveNotificationSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notif_invoice_overdue', _invoiceOverdue);
    await prefs.setBool('notif_payment_reminders', _paymentReminders);
    await prefs.setBool('notif_backup_complete', _backupComplete);
    await prefs.setBool('notif_vibration', _vibrationEnabled);
    await prefs.setBool('notif_sound', _soundEnabled);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Notifications",
          style: TextStyle(
            color: Colors.black87,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF667EEA)))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Notification Overview Card
            _buildNotificationOverviewCard(),
            const SizedBox(height: 24),

            // Invoice Notifications Section
            _buildSectionCard(
              title: "Invoice Notifications",
              icon: Icons.receipt_long_outlined,
              children: [
                _buildSwitchTile(
                  icon: Icons.warning_outlined,
                  title: "Overdue Invoices",
                  subtitle: "Get notified when invoices become overdue",
                  value: _invoiceOverdue,
                  onChanged: (value) {
                    setState(() => _invoiceOverdue = value);
                    _saveNotificationSettings();
                  },
                ),
                const Divider(height: 1),
                _buildSwitchTile(
                  icon: Icons.schedule_outlined,
                  title: "Payment Reminders",
                  subtitle: "Reminders for upcoming payment due dates",
                  value: _paymentReminders,
                  onChanged: (value) {
                    setState(() => _paymentReminders = value);
                    _saveNotificationSettings();
                  },
                ),
              ],
            ),

            const SizedBox(height: 24),

            // System Notifications Section
            _buildSectionCard(
              title: "System Notifications",
              icon: Icons.settings_outlined,
              children: [
                _buildSwitchTile(
                  icon: Icons.backup_outlined,
                  title: "Backup Complete",
                  subtitle: "Notify when data backup is finished",
                  value: _backupComplete,
                  onChanged: (value) {
                    setState(() => _backupComplete = value);
                    _saveNotificationSettings();
                  },
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Notification Preferences Section
            _buildSectionCard(
              title: "Notification Preferences",
              icon: Icons.tune_outlined,
              children: [
                _buildSwitchTile(
              icon: Icons.volume_up_outlined,
                  title: "Sound",
                  subtitle: "Play sound for notifications",
                  value: _soundEnabled,
                  onChanged: (value) {
                    setState(() => _soundEnabled = value);
                    _saveNotificationSettings();
                  },
                ),
                const Divider(height: 1),
                _buildSwitchTile(
                  icon: Icons.vibration_outlined,
                  title: "Vibration",
                  subtitle: "Vibrate when receiving notifications",
                  value: _vibrationEnabled,
                  onChanged: (value) {
                    setState(() => _vibrationEnabled = value);
                    _saveNotificationSettings();
                  },
                ),
              ],
            ),

            const SizedBox(height: 100), // Bottom padding
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationOverviewCard() {
    int enabledCount = 0;
    if (_invoiceOverdue) enabledCount++;
    if (_paymentReminders) enabledCount++;
    if (_backupComplete) enabledCount++;

    return Container(
      width: double.infinity,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.notifications_active_outlined,
                color: Colors.white,
                size: 32,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Notification Settings",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "$enabledCount notification types enabled",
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
          const SizedBox(height: 20),
          Row(
            children: [
              _buildStatusIndicator("Overdue", _invoiceOverdue),
              const SizedBox(width: 16),
              _buildStatusIndicator("Reminders", _paymentReminders),
              const SizedBox(width: 16),
              _buildStatusIndicator("Backup", _backupComplete),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusIndicator(String label, bool isEnabled) {
    return Row(
      children: [
        Icon(
          isEnabled ? Icons.check_circle : Icons.cancel,
          color: isEnabled ? Colors.greenAccent : Colors.redAccent,
          size: 16,
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.9),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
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
      child: Column(
        children: [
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
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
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
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFF667EEA),
          ),
        ],
      ),
    );
  }
}
