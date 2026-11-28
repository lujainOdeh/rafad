import 'package:flutter/material.dart';
import 'package:aoun/screens/core/theme/app_colors.dart';
import 'package:aoun/screens/users_auth/auth_shared_widgets.dart';


class SearchResultItem {
  final String title;
  final String subtitle;
  final String imageUrl;
  final bool isDevice;
  final bool isAvailable;
  final String? badgeText;

  const SearchResultItem({
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.isDevice,
    this.isAvailable = true,
    this.badgeText,
  });
}

class SearchResultsScreen extends StatefulWidget {
  final VoidCallback? onFilterTap;
  final ValueChanged<SearchResultItem>? onItemTap;

  const SearchResultsScreen({
    super.key,
    this.onFilterTap,
    this.onItemTap,
  });

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  final TextEditingController _searchController = TextEditingController();

  final List<SearchResultItem> _items = const [
    SearchResultItem(
      title: 'اسم الجهاز',
      subtitle: 'وصف مختصر للجهاز',
      imageUrl: 'https://images.unsplash.com/photo-1584515933487-779824d29309?w=500',
      isDevice: true,
      isAvailable: true,
      badgeText: 'متاح للاستعارة',
    ),
    SearchResultItem(
      title: 'جمعية خيرية',
      subtitle: 'جهة مرخصة للتحقق من الحالات',
      imageUrl: 'https://images.unsplash.com/photo-1593113598332-cd288d649433?w=500',
      isDevice: false,
    ),
    SearchResultItem(
      title: 'جمعية خيرية',
      subtitle: 'جهة مرخصة للتحقق من الحالات',
      imageUrl: 'https://images.unsplash.com/photo-1593113598332-cd288d649433?w=500',
      isDevice: false,
    ),
    SearchResultItem(
      title: 'اسم الجهاز',
      subtitle: 'وصف مختصر للجهاز',
      imageUrl: 'https://images.unsplash.com/photo-1584515933487-779824d29309?w=500',
      isDevice: true,
      isAvailable: true,
      badgeText: 'متاح للاستعارة',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: CornerCirclesBackground(
        topLeftColor: AppColors.softBlobBeige,
        bottomRightColor: AppColors.primary,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 10),
            // شريط علوي: زر رجوع يمين + اسم التطبيق وسط + إشعارات وقائمة يسار
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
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
                  const Text(
                    'رَفد',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.notifications_none, color: AppColors.dark, size: 24),
                        onPressed: () {},
                      ),
                      IconButton(
                        icon: const Icon(Icons.menu, color: AppColors.dark, size: 24),
                        onPressed: () {},
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // حقل البحث مع زر الفلترة
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.cardBackground.withValues(alpha: 0.78),
                  borderRadius: BorderRadius.circular(23),
                  border: Border.all(color: AppColors.secondary, width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.dark.withValues(alpha: 0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.tune, color: AppColors.dark, size: 20),
                      onPressed: widget.onFilterTap,
                    ),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        textAlign: TextAlign.right,
                        style: const TextStyle(color: AppColors.textPrimary, fontSize: 13.5),
                        decoration: const InputDecoration(
                          hintText: 'ابحث عن جهاز أو جمعية..',
                          hintStyle: TextStyle(color: AppColors.borderColor, fontSize: 13),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(left: 14),
                      child: Icon(Icons.search, color: AppColors.borderColor, size: 20),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            // عناوين النتائج
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'نتائج البحث',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'الأجهزة والجمعيات المتاحة',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AppColors.borderColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // قائمة الكروت
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                itemCount: _items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 14),
                itemBuilder: (context, index) {
                  final item = _items[index];
                  return _SearchResultCard(
                    item: item,
                    onTap: () => widget.onItemTap?.call(item),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchResultCard extends StatelessWidget {
  final SearchResultItem item;
  final VoidCallback onTap;

  const _SearchResultCard({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cardBackground.withValues(alpha: 0.88),
      borderRadius: BorderRadius.circular(18),
      elevation: 2,
      shadowColor: AppColors.dark.withValues(alpha: 0.12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.secondary, width: 1.0),
          ),
          child: Row(
            children: [
              // النصوص وشارة الحالة على اليمين
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (item.isDevice && item.isAvailable) ...[
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Colors.green,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                          ],
                          Text(
                            item.title,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        item.subtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.borderColor,
                        ),
                      ),
                      if (item.badgeText != null) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppColors.scaffoldBackground,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.secondary, width: 0.9),
                          ),
                          child: Text(
                            item.badgeText!,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.borderColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // صورة الجهاز أو الجمعية على اليسار
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.network(
                  item.imageUrl,
                  width: 118,
                  height: 92,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 118,
                    height: 92,
                    color: AppColors.secondary,
                    child: const Icon(Icons.image_not_supported, color: AppColors.primary),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}