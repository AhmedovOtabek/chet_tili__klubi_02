import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_model.dart';
import '../providers/app_provider.dart';
import '../services/app_data.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final user = provider.currentUser;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.all(20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withOpacity(0.5),
                          width: 3,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          _initials(user.name),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            fontFamily: AppTheme.fontFamily,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      user.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        fontFamily: AppTheme.fontFamily,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      user.bio,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontFamily: AppTheme.fontFamily,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      user.badge,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        fontFamily: AppTheme.fontFamily,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                      child: LinearProgressIndicator(
                        value: user.levelProgress,
                        backgroundColor: Colors.white.withOpacity(0.3),
                        valueColor:
                            const AlwaysStoppedAnimation(Colors.white),
                        minHeight: 10,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${user.xp} XP',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            fontFamily: AppTheme.fontFamily,
                          ),
                        ),
                        Text(
                          'Daraja ${user.level} → ${user.level + 1}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontFamily: AppTheme.fontFamily,
                          ),
                        ),
                        Text(
                          '${user.xpToNextLevel} XP qoldi',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontFamily: AppTheme.fontFamily,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        value: '${user.xp}',
                        label: 'Jami XP',
                        color: AppTheme.primary,
                        emoji: '⚡',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatCard(
                        value: '🔥 ${user.streakDays}',
                        label: 'Kun streak',
                        color: AppTheme.accent,
                        emoji: '🔥',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatCard(
                        value: '${user.completedLessonIds.length}',
                        label: 'Darslar',
                        color: AppTheme.success,
                        emoji: '✅',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 8)),
            const SliverToBoxAdapter(
              child: SectionHeader(title: 'O\'rganayotgan tillar'),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: user.languages
                      .map((lang) {
                        final langData = AppData.languages.firstWhere(
                          (l) => l.name == lang,
                          orElse: () => AppData.languages.first,
                        );
                        return BadgeChip(
                          label: '${langData.flag} $lang',
                          color: AppTheme.getLangColor(lang),
                        );
                      })
                      .toList(),
                ),
              ),
            ),
            const SliverToBoxAdapter(
              child: SectionHeader(title: '🏆 Reyting jadvali'),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (ctx, i) {
                  final backendUsers = provider.allUsers.toList()
                    ..sort((a, b) => b.xp.compareTo(a.xp));
                  final useBackend = backendUsers.isNotEmpty;
                  final backendEntry = useBackend ? backendUsers[i] : null;
                  final legacyEntry = useBackend ? null : AppData.leaderboard[i];
                  final rank = useBackend ? i + 1 : legacyEntry!['rank'];
                  final isMe = useBackend
                      ? backendEntry!.id == user.id
                      : legacyEntry!['name'] == user.name;
                  return Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 4,
                    ),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isMe ? AppTheme.primaryLight : AppTheme.cardBg,
                      borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                      border: Border.all(
                        color: isMe
                            ? AppTheme.primary.withOpacity(0.3)
                            : AppTheme.borderColor,
                      ),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 32,
                          child: Text(
                            rank <= 3 ? ['🥇', '🥈', '🥉'][rank - 1] : '#$rank',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(width: 10),
                        useBackend
                            ? CircleAvatar(
                                radius: 18,
                                backgroundColor: AppTheme.primaryLight,
                                backgroundImage:
                                    backendEntry!.avatar.isNotEmpty ? NetworkImage(backendEntry.avatar) : null,
                                child: backendEntry.avatar.isEmpty
                                    ? Text(
                                        _initials(backendEntry.name),
                                        style: const TextStyle(
                                          color: AppTheme.primary,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          fontFamily: AppTheme.fontFamily,
                                        ),
                                      )
                                    : null,
                              )
                            : Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: Color(
                                    int.parse('FF${legacyEntry!['color']}', radix: 16),
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    legacyEntry!['avatar'],
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      fontFamily: AppTheme.fontFamily,
                                    ),
                                  ),
                                ),
                              ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                useBackend
                                    ? '${backendEntry!.name}${isMe ? ' (Siz)' : ''}'
                                    : '${legacyEntry!['name']}${isMe ? ' (Siz)' : ''}',
                                style: AppTheme.labelBold.copyWith(
                                  color: isMe
                                      ? AppTheme.primary
                                      : AppTheme.textPrimary,
                                ),
                              ),
                              Text(
                                useBackend
                                    ? backendEntry!.badge
                                    : _badgeForLevel(legacyEntry!['level']),
                                style: AppTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              useBackend ? '${backendEntry!.xp} XP' : '${legacyEntry!['xp']} XP',
                              style: AppTheme.labelBold.copyWith(
                                color: AppTheme.primary,
                              ),
                            ),
                            Text(
                              useBackend
                                  ? 'Daraja ${backendEntry!.level}'
                                  : 'Daraja ${legacyEntry!['level']}',
                              style: AppTheme.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
                childCount: provider.allUsers.isNotEmpty
                    ? provider.allUsers.length
                    : AppData.leaderboard.length,
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}';
    return parts[0][0].toUpperCase();
  }

  String _badgeForLevel(int level) {
    const badges = [
      '',
      'Yangi Boshlovchi',
      'Izlanuvchi',
      'O\'rganuvchi',
      'Faol O\'quvchi',
      'Til Sevari',
      'Ustoz Shogird',
      'Til Ustasi',
      'Champion',
      'Grand Master',
      'Til Afsonaviysi',
    ];
    return badges[level.clamp(0, 10)];
  }
}
