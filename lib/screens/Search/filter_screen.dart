import 'package:flutter/material.dart';
import 'package:aoun/screens/core/theme/app_colors.dart';
import 'package:aoun/screens/users_auth/auth_shared_widgets.dart';

class FilterScreen extends StatefulWidget {
  final ValueChanged<Map<String, dynamic>>? onApply;

  const FilterScreen({super.key, this.onApply});

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  String? _selectedDeviceType;
  String? _selectedGovernorate;
  String? _selectedCondition;
  bool _availableForLoan = false;
  bool _availableForDonation = false;

  final List<String> _deviceTypes = [
    'أجهزة طبية',
    'كراسي متحركة',
    'أجهزة تنفس',
    'معدات منزلية',
  ];

  final List<String> _governorates = [
    'عمان',
    'إربد',
    'الزرقاء',
    'الكرك',
    'العقبة',
  ];

  final List<String> _conditions = [
    'ممتاز',
    'جيد جدًا',
    'جيد',
  ];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        body: Stack(
          children: [
            // دائرة علوية يسار
            Positioned(
              top: -55,
              left: -55,
              child: Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  color: AppColors.softBlobBeige.withValues(alpha: 0.8),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            // الموجات السفلية ثلاثية الطبقات
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _FilterBottomWavesPainter(),
                ),
              ),
            ),
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 140),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // الهيدر: زر رجوع يمين + عنوان "الفلاتر" بالوسط
                    SizedBox(
                      height: 40,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Align(
                            alignment: Alignment.centerRight,
                            child: Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.borderColor, width: 1.2),
                              ),
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                icon: const Icon(
                                  Icons.arrow_forward,
                                  size: 18,
                                  color: AppColors.borderColor,
                                ),
                                onPressed: () => Navigator.maybePop(context),
                              ),
                            ),
                          ),
                          const Text(
                            'الفلاتر',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'حدد الخيارات المناسبة لبحثك',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.borderColor,
                      ),
                    ),
                    const SizedBox(height: 18),
                    _FilterDropdownField(
                      label: 'نوع الجهاز',
                      hint: 'اختار نوع الجهاز',
                      value: _selectedDeviceType,
                      items: _deviceTypes,
                      onChanged: (v) => setState(() => _selectedDeviceType = v),
                    ),
                    const SizedBox(height: 16),
                    _FilterDropdownField(
                      label: 'المحافظة',
                      hint: 'اختار المحافظة',
                      value: _selectedGovernorate,
                      items: _governorates,
                      onChanged: (v) => setState(() => _selectedGovernorate = v),
                    ),
                    const SizedBox(height: 16),
                    _FilterDropdownField(
                      label: 'حالة الجهاز',
                      hint: 'اختار حالة الجهاز',
                      value: _selectedCondition,
                      items: _conditions,
                      onChanged: (v) => setState(() => _selectedCondition = v),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'النوع',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.borderColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _FilterCheckboxRow(
                      label: 'متاح للاستعارة',
                      value: _availableForLoan,
                      onChanged: (v) => setState(() => _availableForLoan = v ?? false),
                    ),
                    _FilterCheckboxRow(
                      label: 'متاح للتبرع',
                      value: _availableForDonation,
                      onChanged: (v) => setState(() => _availableForDonation = v ?? false),
                    ),
                    const SizedBox(height: 28),
                    Center(
                      child: RafadPrimaryButton(
                        text: 'تطبيق',
                        onPressed: () {
                          widget.onApply?.call({
                            'deviceType': _selectedDeviceType,
                            'governorate': _selectedGovernorate,
                            'condition': _selectedCondition,
                            'loan': _availableForLoan,
                            'donation': _availableForDonation,
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterDropdownField extends StatelessWidget {
  final String label;
  final String hint;
  final String? value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  const _FilterDropdownField({
    required this.label,
    required this.hint,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.borderColor,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: AppColors.cardBackground.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.secondary, width: 1.2),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.dark),
              hint: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  hint,
                  style: const TextStyle(fontSize: 12.5, color: AppColors.borderColor),
                ),
              ),
              items: items
                  .map(
                    (item) => DropdownMenuItem<String>(
                      value: item,
                      alignment: Alignment.centerRight,
                      child: Text(
                        item,
                        style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}

class _FilterCheckboxRow extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool?> onChanged;

  const _FilterCheckboxRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.borderColor,
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 20,
              height: 20,
              child: Checkbox(
                value: value,
                onChanged: onChanged,
                activeColor: AppColors.primary,
                checkColor: AppColors.textLight,
                side: const BorderSide(color: AppColors.secondary, width: 1.4),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterBottomWavesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final goldStroke = Paint()
      ..color = AppColors.accentGold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final baseY = size.height * 0.83;

    final layer1 = Path()
      ..moveTo(0, baseY + 8)
      ..quadraticBezierTo(size.width * 0.25, baseY - 22, size.width * 0.55, baseY + 8)
      ..quadraticBezierTo(size.width * 0.82, baseY + 34, size.width, baseY - 12)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(layer1, Paint()..color = AppColors.secondary);
    canvas.drawPath(layer1, goldStroke);

    final layer2 = Path()
      ..moveTo(0, baseY + 34)
      ..quadraticBezierTo(size.width * 0.35, baseY + 10, size.width * 0.68, baseY + 38)
      ..quadraticBezierTo(size.width * 0.88, baseY + 52, size.width, baseY + 18)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(layer2, Paint()..color = AppColors.mutedMauve);
    canvas.drawPath(layer2, goldStroke);

    final layer3 = Path()
      ..moveTo(0, baseY + 60)
      ..quadraticBezierTo(size.width * 0.42, baseY + 42, size.width * 0.76, baseY + 64)
      ..quadraticBezierTo(size.width * 0.92, baseY + 74, size.width, baseY + 48)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(layer3, Paint()..color = AppColors.dark);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}