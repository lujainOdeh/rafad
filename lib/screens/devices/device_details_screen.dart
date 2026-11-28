import 'package:flutter/material.dart';
import 'package:aoun/screens/core/theme/app_colors.dart';

class DeviceDetailsScreen extends StatelessWidget {
  final String imageUrl;
  final String deviceType;
  final String providerName;
  final String loanDuration;
  final String conditionText;
  final String availabilityText;
  final bool isAvailable;
  final VoidCallback? onSendRequest;

  const DeviceDetailsScreen({
    super.key,
    this.imageUrl = 'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=600',
    this.deviceType = 'أجهزة طبية',
    this.providerName = 'اسم الجمعية او الشخص',
    this.loanDuration = 'أسبوعين',
    this.conditionText = 'ممتاز',
    this.availabilityText = 'متاح الآن',
    this.isAvailable = true,
    this.onSendRequest,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        body: Stack(
          children: [
            // دوائر خلفية خارج الكرت
            Positioned(
              top: -40,
              left: -40,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.75),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              bottom: -55,
              right: -45,
              child: Container(
                width: 165,
                height: 165,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                child: Container(
                  width: double.infinity,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.scaffoldBackground.withValues(alpha: 0.96),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.dark.withValues(alpha: 0.14),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Stack(
                      children: [
                        // خطوط منحنية خفيفة داخل الكرت في الأعلى والأسفل
                        Positioned.fill(
                          child: IgnorePointer(
                            child: CustomPaint(
                              painter: _DetailsCurvesPainter(),
                            ),
                          ),
                        ),
                        SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                          child: Column(
                            children: [
                              // الهيدر: زر رجوع يمين + عنوان "تفاصيل الجهاز"
                              SizedBox(
                                height: 38,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: Container(
                                        width: 32,
                                        height: 32,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: AppColors.borderColor,
                                            width: 1.2,
                                          ),
                                        ),
                                        child: IconButton(
                                          padding: EdgeInsets.zero,
                                          icon: const Icon(
                                            Icons.arrow_forward,
                                            size: 17,
                                            color: AppColors.borderColor,
                                          ),
                                          onPressed: () => Navigator.maybePop(context),
                                        ),
                                      ),
                                    ),
                                    const Text(
                                      'تفاصيل الجهاز',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              // صورة الجهاز
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(18),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.dark.withValues(alpha: 0.16),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(18),
                                  child: Image.network(
                                    imageUrl,
                                    width: 215,
                                    height: 195,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      width: 215,
                                      height: 195,
                                      color: AppColors.secondary,
                                      child: const Icon(
                                        Icons.medical_services_outlined,
                                        size: 56,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 22),
                              // صفوف البيانات مع خطوط فاصلة
                              _DetailRow(
                                label: 'نوع الجهاز :',
                                valueWidget: Text(
                                  deviceType,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.borderColor,
                                  ),
                                ),
                              ),
                              _DetailRow(
                                label: 'مقدم من :',
                                valueWidget: Text(
                                  providerName,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.borderColor,
                                  ),
                                ),
                              ),
                              _DetailRow(
                                label: 'مدة الاستعارة :',
                                valueWidget: Text(
                                  loanDuration,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.borderColor,
                                  ),
                                ),
                              ),
                              _DetailRow(
                                label: 'حالة الجهاز :',
                                valueWidget: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.secondary.withValues(alpha: 0.65),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    conditionText,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.borderColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                              _DetailRow(
                                label: 'تاريخ التوفر :',
                                valueWidget: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 11,
                                      height: 11,
                                      decoration: BoxDecoration(
                                        color: isAvailable
                                            ? AppColors.success
                                            : AppColors.borderColor,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      availabilityText,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: onSendRequest,
                                  child: const Text('إرسال الطلب'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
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

class _DetailRow extends StatelessWidget {
  final String label;
  final Widget valueWidget;

  const _DetailRow({
    required this.label,
    required this.valueWidget,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: AppColors.borderColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(child: valueWidget),
            ],
          ),
        ),
        const Divider(height: 1, thickness: 0.8, color: AppColors.secondary),
      ],
    );
  }
}

class _DetailsCurvesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final curvePaint = Paint()
      ..color = AppColors.borderColor.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final topCurve = Path()
      ..moveTo(size.width * 0.55, 0)
      ..quadraticBezierTo(size.width * 0.72, size.height * 0.14, size.width, size.height * 0.10);
    canvas.drawPath(topCurve, curvePaint);

    final bottomCurve = Path()
      ..moveTo(0, size.height * 0.81)
      ..quadraticBezierTo(size.width * 0.45, size.height * 0.86, size.width, size.height * 0.96);
    canvas.drawPath(bottomCurve, curvePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}