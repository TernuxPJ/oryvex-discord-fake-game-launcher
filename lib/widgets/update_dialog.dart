import 'package:flutter/material.dart';

import '../models/game_entry.dart';
import '../theme/oryvex_theme.dart';

class UpdateDialog extends StatelessWidget {
  const UpdateDialog({
    super.key,
    required this.info,
    required this.onOpenUrl,
  });

  final UpdateInfo info;
  final ValueChanged<String> onOpenUrl;

  @override
  Widget build(BuildContext context) {
    final downloadUrl = info.installerUrl ?? info.portableZipUrl ?? info.htmlUrl;

    return AlertDialog(
      backgroundColor: OryvexColors.bgSurface,
      title: Row(
        children: [
          const Icon(
            Icons.system_update_alt_rounded,
            color: OryvexColors.cyanAccent,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Oryvex Update Available',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                Text(
                  '${info.tagName}  —  ${info.releaseName}',
                  style: OryvexTheme.mono(
                    fontSize: 11.5,
                    color: OryvexColors.skyLight,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460, maxHeight: 280),
        child: SingleChildScrollView(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: OryvexColors.bgBase,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: OryvexColors.borderMuted),
            ),
            child: SelectableText(
              info.releaseNotes.isEmpty
                  ? 'A newer automated GitHub Release is available for Oryvex Discord Fake Game Launcher.'
                  : info.releaseNotes,
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.5,
                color: OryvexColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Remind Later'),
        ),
        OutlinedButton(
          onPressed: () {
            onOpenUrl(info.htmlUrl);
            Navigator.of(context).pop();
          },
          style: OutlinedButton.styleFrom(
            foregroundColor: OryvexColors.skyLight,
            side: const BorderSide(color: OryvexColors.borderStrong),
          ),
          child: const Text('View Release'),
        ),
        ElevatedButton.icon(
          onPressed: () {
            onOpenUrl(downloadUrl);
            Navigator.of(context).pop();
          },
          icon: const Icon(Icons.download_rounded, size: 17),
          label: const Text('Download Update'),
          style: ElevatedButton.styleFrom(
            backgroundColor: OryvexColors.bluePrimary,
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }
}
