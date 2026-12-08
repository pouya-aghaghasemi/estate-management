import 'dart:convert';

import 'package:estate_management/constants/constant.dart';
import 'package:estate_management/models/property_model.dart';
import 'package:estate_management/service/property_storage.dart';
import 'package:estate_management/ui/files/add_sale_page.dart.dart';
import 'package:estate_management/ui/files/add_rent_page.dart';
import 'package:material_ui/material_ui.dart';

class PropertyDetailsPage extends StatefulWidget {
  final PropertyModel property;

  const PropertyDetailsPage({super.key, required this.property});

  @override
  State<PropertyDetailsPage> createState() => _PropertyDetailsPageState();
}

class _PropertyDetailsPageState extends State<PropertyDetailsPage> {
  late PropertyModel _property;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _property = widget.property;
  }

  Future<void> _editProperty() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) {
          if (_property.dealType == 'rent') {
            return AddRentPage(property: _property);
          } else {
            return AddPropertyPage(property: _property);
          }
        },
      ),
    );

    if (!mounted) return;

    final updated = await PropertyStorage.instance.getPropertyById(
      _property.id,
    );

    if (!mounted) return;

    if (updated != null) {
      setState(() {
        _property = updated;
      });
    }

    if (result == true) {
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _deleteProperty() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'حذف ملک',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'آیا از حذف «${_property.title}» مطمئن هستید؟',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('انصراف', style: TextStyle(color: Colors.white)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    setState(() => _busy = true);

    try {
      await PropertyStorage.instance.deleteProperty(_property.id);

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;

      setState(() => _busy = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حذف ملک ناموفق بود: $e'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  // ---------------- تصاویر ملک ----------------

  Widget _buildPropertyImages() {
    final images = _property.imagePaths
        .where((path) => path.trim().isNotEmpty)
        .toList();

    if (images.isEmpty) {
      return Container(
        height: 190,
        decoration: BoxDecoration(
          color: AppColors.appBar,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Center(
          child: Icon(
            Icons.home_outlined,
            size: 55,
            color: AppColors.textSecondary.withValues(alpha: 0.6),
          ),
        ),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 230,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: images.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () => _showFullImage(images, index),
                child: Container(
                  width: 300,
                  decoration: BoxDecoration(
                    color: AppColors.appBar,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.textSecondary.withValues(alpha: 0.15),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: _buildSingleImage(images[index]),
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 8),

        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            '${images.length} تصویر ملک',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSingleImage(String imagePath) {
    if (imagePath.startsWith('data:image/') && imagePath.contains(',')) {
      try {
        final bytes = base64Decode(imagePath.split(',').last);

        return Image.memory(
          bytes,
          width: 300,
          height: 230,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _imageError(),
        );
      } catch (_) {
        return _imageError();
      }
    }

    if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
      return Image.network(
        imagePath,
        width: 300,
        height: 230,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _imageError(),
      );
    }

    return _imageError();
  }

  Widget _imageError() {
    return Container(
      color: AppColors.appBar,
      alignment: Alignment.center,
      child: Icon(
        Icons.broken_image_outlined,
        size: 42,
        color: AppColors.textSecondary.withValues(alpha: 0.7),
      ),
    );
  }

  void _showFullImage(List<String> images, int initialIndex) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final pageController = PageController(initialPage: initialIndex);

        return Dialog(
          backgroundColor: Colors.black,
          insetPadding: const EdgeInsets.all(12),
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: MediaQuery.of(dialogContext).size.height * 0.75,
                child: PageView.builder(
                  controller: pageController,
                  itemCount: images.length,
                  itemBuilder: (context, index) {
                    return InteractiveViewer(
                      child: Center(child: _buildSingleImage(images[index])),
                    );
                  },
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: IconButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  icon: const Icon(Icons.close, color: Colors.white, size: 30),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ---------------- کارت مشخصات کلیدی ----------------

  Widget _specCard({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 5),
        decoration: BoxDecoration(
          color: AppColors.appBar,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: AppColors.textSecondary.withValues(alpha: 0.13),
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.files, size: 23),
            const SizedBox(height: 8),
            Text(
              value.isEmpty ? 'ثبت نشده' : value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- عنوان بخش‌ها ----------------

  Widget _sectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.files.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.files, size: 19),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- کارت اطلاعات ----------------

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.appBar,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: AppColors.textSecondary.withValues(alpha: 0.14),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(title, icon),
          Divider(
            color: AppColors.textSecondary.withValues(alpha: 0.15),
            height: 12,
          ),
          const SizedBox(height: 6),
          ...children,
        ],
      ),
    );
  }

  Widget _info(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 105,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? 'ثبت نشده' : value,
              textAlign: TextAlign.start,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- قیمت ----------------

  String _formatPrice(String value) {
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');

    if (digits.isEmpty) return 'ثبت نشده';

    final number = int.tryParse(digits);
    if (number == null) return value;

    final formatted = number.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );

    return '$formatted تومان';
  }

  Widget _priceBox({
    required String title,
    required String price,
    required IconData icon,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.files.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.files.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.files),
              const SizedBox(width: 7),
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            price,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- کارت امکانات ----------------

  Widget _featureCard({
    required String title,
    required bool hasFeature,
    required IconData icon,
  }) {
    final color = hasFeature ? Colors.green : Colors.red;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.30)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color.shade400, size: 25),
            const SizedBox(height: 9),
            Text(
              title,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  hasFeature ? Icons.check_circle : Icons.cancel,
                  color: color.shade400,
                  size: 13,
                ),
                const SizedBox(width: 4),
                Text(
                  hasFeature ? 'دارد' : 'ندارد',
                  style: TextStyle(
                    color: color.shade400,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- وضعیت ملک ----------------

  Widget _statusWidget() {
    final color = _property.isActive ? Colors.green : Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            _property.isActive ? 'فعال' : 'غیرفعال',
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- رابط کاربری اصلی ----------------

  @override
  Widget build(BuildContext context) {
    final p = _property;
    final isRent = p.dealType == 'rent';

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,

        appBar: AppBar(
          toolbarHeight: 56,
          backgroundColor: AppColors.appBar,
          elevation: 0,
          titleSpacing: 16,
          iconTheme: const IconThemeData(color: AppColors.textPrimary),
          title: const Text(
            'جزئیات ملک',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        body: _busy
            ? const Center(child: CircularProgressIndicator())
            : SafeArea(
                top: false,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                  children: [
                    // تصاویر
                    _buildPropertyImages(),

                    const SizedBox(height: 18),

                    // عنوان ملک
                    Text(
                      p.title,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 14),

                    // مشخصات کلیدی
                    Row(
                      children: [
                        _specCard(
                          icon: Icons.square_foot,
                          value: '${p.area}',
                          label: 'متراژ (متر)',
                        ),
                        const SizedBox(width: 9),
                        _specCard(
                          icon: Icons.bed_outlined,
                          value: p.bedrooms,
                          label: 'تعداد اتاق',
                        ),
                        const SizedBox(width: 9),
                        _specCard(
                          icon: Icons.home_work_outlined,
                          value: p.propertyType,
                          label: 'نوع ملک',
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // ۱. مشخصات ملک
                    _sectionCard(
                      title: 'مشخصات ملک',
                      icon: Icons.description_outlined,
                      children: [
                        _info('محله', p.neighborhood),
                        _info('سال ساخت', p.yearBuilt),
                        _info('طبقه', p.floor),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // ۲. قیمت و شرایط معامله
                    _sectionCard(
                      title: 'قیمت و شرایط معامله',
                      icon: Icons.payments_outlined,
                      children: [
                        if (isRent) ...[
                          _priceBox(
                            title: 'ودیعه',
                            price: _formatPrice(p.deposit),
                            icon: Icons.account_balance_wallet_outlined,
                          ),
                          const SizedBox(height: 12),
                          _priceBox(
                            title: 'اجاره ماهانه',
                            price: _formatPrice(p.monthlyRent),
                            icon: Icons.calendar_month_outlined,
                          ),
                          const SizedBox(height: 12),
                          _info(
                            'قابل تبدیل',
                            p.isRentConvertible ? 'با توافق طرفین' : 'خیر',
                          ),
                        ] else
                          _priceBox(
                            title: 'قیمت فروش',
                            price: _formatPrice(p.price),
                            icon: Icons.sell_outlined,
                          ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // ۳. امکانات ملک
                    _sectionCard(
                      title: 'امکانات ملک',
                      icon: Icons.apartment_outlined,
                      children: [
                        Row(
                          children: [
                            _featureCard(
                              title: 'پارکینگ',
                              hasFeature: p.parking,
                              icon: Icons.local_parking_outlined,
                            ),
                            const SizedBox(width: 8),
                            _featureCard(
                              title: 'آسانسور',
                              hasFeature: p.elevator,
                              icon: Icons.elevator_outlined,
                            ),
                            const SizedBox(width: 8),
                            _featureCard(
                              title: 'انباری',
                              hasFeature: p.storage,
                              icon: Icons.warehouse_outlined,
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // توضیحات
                    _sectionCard(
                      title: 'توضیحات ملک',
                      icon: Icons.notes_outlined,
                      children: [
                        Text(
                          p.description.trim().isEmpty
                              ? 'توضیحاتی ثبت نشده است.'
                              : p.description,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                            height: 2,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // وضعیت
                    _sectionCard(
                      title: 'وضعیت انتشار ملک',
                      icon: Icons.toggle_on_outlined,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'وضعیت فعلی',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                            _statusWidget(),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

        // نوار ثابت پایین صفحه
        bottomNavigationBar: _busy
            ? null
            : SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  decoration: BoxDecoration(
                    color: AppColors.appBar,
                    border: Border(
                      top: BorderSide(
                        color: AppColors.textSecondary.withValues(alpha: 0.15),
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: SizedBox(
                          height: 48,
                          child: FilledButton.icon(
                            onPressed: _busy ? null : _editProperty,
                            icon: const Icon(Icons.edit_outlined, size: 19),
                            label: const Text(
                              'ویرایش ملک',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.files,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(13),
                              ),
                              elevation: 0,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: SizedBox(
                          height: 48,
                          child: OutlinedButton.icon(
                            onPressed: _busy ? null : _deleteProperty,
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 19,
                            ),
                            label: const Text(
                              'حذف',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red.shade600,
                              side: BorderSide(
                                color: Colors.red.withValues(alpha: 0.35),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(13),
                              ),
                            ),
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
