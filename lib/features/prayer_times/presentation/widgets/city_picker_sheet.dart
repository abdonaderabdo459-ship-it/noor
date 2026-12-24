import 'package:flutter/material.dart';
import 'package:noor/app/theme/app_colors.dart';
import 'package:noor/app/theme/app_text_styles.dart';
import 'package:noor/core/constants/prayer_locations.dart';
import 'package:noor/core/widgets/soft_chip.dart';

/// ورقة اختيار المدينة وطريقة حساب المواقيت.
class CityPickerSheet extends StatelessWidget {
  const CityPickerSheet({
    required this.selectedLocation,
    required this.selectedMethod,
    required this.onLocationSelected,
    required this.onMethodSelected,
    super.key,
  });

  final PrayerLocation selectedLocation;
  final CalculationMethod selectedMethod;
  final ValueChanged<PrayerLocation> onLocationSelected;
  final ValueChanged<CalculationMethod> onMethodSelected;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.backgroundElevated,
        borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
      ),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.82,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('المدينة', style: AppTextStyles.titleMedium),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: <Widget>[
                            for (final PrayerLocation location
                                in kPrayerLocations)
                              SoftChip(
                                label: location.label,
                                selected: location.id == selectedLocation.id,
                                onTap: () => onLocationSelected(location),
                              ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Text('طريقة الحساب', style: AppTextStyles.titleMedium),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: <Widget>[
                            for (final CalculationMethod method
                                in kCalculationMethods)
                              SoftChip(
                                label: method.label,
                                selected: method.id == selectedMethod.id,
                                onTap: () => onMethodSelected(method),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
