import 'package:get/get.dart';
import 'package:invoice_maker/widgets/auth_prompt_dialogs.dart';
import 'package:invoice_maker/screens/settings/backup_restore_screen.dart';

import 'firebase_data_controller.dart';

class UIReminderController extends GetxController {
  RxBool showGentleReminder = true.obs;
  RxString reminderMessage = "".obs;
  RxBool _hasShownThisSession = false.obs;

  void enableGentleReminders() {
    if (_hasShownThisSession.value) return;

    int invoiceCount = 0;
    try {
      final dataCtrl = Get.find<FirebaseDataController>();
      invoiceCount = dataCtrl.invoices.length;
    } catch (_) {
      // Controller not ready; skip showing for now
      return;
    }

    showGentleReminder.value = true;
    reminderMessage.value = "💡 Tip: Backup your $invoiceCount invoices to access them anywhere";
    _hasShownThisSession.value = true;
  }

  void hideGentleReminder() {
    showGentleReminder.value = false;
  }

  void showBackupOptions() {
    final dataCtrl = Get.find<FirebaseDataController>();
    
    if (dataCtrl.isAuthenticated) {
      // User is authenticated, show backup/restore screen
      Get.to(() => const BackupRestoreScreen());
    } else {
      // Show backup dialog from settings
      AuthPromptDialogs.showRiskWarning(
        title: "Backup your data",
        message: "Export your invoices to a file to keep them safe.",
        onSecureNow: () {
          Get.back();
          Get.to(() => const BackupRestoreScreen());
        },
        onIgnoreRisk: () => Get.back(),
      );
    }
  }
}
