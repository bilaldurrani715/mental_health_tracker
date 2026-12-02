import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../l10n/app_localizations.dart';
import '../providers/chat_provider.dart';
import '../providers/navigation_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/config_provider.dart';
import 'chat_history_view.dart';

class ChatView extends ConsumerStatefulWidget {
  const ChatView({super.key});

  @override
  ConsumerState<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends ConsumerState<ChatView> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatProvider);
    final tealColor = const Color(0xFF4DB2A2);

    // Scroll to bottom whenever messages list changes
    ref.listen(chatProvider, (previous, next) {
      if (previous?.messages.length != next.messages.length || next.isLoading) {
        _scrollToBottom();
      }
      if (next.isCrisisTriggered && !(previous?.isCrisisTriggered ?? false)) {
        _showCrisisDialog(context);
        ref.read(chatProvider.notifier).resetCrisisFlag();
      }
      if (next.error != null && previous?.error != next.error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.error!), backgroundColor: Colors.red),
        );
      }
    });

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => ref.read(navigationProvider.notifier).state = 0,
        ),
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: tealColor.withValues(alpha: 0.1),
              child: Icon(Icons.smart_toy_outlined, color: tealColor),
            ),
            const SizedBox(width: 12),
            Text(
              AppLocalizations.of(context)!.aiCompanion,
              style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.emergency_outlined, color: Colors.redAccent),
            tooltip: 'Emergency / Crisis Help',
            onPressed: () => _showCrisisDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.history, color: Colors.black),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ChatHistoryView()),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: const Color(0xFFF0F7F6),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                const Icon(Icons.info_outline, size: 16, color: Color(0xFF4DB2A2)),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'For clinical guidance or prescriptions:',
                    style: TextStyle(fontSize: 12, color: Colors.black87),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/pro-consultation'),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Find Specialist',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF4DB2A2)),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(20),
              itemCount: chatState.messages.length + (chatState.isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == chatState.messages.length) {
                  return _buildLoadingBubble();
                }
                final msg = chatState.messages[index];
                return _buildChatBubble(
                  msg.isBot, 
                  msg.text, 
                  DateFormat('hh:mm a').format(msg.timestamp)
                );
              },
            ),
          ),
          _buildInputArea(chatState.isLoading),
        ],
      ),
    );
  }

  Widget _buildLoadingBubble() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 5, offset: const Offset(0, 2)),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 12),
            Text(AppLocalizations.of(context)!.aiIsThinking, style: const TextStyle(fontSize: 13, fontStyle: FontStyle.italic)),
          ],
        ),
      ),
    );
  }

  Widget _buildChatBubble(bool isBot, String message, String time) {
    final tealColor = const Color(0xFF4DB2A2);
    
    return Column(
      crossAxisAlignment: isBot ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 5),
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
          decoration: BoxDecoration(
            color: isBot ? Colors.white : tealColor,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(isBot ? 0 : 18),
              bottomRight: Radius.circular(isBot ? 18 : 0),
            ),
            boxShadow: [
              if (isBot)
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
            ],
          ),
          child: Text(
            message,
            style: TextStyle(
              color: isBot ? Colors.black87 : Colors.white,
              fontSize: 15,
              height: 1.4,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            time,
            style: const TextStyle(fontSize: 10, color: Colors.grey),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildInputArea(bool isLoading) {
    final tealColor = const Color(0xFF4DB2A2);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: TextField(
                  controller: _messageController,
                  enabled: !isLoading,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context)!.shareFeeling,
                    border: InputBorder.none,
                    hintStyle: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  onSubmitted: (value) {
                    if (value.trim().isNotEmpty) {
                      ref.read(chatProvider.notifier).sendMessage(value.trim());
                      _messageController.clear();
                    }
                  },
                ),
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: isLoading
                  ? null
                  : () {
                      if (_messageController.text.trim().isNotEmpty) {
                        ref.read(chatProvider.notifier).sendMessage(_messageController.text.trim());
                        _messageController.clear();
                      }
                    },
              child: CircleAvatar(
                backgroundColor: isLoading ? Colors.grey : tealColor,
                child: const Icon(Icons.send, color: Colors.white, size: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCrisisDialog(BuildContext context) {
    // Get dynamic number from config
    final config = ref.read(configProvider).value;
    final helpNum = config?['emergencyNumber'] as String? ?? "1166";

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red, size: 30),
            SizedBox(width: 12),
            Text('You are not alone', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'If you are feeling overwhelmed or in immediate danger, professional help is available right now.',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 20),
            const Text(
              'Call Suicide Prevention Helpline:',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
            ),
            const SizedBox(height: 10),
            _buildCrisisAction('Call $helpNum', Icons.phone, const Color(0xFF4DB2A2), () {
               _makePhoneCall(helpNum);
            }),
            const SizedBox(height: 10),
            _buildCrisisAction('Emergency Services', Icons.emergency, Colors.red, () {
               _makePhoneCall('15');
            }),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  Widget _buildCrisisAction(String label, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 15),
            Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
            const Spacer(),
            Icon(Icons.chevron_right, color: color, size: 18),
          ],
        ),
      ),
    );
  }
}

