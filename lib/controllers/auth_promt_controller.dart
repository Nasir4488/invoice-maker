import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../widgets/auth_prompt_dialogs.dart';
import 'firebase_data_controller.dart';
class AuthPromptController extends GetxController {
  final FirebaseDataController _dataController = Get.find<FirebaseDataController>();

  // Tracking variables
  RxBool hasShownBackupPrompt = false.obs;
  RxInt promptsDismissed = 0.obs;
  Rx<DateTime> lastPromptShown = DateTime.now().obs;

  @override
  void onInit() {
    super.onInit();
    _loadPromptHistory();
  }

  // 🎯 STRATEGY 1: Value-Based Triggers (Best UX)
  void checkValueBasedTriggers() {
    final stats = _dataController.getDashboardStats();
    final invoiceCount = 04;

    // Trigger 1: First significant milestone
    if (invoiceCount >= 3 && !hasShownBackupPrompt.value) {
      _showBackupSuggestion(
        title: "Great Progress! 🎉",
        message: "You've created $invoiceCount invoices. Want to backup your data to never lose it?",
        context: "milestone_3_invoices",
      );
    }



    // Trigger 3: Usage pattern (weekly active user)
    else if (_isWeeklyActiveUser() && invoiceCount >= 5) {
      _showBackupSuggestion(
        title: "You're on fire! 🔥",
        message: "You're actively using Invoice Maker. Backup your $invoiceCount invoices to access from anywhere?",
        context: "weekly_active",
      );
    }
  }

  // Show backup suggestion dialog
  void _showBackupSuggestion({
    required String title,
    required String message,
    required String context,
  }) {
    if (_shouldShowPrompt()) {
      AuthPromptDialogs.showBackupSuggestion(
        title: title,
        message: message,
        onBackup: () => _handleBackupRequest(context),
        onMaybeLater: () => _handleMaybeLater(context),
        onNeverAsk: () => _handleNeverAsk(context),
      );

      _recordPromptShown(context);
    }
  }


  // Handle user responses
  void _handleBackupRequest(String context) {
    Get.back();
    _recordAction('backup_requested', context);
    Get.toNamed('/create-account');
  }

  void _handleMaybeLater(String context) {
    Get.back();
    promptsDismissed.value++;
    _recordAction('maybe_later', context);
    _scheduleNextReminder();
  }

  void _handleNeverAsk(String context) {
    Get.back();
    hasShownBackupPrompt.value = true;
    _recordAction('never_ask', context);
    _savePromptHistory();
  }

  void _handleIgnoreRisk(String urgency) {
    Get.back();
    _recordAction('ignore_risk', urgency);
  }

  // Smart scheduling
  void _scheduleNextReminder() {
    // Wait longer between prompts based on dismissal count
    final daysToWait = promptsDismissed.value * 3; // 3, 6, 9 days
    final nextPrompt = DateTime.now().add(Duration(days: daysToWait));

    lastPromptShown.value = nextPrompt;
    _savePromptHistory();
  }



  // Smart conditions
  bool _shouldShowPrompt() {
    // Don't spam user with prompts
    final hoursSinceLastPrompt = DateTime.now().difference(lastPromptShown.value).inHours;

    return hoursSinceLastPrompt >= 24 && // At least 24 hours between prompts
        promptsDismissed.value < 3 && // Max 3 dismissals
        !hasShownBackupPrompt.value; // Not permanently dismissed
  }

  bool _isWeeklyActiveUser() {
    // Check if user has used app in 3+ days this week
    // Implementation depends on your usage tracking
    return true; // Simplified for demo
  }

  // Analytics and persistence
  void _recordPromptShown(String context) {
    lastPromptShown.value = DateTime.now();
    _savePromptHistory();

    // Analytics
    print('Prompt shown: $context');
  }

  void _recordAction(String action, String context) {
    // Analytics tracking
    print('User action: $action, context: $context');
  }

  void _loadPromptHistory() async {
    final prefs = await SharedPreferences.getInstance();
    hasShownBackupPrompt.value = prefs.getBool('hasShownBackupPrompt') ?? false;
    promptsDismissed.value = prefs.getInt('promptsDismissed') ?? 0;

    final lastPromptMs = prefs.getInt('lastPromptShown');
    if (lastPromptMs != null) {
      lastPromptShown.value = DateTime.fromMillisecondsSinceEpoch(lastPromptMs);
    }
  }

  void _savePromptHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasShownBackupPrompt', hasShownBackupPrompt.value);
    await prefs.setInt('promptsDismissed', promptsDismissed.value);
    await prefs.setInt('lastPromptShown', lastPromptShown.value.millisecondsSinceEpoch);
  }
}

