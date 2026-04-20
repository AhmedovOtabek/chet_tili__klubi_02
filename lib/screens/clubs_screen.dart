import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/app_provider.dart';
import '../widgets/common_widgets.dart';
import '../models/club_model.dart';
import 'club_detail_screen.dart';

class ClubsScreen extends StatefulWidget {
  const ClubsScreen({super.key});

  @override
  State<ClubsScreen> createState() => _ClubsScreenState();
}

class _ClubsScreenState extends State<ClubsScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final clubs = provider.filteredClubs;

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
                    child: Text('Suhbat Klublari', style: AppTheme.headingLarge),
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
                  hintText: 'Klub qidirish...',
                  prefixIcon: const Icon(Icons.search, color: AppTheme.textHint),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: AppTheme.textHint),
                          onPressed: () {
                            _searchCtrl.clear();
                            provider.setSearchQuery('');
                          },
                        )
                      : null,
                ),
              ),
            ),

            // Language filter
            const SizedBox(height: 12),
            FilterChipRow(
              options: const [
                'Barchasi', 'English', 'German',
                'French', 'Spanish', 'Chinese', 'Japanese'
              ],
              selected: provider.selectedLanguageFilter,
              onSelect: provider.setLanguageFilter,
            ),

            // Level filter
            const SizedBox(height: 8),
            FilterChipRow(
              options: const [
                'Barchasi', 'Boshlang\'ich', 'O\'rta', 'Yuqori'
              ],
              selected: provider.selectedLevelFilter,
              onSelect: provider.setLevelFilter,
            ),

            const SizedBox(height: 12),

            // Results count
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                '${clubs.length} ta klub topildi',
                style: AppTheme.bodySmall.copyWith(fontWeight: FontWeight.w600),
              ),
            ),

            // Club list
            Expanded(
              child: clubs.isEmpty
                  ? const EmptyState(
                      emoji: '🔍',
                      title: 'Klub topilmadi',
                      subtitle: 'Qidiruv so\'zini yoki filterni o\'zgartiring',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(20),
                      itemCount: clubs.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (ctx, i) => _ClubCard(
                        club: clubs[i],
                        onTap: () => Navigator.push(
                          ctx,
                          MaterialPageRoute(
                            builder: (_) => ClubDetailScreen(club: clubs[i]),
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

class _ClubCard extends StatelessWidget {
  final ClubModel club;
  final VoidCallback onTap;

  const _ClubCard({required this.club, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.getLangColor(club.language);
    final levelColor = AppTheme.getLevelColor(club.level);

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                ),
                child: Center(
                  child: Text(club.languageFlag,
                      style: const TextStyle(fontSize: 24)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(club.name,
                        style: AppTheme.headingSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        BadgeChip(
                            label: club.level, color: levelColor, small: true),
                        const SizedBox(width: 6),
                        BadgeChip(
                            label: club.language, color: color, small: true),
                      ],
                    ),
                  ],
                ),
              ),
              // Online dot
              Column(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: club.isOnline
                          ? AppTheme.success
                          : AppTheme.textHint,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    club.isOnline ? 'Jonli' : 'Offline',
                    style: TextStyle(
                      fontSize: 9,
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
          const SizedBox(height: 12),
          Text(
            club.description,
            style: AppTheme.bodyMedium,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              // Member count with progress
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '👥 ${club.memberCount}/${club.maxMembers} a\'zo',
                          style: AppTheme.bodySmall
                              .copyWith(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          '${(club.fillPercent * 100).toInt()}%',
                          style: AppTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius:
                          BorderRadius.circular(AppTheme.radiusFull),
                      child: LinearProgressIndicator(
                        value: club.fillPercent,
                        backgroundColor: AppTheme.borderColor,
                        valueColor: AlwaysStoppedAnimation(color),
                        minHeight: 5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Text(
                '🕐 ${club.schedule}',
                style: AppTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Tags
          Wrap(
            spacing: 6,
            children: club.tags
                .map((t) => BadgeChip(
                    label: t, color: AppTheme.textSecondary, small: true))
                .toList(),
          ),
        ],
      ),
    );
  }
}
