import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../theme/app_colors.dart';
import '../services/log_service.dart';
import '../widgets/liquid_glass.dart';

class LogsScreen extends StatelessWidget {
  const LogsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final logService = Get.find<LogService>();

    return Scaffold(
      backgroundColor: context.bg,
      body: Column(
        children: [
          // ── Top bar ──────────────────────────────────
          GlassBar(
            child: Container(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top,
                left: 12,
                right: 12,
              ),
              child: SizedBox(
                height: 56,
                child: Row(
                  children: [
                    GlassIconButton(
                      icon: Icons.arrow_back_rounded,
                      size: 38,
                      onTap: () => Get.back(),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'App Logs',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: context.text,
                      ),
                    ),
                    const Spacer(),
                    // Copy all logs
                    GlassIconButton(
                      icon: Icons.copy_rounded,
                      size: 38,
                      tooltip: 'Copy all logs',
                      onTap: () {
                        final text = logService.exportAll();
                        Clipboard.setData(ClipboardData(text: text));
                        Get.snackbar(
                          'Copied',
                          'All logs copied to clipboard. Share on Telegram or GitHub!',
                          snackPosition: SnackPosition.BOTTOM,
                          duration: const Duration(seconds: 2),
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    // Clear logs
                    GlassIconButton(
                      icon: Icons.delete_outline_rounded,
                      size: 38,
                      color: AppColors.red,
                      tooltip: 'Clear logs',
                      onTap: () {
                        logService.clear();
                        Get.snackbar(
                          'Cleared',
                          'All logs cleared.',
                          snackPosition: SnackPosition.BOTTOM,
                          duration: const Duration(seconds: 1),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Filter chips ──────────────────────────────
          _FilterBar(),

          // ── Log list ──────────────────────────────────
          Expanded(
            child: Obx(() {
              final filter = _FilterBar._activeFilter.value;
              final allLogs = logService.logs.toList().reversed.toList();
              final filtered = filter == 'ALL'
                  ? allLogs
                  : allLogs.where((e) => e.level == filter).toList();

              if (filtered.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.article_outlined,
                        size: 48,
                        color: context.textD,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No logs yet.',
                        style: TextStyle(color: context.textD, fontSize: 14),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final entry = filtered[index];
                  return _LogTile(entry: entry);
                },
              );
            }),
          ),

          // ── Bottom share banner ──────────────────────
          Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              8,
              16,
              MediaQuery.of(context).padding.bottom + 12,
            ),
            child: LiquidGlass(
              radius: 20,
              padding: const EdgeInsets.all(12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    final text = logService.exportAll();
                    Clipboard.setData(ClipboardData(text: text));
                    Get.snackbar(
                      'Logs Copied!',
                      'Paste in Telegram or GitHub Issues to share with developers.',
                      snackPosition: SnackPosition.BOTTOM,
                      duration: const Duration(seconds: 3),
                    );
                  },
                  icon: const Icon(Icons.share_rounded, size: 18),
                  label: const Text('Copy Logs to Share'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Filter bar ──────────────────────────────────────────────
class _FilterBar extends StatelessWidget {
  static final _activeFilter = 'ALL'.obs;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Obx(
        () => ListView(
          scrollDirection: Axis.horizontal,
          children: [
            _chip(context, 'All', 'ALL'),
            _chip(context, 'Info', 'INFO'),
            _chip(context, 'Warnings', 'WARN'),
            _chip(context, 'Errors', 'ERROR'),
          ],
        ),
      ),
    );
  }

  Widget _chip(BuildContext context, String label, String value) {
    final selected = _activeFilter.value == value;
    final color = value == 'ERROR'
        ? AppColors.red
        : value == 'WARN'
        ? AppColors.orange
        : value == 'INFO'
        ? AppColors.green
        : AppColors.accent;

    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: selected ? color : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : const [],
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          color: selected ? Colors.white : context.textM,
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
      child: PressableScale(
        onTap: () => _activeFilter.value = value,
        child: selected
            ? pill
            : LiquidGlass(radius: 999, shadow: false, child: pill),
      ),
    );
  }
}

// ── Single log entry tile ─────────────────────────────────────
class _LogTile extends StatelessWidget {
  final LogEntry entry;
  const _LogTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    final Color levelColor;
    final IconData levelIcon;
    switch (entry.level) {
      case 'ERROR':
        levelColor = AppColors.red;
        levelIcon = Icons.error_outline_rounded;
        break;
      case 'WARN':
        levelColor = AppColors.orange;
        levelIcon = Icons.warning_amber_rounded;
        break;
      default:
        levelColor = AppColors.green;
        levelIcon = Icons.info_outline_rounded;
    }

    final time =
        '${entry.timestamp.hour.toString().padLeft(2, '0')}:'
        '${entry.timestamp.minute.toString().padLeft(2, '0')}:'
        '${entry.timestamp.second.toString().padLeft(2, '0')}';

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: context.bgPanel,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.border, width: 0.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(levelIcon, size: 14, color: levelColor),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      time,
                      style: TextStyle(
                        fontSize: 10,
                        color: context.textD,
                        fontFamily: 'monospace',
                      ),
                    ),
                    if (entry.source != null) ...[
                      const SizedBox(width: 6),
                      GlassPill(label: entry.source!, color: levelColor),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  entry.message,
                  style: TextStyle(
                    fontSize: 12,
                    color: context.text,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
