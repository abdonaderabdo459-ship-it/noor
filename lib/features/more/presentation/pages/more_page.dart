import 'package:flutter/material.dart';
import 'package:noor/app/theme/app_colors.dart';
import 'package:noor/app/theme/app_text_styles.dart';
import 'package:noor/core/widgets/glass_panel.dart';
import 'package:noor/core/widgets/section_title.dart';
import 'package:noor/features/recitation/presentation/pages/recitation_page.dart';
import 'package:noor/features/seerah/presentation/pages/seerah_page.dart';
import 'package:noor/features/seerah/presentation/pages/stories_page.dart';
import 'package:noor/features/settings/presentation/pages/settings_page.dart';

/// قسم يجمّع باقي أقسام التطبيق.
class MorePage extends StatelessWidget {
  const MorePage({this.onNavigate, super.key});

  final ValueChanged<int>? onNavigate;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
      children: <Widget>[
        Text('المزيد', style: AppTextStyles.titleLarge),
        const SizedBox(height: 4),
        Text('السيرة، القصص، تسجيل تلاوتك، والإعدادات', style: AppTextStyles.caption),
        const SizedBox(height: 18),
        const SectionTitle(title: 'المحتوى'),
        const SizedBox(height: 10),
        _SectionItem(
          icon: Icons.history_edu_outlined,
          color: AppColors.accent,
          title: 'السيرة النبوية',
          subtitle: 'محطات من حياة النبي صلى الله عليه وسلم',
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const SeerahPage()),
          ),
        ),
        const SizedBox(height: 10),
        _SectionItem(
          icon: Icons.import_contacts_outlined,
          color: AppColors.secondary,
          title: 'قصص إسلامية',
          subtitle: 'قصص من القرآن والتاريخ',
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const StoriesPage()),
          ),
        ),
        const SizedBox(height: 10),
        _SectionItem(
          icon: Icons.library_books_outlined,
          color: AppColors.primary,
          title: 'مكتبة الأحاديث',
          subtitle: 'أحاديث صحيحة مع الشرح',
          onTap: () => onNavigate?.call(3),
        ),
        const SizedBox(height: 22),
        const SectionTitle(title: 'أدواتي'),
        const SizedBox(height: 10),
        _SectionItem(
          icon: Icons.mic_none_outlined,
          color: AppColors.success,
          title: 'تسجيل التلاوة',
          subtitle: 'سجّل صوتك واسمعه',
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const RecitationPage()),
          ),
        ),
        const SizedBox(height: 10),
        _SectionItem(
          icon: Icons.settings_outlined,
          color: AppColors.textSecondary,
          title: 'الإعدادات',
          subtitle: 'المظهر، لوحة الألوان، وحساب المواقيت',
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const SettingsPage()),
          ),
        ),
      ],
    );
  }
}

class _SectionItem extends StatelessWidget {
  const _SectionItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      radius: 10,
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
      onTap: onTap,
      child: Row(
        children: <Widget>[
          Icon(icon, size: 21, color: AppColors.textSecondary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: AppTextStyles.titleMedium),
                const SizedBox(height: 2),
                Text(subtitle, style: AppTextStyles.caption),
              ],
            ),
          ),
          Icon(
            Icons.chevron_left_rounded,
            color: AppColors.textMuted,
            size: 22,
          ),
        ],
      ),
    );
  }
}
