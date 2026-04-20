import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/club_model.dart';
import '../models/lesson_model.dart';
import '../providers/app_provider.dart';
import 'club_detail_screen.dart';
import 'lesson_detail_screen.dart';

class AppSearchDelegate extends SearchDelegate<String> {
  final AppProvider provider;

  AppSearchDelegate(this.provider);

  @override
  String get searchFieldLabel => 'Klub yoki dars qidirish...';

  @override
  TextStyle get searchFieldStyle => const TextStyle(
        fontFamily: AppTheme.fontFamily,
        fontSize: 16,
        color: AppTheme.textPrimary,
      );

  @override
  ThemeData appBarTheme(BuildContext context) {
    return Theme.of(context).copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: AppTheme.cardBg,
        elevation: 0,
        iconTheme: IconThemeData(color: AppTheme.textPrimary),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: InputBorder.none,
      ),
    );
  }

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () => query = '',
        ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back_ios_new_rounded),
      onPressed: () => close(context, ''),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchResults(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    if (query.isEmpty) {
      return _buildEmptyQuery();
    }
    return _buildSearchResults(context);
  }

  Widget _buildEmptyQuery() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🔍', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text(
            'Nima qidirmoqchisiz?',
            style: AppTheme.headingSmall,
          ),
          const SizedBox(height: 6),
          Text(
            'Klub yoki dars nomini kiriting',
            style: AppTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults(BuildContext context) {
    final q = query.toLowerCase();

    final matchedClubs = provider.clubs
        .where((c) =>
            c.name.toLowerCase().contains(q) ||
            c.language.toLowerCase().contains(q) ||
            c.description.toLowerCase().contains(q) ||
            c.tags.any((t) => t.toLowerCase().contains(q)))
        .toList();

    final matchedLessons = provider.lessons
        .where((l) =>
            l.title.toLowerCase().contains(q) ||
            l.language.toLowerCase().contains(q) ||
            l.teacherName.toLowerCase().contains(q) ||
            l.topics.any((t) => t.toLowerCase().contains(q)))
        .toList();

    if (matchedClubs.isEmpty && matchedLessons.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('😔', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text('Natija topilmadi', style: AppTheme.headingSmall),
            const SizedBox(height: 6),
            Text('"$query" bo\'yicha hech narsa topilmadi',
                style: AppTheme.bodyMedium),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Clubs section
        if (matchedClubs.isNotEmpty) ...[
          _SectionLabel(
              label: '🏛️ Klublar (${matchedClubs.length})'),
          const SizedBox(height: 8),
          ...matchedClubs.map(
            (club) => _ClubSearchCard(
              club: club,
              query: query,
              onTap: () {
                close(context, '');
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ClubDetailScreen(club: club),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Lessons section
        if (matchedLessons.isNotEmpty) ...[
          _SectionLabel(
              label: '📚 Darslar (${matchedLessons.length})'),
          const SizedBox(height: 8),
          ...matchedLessons.map(
            (lesson) => _LessonSearchCard(
              lesson: lesson,
              query: query,
              onTap: () {
                close(context, '');
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => LessonDetailScreen(lesson: lesson),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(label,
        style: AppTheme.headingSmall.copyWith(color: AppTheme.textSecondary));
  }
}

class _ClubSearchCard extends StatelessWidget {
  final ClubModel club;
  final String query;
  final VoidCallback onTap;

  const _ClubSearchCard(
      {required this.club, required this.query, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(AppTheme.radiusMD),
          border: Border.all(color: AppTheme.borderColor),
        ),
        child: Row(
          children: [
            Text(club.languageFlag,
                style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _HighlightText(text: club.name, query: query),
                  const SizedBox(height: 2),
                  Text(
                    '${club.language} · ${club.level} · ${club.memberCount} a\'zo',
                    style: AppTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                size: 14, color: AppTheme.textHint),
          ],
        ),
      ),
    );
  }
}

class _LessonSearchCard extends StatelessWidget {
  final LessonModel lesson;
  final String query;
  final VoidCallback onTap;

  const _LessonSearchCard(
      {required this.lesson, required this.query, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(AppTheme.radiusMD),
          border: Border.all(color: AppTheme.borderColor),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppTheme.getLangColor(lesson.language)
                    .withOpacity(0.12),
                borderRadius: BorderRadius.circular(AppTheme.radiusSM),
              ),
              child: Center(
                child: Text(lesson.languageFlag,
                    style: const TextStyle(fontSize: 20)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _HighlightText(text: lesson.title, query: query),
                  const SizedBox(height: 2),
                  Text(
                    '${lesson.teacherName} · ${lesson.durationText}',
                    style: AppTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const Icon(Icons.play_circle_filled_rounded,
                color: AppTheme.primary, size: 24),
          ],
        ),
      ),
    );
  }
}

// Highlight matched text
class _HighlightText extends StatelessWidget {
  final String text;
  final String query;

  const _HighlightText({required this.text, required this.query});

  @override
  Widget build(BuildContext context) {
    if (query.isEmpty) {
      return Text(text,
          style: AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.w600),
          maxLines: 1,
          overflow: TextOverflow.ellipsis);
    }

    final lower = text.toLowerCase();
    final qLower = query.toLowerCase();
    final idx = lower.indexOf(qLower);

    if (idx == -1) {
      return Text(text,
          style: AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.w600),
          maxLines: 1,
          overflow: TextOverflow.ellipsis);
    }

    return RichText(
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        style: AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.w600),
        children: [
          TextSpan(text: text.substring(0, idx)),
          TextSpan(
            text: text.substring(idx, idx + query.length),
            style: const TextStyle(
              backgroundColor: AppTheme.accentLight,
              color: AppTheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          TextSpan(text: text.substring(idx + query.length)),
        ],
      ),
    );
  }
}
