import 'package:flutter/material.dart';
import 'package:noor/app/theme/app_palette.dart';
import 'package:noor/app/theme/app_text_styles.dart';

/// تحكّم مقسّم بعلامة صح على الخيار الحالي.
class SegmentedPicker extends StatelessWidget {
  const SegmentedPicker({
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
    super.key,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: palette.hairline),
      ),
      child: Row(
        children: <Widget>[
          for (int index = 0; index < labels.length; index++) ...<Widget>[
            Expanded(
              child: InkWell(
                onTap: () => onChanged(index),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      if (index == selectedIndex) ...<Widget>[
                        Icon(
                          Icons.check_rounded,
                          size: 15,
                          color: palette.accent,
                        ),
                        const SizedBox(width: 5),
                      ],
                      Text(
                        labels[index],
                        style: AppTextStyles.caption.copyWith(
                          color: index == selectedIndex
                              ? palette.accent
                              : palette.textSecondary,
                          fontSize: 12.5,
                          fontWeight: index == selectedIndex
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (index != labels.length - 1)
              Container(width: 1, height: 22, color: palette.hairline),
          ],
        ],
      ),
    );
  }
}

/// مفتاح تشغيل صغير بزوايا ٦، بلون التمييز عند التشغيل.
class AppToggle extends StatelessWidget {
  const AppToggle({required this.value, required this.onChanged, super.key});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);

    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 38,
        height: 21,
        padding: const EdgeInsets.all(2.5),
        decoration: BoxDecoration(
          color: value ? palette.accent : palette.hairline,
          borderRadius: BorderRadius.circular(6),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 160),
          alignment: value
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          child: Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: value ? palette.onAccent : palette.textSecondary,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      ),
    );
  }
}

/// أربع عيّنات ألوان، علامة الصح على المختارة.
class AccentSwatches extends StatelessWidget {
  const AccentSwatches({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final AppAccent selected;
  final ValueChanged<AppAccent> onSelected;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);

    return Row(
      children: <Widget>[
        for (final AppAccent accent in AppAccent.values) ...<Widget>[
          Expanded(
            child: InkWell(
              onTap: () => onSelected(accent),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  children: <Widget>[
                    Container(
                      height: 40,
                      decoration: BoxDecoration(
                        color: palette.isDark ? accent.onDark : accent.onLight,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: accent == selected
                              ? palette.textPrimary
                              : palette.hairline,
                          width: accent == selected ? 1.5 : 1,
                        ),
                      ),
                      child: accent == selected
                          ? Icon(
                              Icons.check_rounded,
                              size: 18,
                              color: palette.isDark
                                  ? const Color(0xFF15120E)
                                  : const Color(0xFFFCFAF5),
                            )
                          : null,
                    ),
                    const SizedBox(height: 7),
                    Text(
                      accent.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption.copyWith(
                        color: accent == selected
                            ? palette.textPrimary
                            : palette.textSecondary,
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (accent != AppAccent.values.last) const SizedBox(width: 10),
        ],
      ],
    );
  }
}
