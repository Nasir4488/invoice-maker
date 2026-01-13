import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/ui_reminder_controller.dart';

class GentleReminderBanner extends StatelessWidget {
  final UIReminderController _reminderController = Get.find<UIReminderController>();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (!_reminderController.showGentleReminder.value) {
        return const SizedBox.shrink();
      }

      return Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue.shade50, Colors.purple.shade50],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.blue.shade200),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.lightbulb_outline,
              color: Color(0xFF667EEA),
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _reminderController.reminderMessage.value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                _reminderController.showBackupOptions();
              },
              child: const Text(
                "Backup",
                style: TextStyle(
                  color: Color(0xFF667EEA),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            IconButton(
              onPressed: () {
                _reminderController.hideGentleReminder();
              },
              icon: const Icon(Icons.close, size: 20),
            ),
          ],
        ),
      );
    });
  }
}