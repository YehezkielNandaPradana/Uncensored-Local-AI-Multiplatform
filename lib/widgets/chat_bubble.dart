import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:get/get.dart';

import '../theme/app_colors.dart';
import '../models/message_model.dart';
import '../services/llm_service.dart';
import 'liquid_glass.dart';

/// iMessage-style bubbles: user messages are solid iOS-blue on the right,
/// AI replies sit in white / charcoal cards on the left.
class ChatBubble extends StatelessWidget {
  final MessageModel message;

  /// If true, this is the last AI message and we show speed info
  final bool showSpeed;

  const ChatBubble({super.key, required this.message, this.showSpeed = false});

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final width = MediaQuery.of(context).size.width;
    final isSmall = width < 600;
    final hPad = isSmall ? 16.0 : 24.0;
    final maxBubbleWidth = width * (isSmall ? 0.80 : 0.72);

    return Padding(
          padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 3),
          child: Align(
            alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxBubbleWidth),
              child: isUser
                  ? _buildUserBubble(context)
                  : _buildAiBubble(context),
            ),
          ),
        )
        .animate()
        .fadeIn(duration: 200.ms)
        .slideY(begin: 0.05, duration: 240.ms, curve: Curves.easeOutCubic);
  }

  Widget _buildUserBubble(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: context.accent,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(6),
        ),
        boxShadow: [
          BoxShadow(
            color: context.accent.withValues(alpha: 0.15),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: SelectableText(
        message.content,
        style: const TextStyle(fontSize: 15, color: Colors.white, height: 1.45),
      ),
    );
  }

  Widget _buildAiBubble(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: context.bgMsgAi,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
          bottomLeft: Radius.circular(6),
          bottomRight: Radius.circular(20),
        ),
        border: Border.all(color: context.border, width: 0.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: context.isDark ? 0.25 : 0.04),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MarkdownBody(
            data: message.content,
            selectable: true,
            styleSheet: MarkdownStyleSheet(
              p: TextStyle(fontSize: 15, color: context.text, height: 1.55),
              h1: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: context.text,
              ),
              h2: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: context.text,
              ),
              h3: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: context.text,
              ),
              a: TextStyle(
                color: context.accent,
                decoration: TextDecoration.none,
              ),
              code: TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
                color: context.text,
                backgroundColor: context.isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : Colors.black.withValues(alpha: 0.05),
              ),
              codeblockDecoration: BoxDecoration(
                color: context.isDark
                    ? AppColors.darkBg
                    : const Color(0xFFEEF2F8),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: context.border, width: 0.5),
              ),
              codeblockPadding: const EdgeInsets.all(14),
              blockquoteDecoration: BoxDecoration(
                color: context.accent.withValues(alpha: 0.07),
                border: Border(
                  left: BorderSide(color: context.accent, width: 3),
                ),
              ),
              blockquotePadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 8,
              ),
              listBullet: TextStyle(color: context.text),
              tableHead: TextStyle(
                fontWeight: FontWeight.w600,
                color: context.text,
                fontSize: 14,
              ),
              tableBody: TextStyle(color: context.text, fontSize: 14),
              tableBorder: TableBorder.all(color: context.border, width: 0.5),
              tableCellsPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              horizontalRuleDecoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: context.border, width: 0.5),
                ),
              ),
            ),
          ),

          // Action row: Copy + Speed
          if (message.content.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PressableScale(
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: message.content));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Copied to clipboard'),
                          duration: Duration(seconds: 1),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    child: LiquidGlass(
                      radius: 999,
                      shadow: false,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.copy_rounded,
                            size: 13,
                            color: context.textM,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Copy',
                            style: TextStyle(
                              fontSize: 12,
                              color: context.textM,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (showSpeed) ...[
                    const SizedBox(width: 8),
                    Obx(() {
                      final llm = Get.find<LlmService>();
                      final speed = llm.isGenerating.value
                          ? llm.tokensPerSecond.value
                          : llm.lastGenerationSpeed.value;
                      if (speed <= 0) return const SizedBox.shrink();
                      return GlassPill(
                        label: '${speed.toStringAsFixed(1)} t/s',
                        color: context.textM,
                        icon: Icons.speed_rounded,
                      );
                    }),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
