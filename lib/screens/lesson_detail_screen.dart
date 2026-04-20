import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/lesson_model.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class LessonDetailScreen extends StatelessWidget {
  final LessonModel lesson;

  const LessonDetailScreen({super.key, required this.lesson});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isCompleted =
        provider.currentUser.completedLessonIds.contains(lesson.id);
    final color = AppTheme.getLangColor(lesson.language);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text(lesson.language),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 220,
              color: Colors.black,
              child: Stack(
                children: [
                  Container(
                    color: color.withOpacity(0.15),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            lesson.languageFlag,
                            style: const TextStyle(fontSize: 60),
                          ),
                          const SizedBox(height: 12),
                          InkWell(
                            onTap: () => _openYoutube(context, lesson.youtubeId),
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.red.withOpacity(0.4),
                                    blurRadius: 20,
                                    spreadRadius: 4,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.play_arrow_rounded,
                                color: Colors.white,
                                size: 36,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'YouTube da ko\'rish',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              fontFamily: AppTheme.fontFamily,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                      ),
                      child: Text(
                        lesson.durationText,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          fontFamily: AppTheme.fontFamily,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      BadgeChip(
                        label: lesson.level,
                        color: AppTheme.getLevelColor(lesson.level),
                      ),
                      const SizedBox(width: 8),
                      BadgeChip(label: lesson.category, color: color),
                      const SizedBox(width: 8),
                      BadgeChip(
                        label: '${lesson.languageFlag} ${lesson.language}',
                        color: color,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  Text(lesson.title, style: AppTheme.headingMedium),
                  const SizedBox(height: 12),

                  AppCard(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        AvatarCircle(
                          imageUrl: lesson.teacherAvatar,
                          fallbackName: lesson.teacherName,
                          size: 48,
                          bgColor: color,
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('O\'qituvchi', style: AppTheme.bodySmall),
                            Text(
                              lesson.teacherName,
                              style: AppTheme.headingSmall,
                            ),
                          ],
                        ),
                        const Spacer(),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Row(
                              children: [
                                const Text('⭐', style: TextStyle(fontSize: 14)),
                                Text(
                                  ' ${lesson.rating}',
                                  style: AppTheme.bodyLarge.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              '${_formatCount(lesson.viewCount)} ta ko\'rish',
                              style: AppTheme.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  Text('Tavsif', style: AppTheme.headingSmall),
                  const SizedBox(height: 8),
                  Text(lesson.description, style: AppTheme.bodyLarge),

                  const SizedBox(height: 16),

                  Text('Mavzular', style: AppTheme.headingSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: lesson.topics
                        .map((t) => BadgeChip(label: '# $t', color: color))
                        .toList(),
                  ),

                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _openYoutube(context, lesson.youtubeId),
                      icon: const Icon(Icons.play_circle_filled, size: 22),
                      label: const Text('YouTube da ko\'rish'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: isCompleted
                          ? null
                          : () async {
                              await provider.completeLesson(lesson.id);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Dars tugatildi! +50 XP qo\'shildi'),
                                    backgroundColor: AppTheme.success,
                                  ),
                                );
                              }
                            },
                      style: OutlinedButton.styleFrom(
                        foregroundColor:
                            isCompleted ? AppTheme.success : AppTheme.primary,
                        side: BorderSide(
                          color: isCompleted
                              ? AppTheme.success
                              : AppTheme.primary,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(
                        isCompleted ? 'Tugatildi' : 'Darsni tugatdim',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openYoutube(BuildContext context, String videoId) async {
    final trimmedId = videoId.trim();
    if (trimmedId.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bu dars uchun YouTube ID topilmadi'),
            backgroundColor: AppTheme.danger,
          ),
        );
      }
      return;
    }

    final uri = Uri.parse('https://www.youtube.com/watch?v=$trimmedId');
    final opened = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );

    if (!opened) {
      await launchUrl(
        uri,
        mode: LaunchMode.platformDefault,
      );
    }

    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('YouTube ochilmadi'),
          backgroundColor: AppTheme.danger,
        ),
      );
    }
  }

  String _formatCount(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}k';
    return '$n';
  }
}
