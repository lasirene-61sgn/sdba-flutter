import 'package:flutter/material.dart';
import 'package:flutter_app/services/safety_service.dart';

class SafetyHelper {
  static void showReportDialog(BuildContext context, String contentId, String contentType) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Report Content'),
          content: const Text('Are you sure you want to report this content? It will be reviewed within 24 hours.'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Report', style: TextStyle(color: Colors.red)),
              onPressed: () async {
                await SafetyService().reportContent(contentId);
                if (context.mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Content reported successfully.')),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  static void showBlockDialog(BuildContext context, String userId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Block User'),
          content: const Text('Are you sure you want to block this user? You will no longer see their content.'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Block', style: TextStyle(color: Colors.red)),
              onPressed: () async {
                await SafetyService().blockUser(userId);
                if (context.mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('User blocked successfully.')),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }
}
