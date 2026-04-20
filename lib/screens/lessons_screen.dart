import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/app_provider.dart';
import '../models/lesson_model.dart';
import '../widgets/common_widgets.dart';
import 'lesson_detail_screen.dart';

class LessonsScreen extends StatefulWidget {
  const LessonsScreen({super.key});

  @override
  State<LessonsScreen> createState() => _LessonsScreenState();
}

class _LessonsScreenState extends State<LessonsScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final lessons = provider.filteredLessons;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text('Videodarslar', style: AppTheme.headingLarge),
                  ),
                ],
              ),
            ),

            // Search
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (v) => provider.setSearchQuery(v),
                decoration: InputDecoration(
                  hintText: 'Dars qidirish...',
                  prefixIcon:
                      const Icon(Icons.search, color: AppTheme.textHint),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear,
                              color: AppTheme.textHint),
                          onPressed: () {
                            _searchCtrl.clear();
                            provider.setSearchQuery('');
                          },
                        )
                      : null,
                ),
              ),
            ),

            const SizedBox(height: 12),
            FilterChipRow(
              options: const [
                'Barchasi', 'English', 'German',
                'French', 'Spanish', 'Chinese', 'Japanese'
              ],
              selected: provider.selectedLanguageFilter,
              onSelect: provider.setLanguageFilter,
            ),

            const SizedBox(height: 8),
            FilterChipRow(
              options: const [
                'Barchasi', 'Boshlang\'ich', 'O\'rta', 'Yuqori'
              ],
              selected: provider.selectedLevelFilter,
              onSelect: provider.setLevelFilter,
            ),

            const SizedBox(height: 12),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                '${lessons.length} ta dars',
                style: AppTheme.bodySmall.copyWith(fontWeight: FontWeight.w600),
              ),
            ),

            Expanded(
              child: lessons.isEmpty
                  ? const EmptyState(
                      emoji: '📚',
                      title: 'Dars topilmadi',
                      subtitle: 'Boshqa qidiruv so\'zini sinab ko\'ring',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(20),
                      itemCount: lessons.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (ctx, i) => _LessonCard(
                        lesson: lessons[i],
                        isCompleted: context
                            .read<AppProvider>()
                            .currentUser
                            .completedLessonIds
                            .contains(lessons[i].id),
                        onTap: () => Navigator.push(
                          ctx,
                          MaterialPageRoute(
                            builder: (_) =>
                                LessonDetailScreen(lesson: lessons[i]),
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LessonCard extends StatelessWidget {
  final LessonModel lesson;
  final bool isCompleted;
  final VoidCallback onTap;

  const _LessonCard({
    required this.lesson,
    required this.isCompleted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.getLangColor(lesson.language);

    return AppCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Thumbnail area
          Stack(
            children: [
              Container(
                height: 140,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(AppTheme.radiusMD),
                    topRight: Radius.circular(AppTheme.radiusMD),
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(lesson.languageFlag,
                          style: const TextStyle(fontSize: 40)),
                      const SizedBox(height: 8),
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.play_arrow_rounded,
                            color: Colors.white, size: 28),
                      ),
                    ],
                  ),
                ),
              ),
              // Duration badge
              Positioned(
                bottom: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius:
                        BorderRadius.circular(AppTheme.radiusSM),
                  ),
                  child: Text(
                    lesson.durationText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      fontFamily: AppTheme.fontFamily,
                    ),
                  ),
                ),
              ),
              // Completed badge
              if (isCompleted)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.success,
                      borderRadius:
                          BorderRadius.circular(AppTheme.radiusSM),
                    ),
                    child: const Text(
                      '✅ Tugatildi',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        fontFamily: AppTheme.fontFamily,
                      ),
                    ),
                  ),
                ),
            ],
          ),

          // Content
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    BadgeChip(
                        label: lesson.level,
                        color:
                            AppTheme.getLevelColor(lesson.level),
                        small: true),
                    const SizedBox(width: 6),
                    BadgeChip(
                        label: lesson.category,
                        color: color,
                        small: true),
                    const Spacer(),
                    const Text('⭐', style: TextStyle(fontSize: 12)),
                    const SizedBox(width: 2),
                    Text(
                      lesson.rating.toStringAsFixed(1),
                      style: AppTheme.bodySmall
                          .copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  lesson.title,
                  style: AppTheme.headingSmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    AvatarCircle(
                      imageUrl: lesson.teacherAvatar,
                      fallbackName: lesson.teacherName,
                      size: 28,
                      bgColor: color,
                    ),
                    const SizedBox(width: 8),
                    Text(lesson.teacherName, style: AppTheme.bodyMedium),
                    const Spacer(),
                    Text(
                      '👁 ${_formatCount(lesson.viewCount)}',
                      style: AppTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatCount(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}k';
    return '$n';
  }
}
