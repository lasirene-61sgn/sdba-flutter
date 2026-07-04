import 'package:flutter_app/services/local_storage/shared_preference.dart';

class SafetyService {
  static final SafetyService _instance = SafetyService._internal();

  factory SafetyService() {
    return _instance;
  }

  SafetyService._internal();

  final SharedPreferencesHelper _prefs = SharedPreferencesHelper();

  // Keys
  static const String _blockedUsersKey = 'blocked_users';
  static const String _reportedContentKey = 'reported_content';

  // Get blocked users
  List<String> getBlockedUsers() {
    return _prefs.getStringList(_blockedUsersKey) ?? [];
  }

  // Block a user
  Future<void> blockUser(String userId) async {
    final blockedUsers = getBlockedUsers();
    if (!blockedUsers.contains(userId)) {
      blockedUsers.add(userId);
      await _prefs.setStringList(_blockedUsersKey, blockedUsers);
    }
  }

  // Check if user is blocked
  bool isUserBlocked(String userId) {
    return getBlockedUsers().contains(userId);
  }

  // Get reported content
  List<String> getReportedContent() {
    return _prefs.getStringList(_reportedContentKey) ?? [];
  }

  // Report content
  Future<void> reportContent(String contentId) async {
    final reportedContent = getReportedContent();
    if (!reportedContent.contains(contentId)) {
      reportedContent.add(contentId);
      await _prefs.setStringList(_reportedContentKey, reportedContent);
    }
  }

  // Check if content is reported
  bool isContentReported(String contentId) {
    return getReportedContent().contains(contentId);
  }
}
