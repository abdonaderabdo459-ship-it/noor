import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

const String _repo = 'abdonaderabdo459-ship-it/noor';

/// لو فيه إصدار أحدث على GitHub، يعرض على المستخدم ينزّله.
Future<void> checkForUpdate(BuildContext context) async {
  try {
    final http.Response response = await http
        .get(Uri.https('api.github.com', '/repos/$_repo/releases/latest'))
        .timeout(const Duration(seconds: 8));
    if (response.statusCode != 200) {
      return;
    }
    final Map<String, dynamic> data =
        jsonDecode(response.body) as Map<String, dynamic>;
    final int latest =
        int.tryParse((data['tag_name'] as String).split('-').last) ?? 0;
    final PackageInfo info = await PackageInfo.fromPlatform();
    final int current = int.tryParse(info.buildNumber) ?? 0;
    if (latest <= current || !context.mounted) {
      return;
    }
    final bool? accepted = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('فيه تحديث جديد'),
        content: const Text('نزّل الملف وافتحه علشان تحدّث البرنامج.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('بعدين'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('تحديث'),
          ),
        ],
      ),
    );
    if (accepted ?? false) {
      await launchUrl(
        Uri.https('github.com', '/$_repo/releases/latest/download/noor.apk'),
        mode: LaunchMode.externalApplication,
      );
    }
  } on Exception catch (error) {
    // بلا إنترنت: نكمل عادي.
    debugPrint('update check failed: $error');
  }
}