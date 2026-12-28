import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_version.dart';
import '../../core/update_checker.dart';

/// Shows the installed version and, when there is one, a link to the update.
class AppVersionFooter extends StatelessWidget {
  const AppVersionFooter({
    super.key,
    this.update,
    this.tagline = 'Built with care in Tunisia 🇹🇳',
  });

  final UpdateInfo? update;
  final String tagline;

  @override
  Widget build(BuildContext context) {
    final update = this.update;
    return Column(
      children: [
        if (update != null)
          TextButton.icon(
            // Always open the project's own release page, whatever address the
            // downloaded manifest contains.
            onPressed: () => unawaited(
              launchUrl(
                Uri.parse(UpdateChecker.releaseUrl),
                mode: LaunchMode.externalApplication,
              ),
            ),
            icon: const Icon(Icons.download_rounded, size: 18),
            label: Text('Get Baddel ${update.version}'),
          ),
        Text(
          'Baddel! v$appVersion  •  $tagline',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12, color: Color(0xFF829AB1)),
        ),
      ],
    );
  }
}
