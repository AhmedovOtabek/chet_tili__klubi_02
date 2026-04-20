import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/app_provider.dart';
import '../models/club_model.dart';
import '../models/message_model.dart';
import '../widgets/common_widgets.dart';

class ClubDetailScreen extends StatefulWidget {
  final ClubModel club;

  const ClubDetailScreen({super.key, required this.club});

  @override
  State<ClubDetailScreen> createState() => _ClubDetailScreenState();
}

class _ClubDetailScreenState extends State<ClubDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppProvider>().loadMessages(widget.club.id);
    });
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final user = provider.currentUser;
    final isJoined = user.joinedClubIds.contains(widget.club.id);
    final color = AppTheme.getLangColor(widget.club.language);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text(widget.club.name),
        bottom: TabBar(
          controller: _tabCtrl,
          labelColor: AppTheme.primary,
          unselectedLabelColor: AppTheme.textHint,
          indicatorColor: AppTheme.primary,
          labelStyle: const TextStyle(
              fontFamily: AppTheme.fontFamily, fontWeight: FontWeight.w700),
          tabs: const [
            Tab(text: 'Ma\'lumot'),
            Tab(text: '💬 Chat'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          // TAB 1: Info
          _InfoTab(club: widget.club, isJoined: isJoined, color: color),

          // TAB 2: Chat
          _ChatTab(
            club: widget.club,
            msgCtrl: _msgCtrl,
            scrollCtrl: _scrollCtrl,
          ),
        ],
      ),
    );
  }
}

// =====================
// INFO TAB
// =====================
class _InfoTab extends StatelessWidget {
  final ClubModel club;
  final bool isJoined;
  final Color color;

  const _InfoTab(
      {required this.club, required this.isJoined, required this.color});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<AppProvider>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusLG),
              border: Border.all(color: color.withOpacity(0.2)),
            ),
            child: Column(
              children: [
                Text(club.languageFlag,
                    style: const TextStyle(fontSize: 56)),
                const SizedBox(height: 8),
                Text(club.name, style: AppTheme.headingMedium),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    BadgeChip(
                        label: club.level,
                        color: AppTheme.getLevelColor(club.level)),
                    const SizedBox(width: 8),
                    BadgeChip(label: club.language, color: color),
                    const SizedBox(width: 8),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: club.isOnline
                            ? AppTheme.success
                            : AppTheme.textHint,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      club.isOnline ? 'Jonli' : 'Offline',
                      style: TextStyle(
                        fontSize: 12,
                        color: club.isOnline
                            ? AppTheme.success
                            : AppTheme.textHint,
                        fontFamily: AppTheme.fontFamily,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Host
          AppCard(
            child: Row(
              children: [
                AvatarCircle(
                  imageUrl: club.hostAvatar,
                  fallbackName: club.hostName,
                  size: 44,
                  bgColor: color,
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Klub rahbari', style: AppTheme.bodySmall),
                    Text(club.hostName, style: AppTheme.headingSmall),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Details
          AppCard(
            child: Column(
              children: [
                _InfoRow(icon: '📝', label: 'Tavsif', value: club.description),
                const Divider(height: 20),
                _InfoRow(icon: '📅', label: 'Jadval', value: club.schedule),
                const Divider(height: 20),
                _InfoRow(
                    icon: '👥',
                    label: 'A\'zolar',
                    value: '${club.memberCount}/${club.maxMembers}'),
                const Divider(height: 20),
                _InfoRow(
                    icon: '⏰',
                    label: 'Keyingi sessiya',
                    value: _formatDate(club.nextSession)),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Tags
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: club.tags
                .map((t) => BadgeChip(label: t, color: color))
                .toList(),
          ),

          const SizedBox(height: 24),

          // Join/Leave button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                if (isJoined) {
                  await provider.leaveClub(club.id);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Klubdan chiqildi')),
                    );
                  }
                } else {
                  final joined = await provider.joinClub(club.id);
                  if (context.mounted && joined) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('✅ Klubga qo\'shildingiz! +20 XP'),
                        backgroundColor: AppTheme.success,
                      ),
                    );
                  } else if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Klubga qo\'shib bo\'lmadi'),
                        backgroundColor: AppTheme.danger,
                      ),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: isJoined ? AppTheme.dangerLight : color,
                foregroundColor: isJoined ? AppTheme.danger : Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(isJoined ? '❌ Klubdan chiqish' : '✅ Klubga qo\'shilish'),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String iso) {
    try {
      final dt = DateTime.parse(iso);
      return '${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return iso;
    }
  }
}

class _InfoRow extends StatelessWidget {
  final String icon;
  final String label;
  final String value;

  const _InfoRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(icon, style: const TextStyle(fontSize: 18)),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTheme.bodySmall),
            const SizedBox(height: 2),
            SizedBox(
              width: MediaQuery.of(context).size.width - 130,
              child: Text(value, style: AppTheme.bodyLarge),
            ),
          ],
        ),
      ],
    );
  }
}

// =====================
// CHAT TAB
// =====================
class _ChatTab extends StatelessWidget {
  final ClubModel club;
  final TextEditingController msgCtrl;
  final ScrollController scrollCtrl;

  const _ChatTab({
    required this.club,
    required this.msgCtrl,
    required this.scrollCtrl,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final messages = provider.getMessages(club.id);
    final user = provider.currentUser;
    final isJoined = user.joinedClubIds.contains(club.id);

    return Column(
      children: [
        Expanded(
          child: messages.isEmpty
              ? const EmptyState(
                  emoji: '💬',
                  title: 'Xabarlar yo\'q',
                  subtitle: 'Birinchi xabar yuboruvchi bo\'ling!',
                )
              : ListView.builder(
                  controller: scrollCtrl,
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (ctx, i) => _MessageBubble(msg: messages[i]),
                ),
        ),

        // Input
        if (isJoined)
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            decoration: BoxDecoration(
              color: AppTheme.cardBg,
              border: const Border(
                  top: BorderSide(color: AppTheme.borderColor)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: msgCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Xabar yozing...',
                      contentPadding: EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                    ),
                    maxLines: null,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () async {
                    final text = msgCtrl.text;
                    if (text.trim().isEmpty) return;
                    msgCtrl.clear();
                    await provider.sendMessage(club.id, text);
                    if (scrollCtrl.hasClients) {
                      scrollCtrl.animateTo(
                        scrollCtrl.position.maxScrollExtent,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                      );
                    }
                  },
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: AppTheme.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.send_rounded,
                        color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(16),
            color: AppTheme.cardBg,
            child: Center(
              child: Text(
                'Chatga kirish uchun avval klubga qo\'shiling',
                style:
                    AppTheme.bodyMedium.copyWith(color: AppTheme.textHint),
              ),
            ),
          ),
      ],
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final MessageModel msg;

  const _MessageBubble({required this.msg});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment:
            msg.isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!msg.isMe) ...[
            AvatarCircle(
              imageUrl: msg.userAvatar,
              fallbackName: msg.userName,
              size: 32,
            ),
            const SizedBox(width: 8),
          ],
          Column(
            crossAxisAlignment:
                msg.isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              if (!msg.isMe)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(msg.userName, style: AppTheme.bodySmall),
                ),
              Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.65,
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: msg.isMe ? AppTheme.primary : AppTheme.cardBg,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(16),
                    topRight: const Radius.circular(16),
                    bottomLeft: Radius.circular(msg.isMe ? 16 : 4),
                    bottomRight: Radius.circular(msg.isMe ? 4 : 16),
                  ),
                  border: msg.isMe
                      ? null
                      : Border.all(color: AppTheme.borderColor),
                ),
                child: Text(
                  msg.text,
                  style: TextStyle(
                    color: msg.isMe ? Colors.white : AppTheme.textPrimary,
                    fontSize: 14,
                    fontFamily: AppTheme.fontFamily,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(msg.timeString, style: AppTheme.bodySmall),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
