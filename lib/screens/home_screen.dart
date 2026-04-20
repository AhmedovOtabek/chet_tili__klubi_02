import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/app_provider.dart';
import '../widgets/common_widgets.dart';
import '../models/lesson_model.dart';
import '../models/club_model.dart';
import 'club_detail_screen.dart';
import 'lesson_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final user = provider.currentUser;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // HEADER
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Salom, ${user.name.split(' ').first}! 👋',
                            style: AppTheme.headingLarge,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Bugun ham o\'rganishni davom ettiring',
                            style: AppTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.pushNamed(context, '/profile'),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppTheme.primary,
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: AppTheme.primaryLight, width: 2),
                        ),
                        child: Center(
                          child: Text(
                            _initials(user.name),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              fontFamily: AppTheme.fontFamily,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // XP CARD
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: AppCard(
                  padding: const EdgeInsets.all(18),
                  color: AppTheme.primary,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text('⚡', style: TextStyle(fontSize: 20)),
                          const SizedBox(width: 8),
                          Text(
                            '${user.badge}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              fontFamily: AppTheme.fontFamily,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radiusFull),
                            ),
                            child: Text(
                              '🔥 ${user.streakDays} kun',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                fontFamily: AppTheme.fontFamily,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${user.xp}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              fontFamily: AppTheme.fontFamily,
                            ),
                          ),
                          const Text(
                            ' XP',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                              fontFamily: AppTheme.fontFamily,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            'Daraja ${user.level}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              fontFamily: AppTheme.fontFamily,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius:
                            BorderRadius.circular(AppTheme.radiusFull),
                        child: LinearProgressIndicator(
                          value: user.levelProgress,
                          backgroundColor: Colors.white.withOpacity(0.3),
                          valueColor: const AlwaysStoppedAnimation(Colors.white),
                          minHeight: 8,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Keyingi darajaga: ${user.xpToNextLevel} XP qoldi',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontFamily: AppTheme.fontFamily,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // QUICK STATS
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        value: '${user.joinedClubIds.length}',
                        label: 'Klublar',
                        color: AppTheme.primary,
                        emoji: '🏛️',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        value: '${user.completedLessonIds.length}',
                        label: 'Darslar',
                        color: AppTheme.success,
                        emoji: '📚',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        value: '${user.languages.length}',
                        label: 'Tillar',
                        color: AppTheme.accent,
                        emoji: '🌍',
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // MY CLUBS
            if (provider.myClubs.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: SectionHeader(
                  title: 'Mening Klublarim',
                  actionLabel: 'Barchasi',
                  onAction: () => Navigator.pushNamed(context, '/clubs'),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 140,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    scrollDirection: Axis.horizontal,
                    itemCount: provider.myClubs.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (ctx, i) =>
                        _MyClubMiniCard(club: provider.myClubs[i]),
                  ),
                ),
              ),
            ],

            // RECOMMENDED LESSONS
            SliverToBoxAdapter(
              child: SectionHeader(
                title: 'Tavsiya etilgan Darslar',
                actionLabel: 'Barchasi',
                onAction: () => Navigator.pushNamed(context, '/lessons'),
              ),
            ),

            SliverList(
              delegate: SliverChildBuilderDelegate(
                (ctx, i) {
                  final lesson = provider.lessons
                      .where((l) =>
                          !user.completedLessonIds.contains(l.id))
                      .take(4)
                      .toList();
                  if (i >= lesson.length) return null;
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 6),
                    child: _LessonMiniCard(
                      lesson: lesson[i],
                      onTap: () => Navigator.push(
                        ctx,
                        MaterialPageRoute(
                          builder: (_) =>
                              LessonDetailScreen(lesson: lesson[i]),
                        ),
                      ),
                    ),
                  );
                },
                childCount: provider.lessons
                    .where((l) =>
                        !user.completedLessonIds.contains(l.id))
                    .take(4)
                    .length,
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 20)),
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
}

class _MyClubMiniCard extends StatelessWidget {
  final club;
  const _MyClubMiniCard({required this.club});

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.getLangColor(club.language);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ClubDetailScreen(club: club)),
      ),
      child: Container(
        width: 180,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(AppTheme.radiusMD),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(club.languageFlag, style: const TextStyle(fontSize: 22)),
                const Spacer(),
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: club.isOnline ? AppTheme.success : AppTheme.textHint,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              club.name,
              style: AppTheme.labelBold,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            Text(
              '${club.memberCount} a\'zo',
              style: AppTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _LessonMiniCard extends StatelessWidget {
  final LessonModel lesson;
  final VoidCallback onTap;

  const _LessonMiniCard({required this.lesson, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AppCard(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppTheme.getLangColor(lesson.language).withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusSM),
              ),
              child: Center(
                child: Text(lesson.languageFlag,
                    style: const TextStyle(fontSize: 26)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(lesson.title,
                      style: AppTheme.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(lesson.teacherName, style: AppTheme.bodySmall),
                      const Text(' · ', style: TextStyle(color: AppTheme.textHint)),
                      Text(lesson.durationText, style: AppTheme.bodySmall),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primaryLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.play_arrow_rounded,
                  color: AppTheme.primary, size: 18),
            ),
          ],
        ),
      ),
    );
  }
}
