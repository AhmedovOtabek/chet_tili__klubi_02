import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/user_model.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'admin_screen.dart';

class AdminOverviewScreen extends StatelessWidget {
  const AdminOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final stats = provider.adminStats;
    final users = provider.allUsers;

    final totalMembers = _intStat(stats['totalMembers']) ??
        provider.clubs.fold<int>(0, (sum, club) => sum + club.memberCount);
    final onlineClubs = _intStat(stats['onlineClubs']) ??
        provider.clubs.where((club) => club.isOnline).length;
    final avgRating = _doubleStat(stats['avgLessonRating']) ??
        (provider.lessons.isEmpty
            ? 0.0
            : provider.lessons
                    .map((lesson) => lesson.rating)
                    .reduce((a, b) => a + b) /
                provider.lessons.length);
    final activeToday = _intStat(stats['activeToday']) ?? 0;

    final sortedUsers = [...users]..sort((a, b) => b.xp.compareTo(a.xp));
    final topUsers = sortedUsers.take(3).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => provider.refreshData(),
          ),
          IconButton(
            icon: const Icon(Icons.people_alt_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AdminUsersScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () {
              context.read<AppProvider>().switchToUser();
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/home',
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppCard(
            color: AppTheme.primaryLight,
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    color: AppTheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Text(
                      'AO',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontFamily: AppTheme.fontFamily,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Ahmedov Otabek',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          fontFamily: AppTheme.fontFamily,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Kuzatuv rejimi yoqilgan',
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const BadgeChip(
                        label: 'Super Admin',
                        color: AppTheme.accent,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('Jonli Kuzatuv', style: AppTheme.headingSmall),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.45,
            children: [
              StatCard(
                value: '${_intStat(stats['totalUsers']) ?? users.length}',
                label: 'Foydalanuvchilar',
                color: AppTheme.primary,
                emoji: '👥',
              ),
              StatCard(
                value: '${_intStat(stats['totalClubs']) ?? provider.clubs.length}',
                label: 'Klublar',
                color: AppTheme.accent,
                emoji: '🏛️',
              ),
              StatCard(
                value: '${_intStat(stats['totalLessons']) ?? provider.lessons.length}',
                label: 'Darslar',
                color: AppTheme.success,
                emoji: '📚',
              ),
              StatCard(
                value: '$onlineClubs',
                label: 'Online klublar',
                color: AppTheme.purple,
                emoji: '🟢',
              ),
              StatCard(
                value: '$totalMembers',
                label: 'Jami a\'zolar',
                color: AppTheme.orange,
                emoji: '👤',
              ),
              StatCard(
                value: avgRating.toStringAsFixed(1),
                label: 'O\'rtacha reyting',
                color: AppTheme.teal,
                emoji: '⭐',
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Kuzatuv Holati', style: AppTheme.headingSmall),
          const SizedBox(height: 12),
          _MetricRow(label: 'Bugun faol', value: '$activeToday'),
          _MetricRow(
            label: 'Jami a\'zo soni',
            value: '$totalMembers',
          ),
          _MetricRow(
            label: 'Admin holati',
            value: provider.isAdmin ? 'Online' : 'Offline',
          ),
          const SizedBox(height: 20),
          Text('Tezkor Boshqaruv', style: AppTheme.headingSmall),
          const SizedBox(height: 12),
          _AdminNavCard(
            icon: '📚',
            title: 'Darslarni boshqarish',
            subtitle: '${provider.lessons.length} ta dars',
            color: AppTheme.accent,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AdminLessonsScreen()),
            ),
          ),
          const SizedBox(height: 12),
          _AdminNavCard(
            icon: '🏛️',
            title: 'Klublarni boshqarish',
            subtitle: '${provider.clubs.length} ta klub',
            color: AppTheme.purple,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AdminClubsScreen()),
            ),
          ),
          const SizedBox(height: 12),
          _AdminNavCard(
            icon: '👥',
            title: 'Foydalanuvchilar',
            subtitle: '${users.length} ta foydalanuvchi',
            color: AppTheme.primary,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AdminUsersScreen()),
            ),
          ),
          const SizedBox(height: 20),
          Text('Faol Klublar', style: AppTheme.headingSmall),
          const SizedBox(height: 12),
          ...provider.clubs.map(
            (club) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: AppTheme.getLangColor(club.language)
                            .withOpacity(0.12),
                        borderRadius:
                            BorderRadius.circular(AppTheme.radiusSM),
                      ),
                      child: Center(
                        child: Text(
                          club.languageFlag,
                          style: const TextStyle(fontSize: 24),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(club.name, style: AppTheme.labelBold),
                          const SizedBox(height: 2),
                          Text(
                            '${club.memberCount}/${club.maxMembers} a\'zo • ${club.schedule}',
                            style: AppTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    BadgeChip(
                      label: club.isOnline ? 'Jonli' : 'Offline',
                      color:
                          club.isOnline ? AppTheme.success : AppTheme.textHint,
                      small: true,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text('Darslar Holati', style: AppTheme.headingSmall),
          const SizedBox(height: 12),
          ...provider.lessons.map(
            (lesson) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: AppTheme.getLangColor(lesson.language)
                            .withOpacity(0.12),
                        borderRadius:
                            BorderRadius.circular(AppTheme.radiusSM),
                      ),
                      child: Center(
                        child: Text(
                          lesson.languageFlag,
                          style: const TextStyle(fontSize: 24),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            lesson.title,
                            style: AppTheme.labelBold,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${lesson.teacherName} • ${lesson.viewCount} ko\'rish',
                            style: AppTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    BadgeChip(
                      label: lesson.category,
                      color: AppTheme.getLangColor(lesson.language),
                      small: true,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text('Top foydalanuvchilar', style: AppTheme.headingSmall),
          const SizedBox(height: 12),
          ...topUsers.map(
            (user) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: user.isAdmin ? AppTheme.primary : AppTheme.orange,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          _initials(user.name),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            fontFamily: AppTheme.fontFamily,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user.name, style: AppTheme.labelBold),
                          Text(
                            'Daraja ${user.level} • ${user.xp} XP',
                            style: AppTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      user.badge,
                      style: AppTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static int? _intStat(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return null;
  }

  static double? _doubleStat(dynamic value) {
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is num) return value.toDouble();
    return null;
  }

  String _initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}';
    return parts[0][0].toUpperCase();
  }
}

class _MetricRow extends StatelessWidget {
  final String label;
  final String value;

  const _MetricRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: AppCard(
        child: Row(
          children: [
            Expanded(child: Text(label, style: AppTheme.labelBold)),
            Text(value, style: AppTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

class _AdminNavCard extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _AdminNavCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(AppTheme.radiusSM),
            ),
            child: Center(
              child: Text(icon, style: const TextStyle(fontSize: 26)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTheme.headingSmall),
                Text(subtitle, style: AppTheme.bodySmall),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios_rounded,
              size: 16, color: AppTheme.textHint),
        ],
      ),
    );
  }
}
