import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme/mirror_colors.dart';
import '../../theme/mirror_text_styles.dart';
import '../../viewmodels/notification_prefs_viewmodel.dart';

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MirrorColors.paper,
      appBar: AppBar(
        backgroundColor: MirrorColors.paper,
        elevation: 0,
        foregroundColor: MirrorColors.ink,
        title: Text('Notifications', style: MirrorText.valueMedium(MirrorColors.ink)),
      ),
      body: SafeArea(
        child: Consumer<NotificationPrefsViewModel>(
          builder: (context, nudge, _) => Padding(
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                  decoration: BoxDecoration(color: MirrorColors.inkFaint, borderRadius: BorderRadius.circular(16)),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Daily nudge', style: MirrorText.valueMedium(MirrorColors.ink)),
                            const SizedBox(height: 4),
                            Text(
                              "One reminder while you're getting dressed. Nothing else.",
                              style: MirrorText.bodySmall(MirrorColors.inkSoft),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      GestureDetector(
                        onTap: nudge.toggle,
                        behavior: HitTestBehavior.opaque,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          curve: Curves.easeOut,
                          width: 46,
                          height: 28,
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: nudge.enabled ? MirrorColors.ink : MirrorColors.inkAlpha(0.2),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          alignment: nudge.enabled ? Alignment.centerRight : Alignment.centerLeft,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            curve: Curves.easeOut,
                            width: 22,
                            height: 22,
                            decoration: const BoxDecoration(color: MirrorColors.paper, shape: BoxShape.circle),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Material(
                  color: MirrorColors.inkFaint,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () async {
                      final picked = await showTimePicker(context: context, initialTime: nudge.time);
                      if (picked != null) nudge.setTime(picked);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text('Reminder time', style: MirrorText.valueMedium(MirrorColors.ink)),
                          ),
                          Text(nudge.timeLabel, style: MirrorText.body(MirrorColors.inkSoft)),
                          const SizedBox(width: 6),
                          Text('›', style: MirrorText.body(MirrorColors.inkAlpha(0.35))),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
