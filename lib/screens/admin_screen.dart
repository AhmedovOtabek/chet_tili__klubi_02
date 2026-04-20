import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/app_provider.dart';
import '../models/lesson_model.dart';
import '../models/club_model.dart';
import '../widgets/common_widgets.dart';
import '../services/app_data.dart';

// =====================
// ADMIN MAIN DASHBOARD
// =====================
class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('👑 Admin Panel'),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Admin info card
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
                      child: Text('AO',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontFamily: AppTheme.fontFamily)),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Ahmedov Otabek',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              fontFamily: AppTheme.fontFamily)),
                      const Text('Administrator',
                          style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontFamily: AppTheme.fontFamily)),
                      BadgeChip(
                          label: '👑 Super Admin',
                          color: AppTheme.accent),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
            Text('Statistika', style: AppTheme.headingSmall),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 1.5,
              children: [
                StatCard(
                    value: '1,560',
                    label: 'Jami foydalanuvchi',
                    color: AppTheme.primary,
                    emoji: '👥'),
                StatCard(
                    value: '234',
                    label: 'Bugun faol',
                    color: AppTheme.success,
                    emoji: '🟢'),
                StatCard(
                    value: '${provider.clubs.length}',
                    label: 'Klublar',
                    color: AppTheme.purple,
                    emoji: '🏛️'),
                StatCard(
                    value: '${provider.lessons.length}',
                    label: 'Darslar',
                    color: AppTheme.accent,
                    emoji: '📚'),
              ],
            ),

            const SizedBox(height: 20),
            Text('Boshqaruv', style: AppTheme.headingSmall),
            const SizedBox(height: 12),

            // Navigation cards
            _AdminNavCard(
              icon: '📚',
              title: 'Darslarni boshqarish',
              subtitle: '${provider.lessons.length} ta dars',
              color: AppTheme.accent,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const AdminLessonsScreen()),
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
                MaterialPageRoute(
                    builder: (_) => const AdminClubsScreen()),
              ),
            ),
            const SizedBox(height: 12),
            _AdminNavCard(
              icon: '👥',
              title: 'Foydalanuvchilar',
              subtitle: '1,560 ta a\'zo',
              color: AppTheme.primary,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const AdminUsersScreen()),
              ),
            ),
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
                child: Text(icon, style: const TextStyle(fontSize: 26))),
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

// =====================
// ADMIN: LESSONS
// =====================
class AdminLessonsScreen extends StatelessWidget {
  const AdminLessonsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Darslarni boshqarish'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => const AdminLessonFormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Dars qo\'shish'),
        backgroundColor: AppTheme.primary,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: provider.lessons.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (ctx, i) {
          final lesson = provider.lessons[i];
          return AppCard(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppTheme.getLangColor(lesson.language)
                        .withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                  ),
                  child: Center(
                    child: Text(lesson.languageFlag,
                        style: const TextStyle(fontSize: 22)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(lesson.title,
                          style: AppTheme.labelBold,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      Text('${lesson.teacherName} · ${lesson.durationText}',
                          style: AppTheme.bodySmall),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: AppTheme.primary,
                          size: 20),
                      onPressed: () => Navigator.push(
                        ctx,
                        MaterialPageRoute(
                          builder: (_) =>
                              AdminLessonFormScreen(lesson: lesson),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: AppTheme.danger,
                          size: 20),
                      onPressed: () => _confirmDelete(ctx, provider, lesson.id),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _confirmDelete(
      BuildContext ctx, AppProvider provider, String id) {
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        title: const Text('Darsni o\'chirish'),
        content: const Text('Haqiqatan ham bu darsni o\'chirmoqchimisiz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Bekor'),
          ),
          TextButton(
            onPressed: () {
              provider.adminDeleteLesson(id);
              Navigator.pop(ctx);
            },
            child: const Text('O\'chirish',
                style: TextStyle(color: AppTheme.danger)),
          ),
        ],
      ),
    );
  }
}

// =====================
// ADMIN: LESSON FORM
// =====================
class AdminLessonFormScreen extends StatefulWidget {
  final LessonModel? lesson;

  const AdminLessonFormScreen({super.key, this.lesson});

  @override
  State<AdminLessonFormScreen> createState() =>
      _AdminLessonFormScreenState();
}

class _AdminLessonFormScreenState extends State<AdminLessonFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleCtrl;
  late TextEditingController _descCtrl;
  late TextEditingController _youtubeCtrl;
  late TextEditingController _teacherCtrl;
  late TextEditingController _durationCtrl;
  late TextEditingController _topicsCtrl;
  String _selectedLanguage = 'English';
  String _selectedLevel = 'Boshlang\'ich';
  String _selectedCategory = 'Suhbat';

  final _languages = ['English', 'German', 'French', 'Spanish', 'Chinese', 'Japanese'];
  final _levels = ['Boshlang\'ich', 'O\'rta', 'Yuqori'];
  final _categories = ['Suhbat', 'Grammatika', 'Leksika', 'Biznes', 'Yozuv'];

  @override
  void initState() {
    super.initState();
    final l = widget.lesson;
    _titleCtrl = TextEditingController(text: l?.title ?? '');
    _descCtrl = TextEditingController(text: l?.description ?? '');
    _youtubeCtrl = TextEditingController(text: l?.youtubeId ?? '');
    _teacherCtrl = TextEditingController(text: l?.teacherName ?? 'Ahmedov Otabek');
    _durationCtrl = TextEditingController(text: l?.durationMin.toString() ?? '');
    _topicsCtrl = TextEditingController(
        text: l?.topics.join(', ') ?? '');
    if (l != null) {
      _selectedLanguage = l.language;
      _selectedLevel = l.level;
      _selectedCategory = l.category;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _youtubeCtrl.dispose();
    _teacherCtrl.dispose();
    _durationCtrl.dispose();
    _topicsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.lesson != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Darsni tahrirlash' : 'Yangi dars qo\'shish'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildField('Dars nomi', _titleCtrl,
                  hint: 'Masalan: Present Simple grammatikasi',
                  required: true),
              const SizedBox(height: 14),
              _buildField('Tavsif', _descCtrl,
                  hint: 'Dars haqida qisqacha ma\'lumot',
                  maxLines: 3, required: true),
              const SizedBox(height: 14),
              _buildField('YouTube Video ID', _youtubeCtrl,
                  hint: 'Masalan: hnHYpMzHBGo', required: true),
              const SizedBox(height: 14),
              _buildField('O\'qituvchi ismi', _teacherCtrl,
                  hint: 'Ahmedov Otabek', required: true),
              const SizedBox(height: 14),
              _buildField('Davomiyligi (daqiqa)', _durationCtrl,
                  hint: '30', keyboardType: TextInputType.number,
                  required: true),
              const SizedBox(height: 14),
              _buildField('Mavzular', _topicsCtrl,
                  hint: 'Grammatika, Fe\'l, Present Simple'),
              const SizedBox(height: 14),

              // Dropdowns
              _buildDropdown('Til', _selectedLanguage, _languages,
                  (v) => setState(() => _selectedLanguage = v!)),
              const SizedBox(height: 14),
              _buildDropdown('Daraja', _selectedLevel, _levels,
                  (v) => setState(() => _selectedLevel = v!)),
              const SizedBox(height: 14),
              _buildDropdown('Kategoriya', _selectedCategory, _categories,
                  (v) => setState(() => _selectedCategory = v!)),

              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _save,
                  child: Text(isEdit ? '💾 Saqlash' : '➕ Qo\'shish'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController ctrl,
      {String? hint,
      int maxLines = 1,
      TextInputType? keyboardType,
      bool required = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTheme.labelBold),
        const SizedBox(height: 6),
        TextFormField(
          controller: ctrl,
          maxLines: maxLines,
          keyboardType: keyboardType,
          decoration: InputDecoration(hintText: hint),
          validator: required
              ? (v) => v == null || v.isEmpty ? 'Bu maydon talab qilinadi' : null
              : null,
        ),
      ],
    );
  }

  Widget _buildDropdown(
      String label, String value, List<String> items, ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTheme.labelBold),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: value,
          items: items
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: onChanged,
          decoration: const InputDecoration(),
        ),
      ],
    );
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<AppProvider>();
    final langData = AppData.languages
        .firstWhere((l) => l.name == _selectedLanguage);

    final lesson = LessonModel(
      id: widget.lesson?.id ??
          'lesson_${DateTime.now().millisecondsSinceEpoch}',
      title: _titleCtrl.text.trim(),
      language: _selectedLanguage,
      languageFlag: langData.flag,
      level: _selectedLevel,
      description: _descCtrl.text.trim(),
      youtubeId: _youtubeCtrl.text.trim(),
      thumbnailUrl: '',
      durationMin: int.tryParse(_durationCtrl.text) ?? 20,
      teacherName: _teacherCtrl.text.trim(),
      teacherAvatar:
          'https://ui-avatars.com/api/?name=${Uri.encodeComponent(_teacherCtrl.text)}&background=2D6BE4&color=fff',
      viewCount: widget.lesson?.viewCount ?? 0,
      rating: widget.lesson?.rating ?? 5.0,
      topics: _topicsCtrl.text
          .split(',')
          .map((t) => t.trim())
          .where((t) => t.isNotEmpty)
          .toList(),
      isFree: true,
      category: _selectedCategory,
    );

    if (widget.lesson != null) {
      await provider.adminUpdateLesson(lesson);
    } else {
      await provider.adminCreateLesson(lesson);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.lesson != null
              ? '✅ Dars yangilandi'
              : '✅ Dars qo\'shildi'),
          backgroundColor: AppTheme.success,
        ),
      );
      Navigator.pop(context);
    }
  }
}

// =====================
// ADMIN: CLUBS
// =====================
class AdminClubsScreen extends StatelessWidget {
  const AdminClubsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Klublarni boshqarish')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AdminClubFormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Klub qo\'shish'),
        backgroundColor: AppTheme.purple,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: provider.clubs.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (ctx, i) {
          final club = provider.clubs[i];
          return AppCard(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Text(club.languageFlag,
                    style: const TextStyle(fontSize: 28)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(club.name, style: AppTheme.labelBold,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text('${club.memberCount}/${club.maxMembers} a\'zo · ${club.level}',
                          style: AppTheme.bodySmall),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit,
                          color: AppTheme.primary, size: 20),
                      onPressed: () => Navigator.push(
                        ctx,
                        MaterialPageRoute(
                          builder: (_) => AdminClubFormScreen(club: club),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete,
                          color: AppTheme.danger, size: 20),
                      onPressed: () => _confirmDelete(ctx, provider, club.id),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _confirmDelete(BuildContext ctx, AppProvider provider, String id) {
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        title: const Text('Klubni o\'chirish'),
        content: const Text('Bu klubni o\'chirishni tasdiqlaysizmi?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Bekor')),
          TextButton(
            onPressed: () {
              provider.adminDeleteClub(id);
              Navigator.pop(ctx);
            },
            child: const Text('O\'chirish', style: TextStyle(color: AppTheme.danger)),
          ),
        ],
      ),
    );
  }
}

// =====================
// ADMIN: CLUB FORM
// =====================
class AdminClubFormScreen extends StatefulWidget {
  final ClubModel? club;
  const AdminClubFormScreen({super.key, this.club});

  @override
  State<AdminClubFormScreen> createState() => _AdminClubFormScreenState();
}

class _AdminClubFormScreenState extends State<AdminClubFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _descCtrl;
  late TextEditingController _scheduleCtrl;
  late TextEditingController _maxCtrl;
  late TextEditingController _tagsCtrl;
  String _selectedLanguage = 'English';
  String _selectedLevel = 'Boshlang\'ich';

  final _languages = ['English', 'German', 'French', 'Spanish', 'Chinese', 'Japanese'];
  final _levels = ['Boshlang\'ich', 'O\'rta', 'Yuqori'];

  @override
  void initState() {
    super.initState();
    final c = widget.club;
    _nameCtrl = TextEditingController(text: c?.name ?? '');
    _descCtrl = TextEditingController(text: c?.description ?? '');
    _scheduleCtrl = TextEditingController(text: c?.schedule ?? '');
    _maxCtrl = TextEditingController(text: c?.maxMembers.toString() ?? '20');
    _tagsCtrl = TextEditingController(text: c?.tags.join(', ') ?? '');
    if (c != null) {
      _selectedLanguage = c.language;
      _selectedLevel = c.level;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _descCtrl.dispose();
    _scheduleCtrl.dispose(); _maxCtrl.dispose(); _tagsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.club != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Klubni tahrirlash' : 'Yangi klub'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _f('Klub nomi', _nameCtrl, required: true),
              const SizedBox(height: 14),
              _f('Tavsif', _descCtrl, maxLines: 3, required: true),
              const SizedBox(height: 14),
              _f('Jadval', _scheduleCtrl, hint: 'Dushanba 18:00', required: true),
              const SizedBox(height: 14),
              _f('Maksimal a\'zo', _maxCtrl,
                  keyboardType: TextInputType.number, required: true),
              const SizedBox(height: 14),
              _f('Teglar', _tagsCtrl, hint: 'Suhbat, Asoslar'),
              const SizedBox(height: 14),
              _dd('Til', _selectedLanguage, _languages,
                  (v) => setState(() => _selectedLanguage = v!)),
              const SizedBox(height: 14),
              _dd('Daraja', _selectedLevel, _levels,
                  (v) => setState(() => _selectedLevel = v!)),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.purple),
                  child: Text(isEdit ? '💾 Saqlash' : '➕ Klub qo\'shish'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _f(String label, TextEditingController ctrl,
      {String? hint, int maxLines = 1,
       TextInputType? keyboardType, bool required = false}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: AppTheme.labelBold),
      const SizedBox(height: 6),
      TextFormField(
        controller: ctrl, maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(hintText: hint),
        validator: required ? (v) => v == null || v.isEmpty ? 'Talab qilinadi' : null : null,
      ),
    ]);
  }

  Widget _dd(String label, String value, List<String> items, ValueChanged<String?> onChanged) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: AppTheme.labelBold),
      const SizedBox(height: 6),
      DropdownButtonFormField<String>(
        value: value, decoration: const InputDecoration(),
        items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: onChanged,
      ),
    ]);
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<AppProvider>();
    final langData = AppData.languages.firstWhere((l) => l.name == _selectedLanguage);

    final club = ClubModel(
      id: widget.club?.id ?? 'club_${DateTime.now().millisecondsSinceEpoch}',
      name: _nameCtrl.text.trim(),
      language: _selectedLanguage,
      languageFlag: langData.flag,
      level: _selectedLevel,
      description: _descCtrl.text.trim(),
      schedule: _scheduleCtrl.text.trim(),
      memberCount: widget.club?.memberCount ?? 0,
      maxMembers: int.tryParse(_maxCtrl.text) ?? 20,
      hostName: 'Ahmedov Otabek',
      hostAvatar: 'https://ui-avatars.com/api/?name=AO&background=2D6BE4&color=fff',
      isOnline: false,
      nextSession: DateTime.now().add(const Duration(days: 1)).toIso8601String(),
      tags: _tagsCtrl.text.split(',').map((t) => t.trim()).where((t) => t.isNotEmpty).toList(),
      memberIds: widget.club?.memberIds ?? [],
    );

    if (widget.club != null) {
      await provider.adminUpdateClub(club);
    } else {
      await provider.adminCreateClub(club);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(widget.club != null ? '✅ Klub yangilandi' : '✅ Klub qo\'shildi'),
        backgroundColor: AppTheme.success,
      ));
      Navigator.pop(context);
    }
  }
}

// =====================
// ADMIN: USERS
// =====================
class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final users = provider.allUsers.isNotEmpty
        ? provider.allUsers
        : [AppData.fakeAdmin, AppData.fakeUser];

    return Scaffold(
      appBar: AppBar(title: const Text('Foydalanuvchilar')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: users.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (ctx, i) {
          final u = users[i];
          return AppCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    color: u.isAdmin ? AppTheme.primary : AppTheme.purple,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      u.name.split(' ').map((p) => p[0]).take(2).join(),
                      style: const TextStyle(color: Colors.white,
                          fontWeight: FontWeight.w700, fontSize: 14,
                          fontFamily: AppTheme.fontFamily),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(u.name, style: AppTheme.labelBold),
                          if (u.isAdmin) ...[
                            const SizedBox(width: 6),
                            BadgeChip(label: '👑 Admin', color: AppTheme.accent, small: true),
                          ],
                        ],
                      ),
                      Text(u.email, style: AppTheme.bodySmall),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${u.xp} XP',
                        style: AppTheme.bodySmall.copyWith(
                            color: AppTheme.primary, fontWeight: FontWeight.w700)),
                    Text('D${u.level}', style: AppTheme.bodySmall),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
