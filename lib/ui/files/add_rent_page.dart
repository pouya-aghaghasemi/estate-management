import 'package:estate_management/constants/constant.dart';
import 'package:estate_management/models/property_model.dart';
import 'package:estate_management/service/property_storage.dart';
import 'package:estate_management/widgets/shared_property_form.dart';
import 'package:material_ui/material_ui.dart';

class AddRentPage extends StatefulWidget {
  final ValueChanged<Map<String, dynamic>>? onSave;
  final PropertyModel? property;

  const AddRentPage({super.key, this.onSave, this.property});

  @override
  State<AddRentPage> createState() => _AddRentPageState();
}

class _AddRentPageState extends State<AddRentPage> {
  final _depositController = TextEditingController();
  final _monthlyRentController = TextEditingController();

  bool _isRentConvertible = false;

  @override
  void initState() {
    super.initState();

    final property = widget.property;

    if (property != null) {
      _depositController.text = property.deposit;
      _monthlyRentController.text = property.monthlyRent;
      _isRentConvertible = property.isRentConvertible;
    }
  }

  @override
  void dispose() {
    _depositController.dispose();
    _monthlyRentController.dispose();
    super.dispose();
  }

  // بخش اختصاصی رهن و اجاره
  Widget _buildRentPriceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionTitle(
          icon: Icons.payments_outlined,
          title: 'شرایط رهن و اجاره',
        ),
        const SizedBox(height: 12),

        _priceField(
          controller: _depositController,
          label: 'مبلغ ودیعه (تومان)',
          hint: 'مثلاً ۵۰۰۰۰۰۰۰۰',
          icon: Icons.account_balance_wallet_outlined,
        ),

        const SizedBox(height: 12),

        _priceField(
          controller: _monthlyRentController,
          label: 'اجاره ماهانه (تومان)',
          hint: 'مثلاً ۱۵۰۰۰۰۰۰',
          icon: Icons.payments_outlined,
        ),

        const SizedBox(height: 12),

        Container(
          decoration: BoxDecoration(
            color: AppColors.appBar,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF263449)),
          ),
          child: SwitchListTile(
            value: _isRentConvertible,
            onChanged: (value) {
              setState(() {
                _isRentConvertible = value;
              });
            },
            activeThumbColor: AppColors.customers,
            thumbColor: WidgetStateProperty.all(AppColors.avatar),
            title: const Text(
              'قابل تبدیل با توافق طرفین',
              style: TextStyle(color: AppColors.textPrimary, fontSize: 14),
            ),
            subtitle: const Text(
              'امکان تغییر مبلغ ودیعه و اجاره با توافق مالک',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
            ),
          ),
        ),
      ],
    );
  }

  // نمایش اطلاعات رهن و اجاره در مرحله بازبینی
  Widget _buildRentPriceReviewSection() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.appBar,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFF263449)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.payments_outlined,
                color: AppColors.customers,
                size: 20,
              ),
              const SizedBox(width: 7),
              const Expanded(
                child: Text(
                  'شرایط رهن و اجاره',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const Divider(color: Color(0xFF263449), height: 20),
          _reviewRow('مبلغ ودیعه', _priceText(_depositController.text)),
          _reviewRow('اجاره ماهانه', _priceText(_monthlyRentController.text)),
          _reviewRow('قابل تبدیل', _isRentConvertible ? 'بله' : 'خیر'),
        ],
      ),
    );
  }

  String _priceText(String value) {
    final text = value.trim();
    return text.isEmpty ? '-' : '$text تومان';
  }

  Widget _priceField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textAlign: TextAlign.right,
      style: const TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: AppColors.iconMuted, size: 21),
        labelStyle: const TextStyle(color: AppColors.textSecondary),
        hintStyle: const TextStyle(color: AppColors.textSecondary),
        filled: true,
        fillColor: AppColors.appBar,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF263449)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF263449)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.customers, width: 1.4),
        ),
      ),
    );
  }

  Widget _sectionTitle({required IconData icon, required String title}) {
    return Row(
      children: [
        Icon(icon, color: AppColors.customers, size: 22),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _reviewRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ثبت نهایی فایل اجاره
  Future<void> _saveProperty(SharedPropertyData data) async {
    if (_depositController.text.trim().isEmpty &&
        _monthlyRentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('حداقل مبلغ ودیعه یا اجاره ماهانه را وارد کنید.'),
        ),
      );
      return;
    }

    final now = DateTime.now();
    final existingProperty = widget.property;

    final property = PropertyModel(
      id: existingProperty?.id ?? now.microsecondsSinceEpoch.toString(),

      title: data.title,
      propertyType: data.propertyType,
      dealType: 'rent',

      neighborhood: data.neighborhood,
      area: data.area,
      bedrooms: data.bedrooms,
      yearBuilt: data.yearBuilt,
      floor: data.floor,

      price: existingProperty?.price ?? '',
      pricePerMeter: existingProperty?.pricePerMeter ?? '',
      deposit: _depositController.text.trim(),
      monthlyRent: _monthlyRentController.text.trim(),
      isRentConvertible: _isRentConvertible,

      constructionStatus: data.constructionStatus,
      totalFloors: data.totalFloors,
      unitsPerFloor: data.unitsPerFloor,
      isRenovated: data.isRenovated,

      ownerName: data.ownerName,
      ownerPhone: data.ownerPhone,
      ownerSecondPhone: data.ownerSecondPhone,
      ownerDescription: data.ownerDescription,

      elevator: data.elevator,
      parking: data.parking,
      storage: data.storage,
      balcony: data.balcony,
      furnished: data.furnished,
      cooling: data.cooling,

      description: data.description,
      imagePaths: List<String>.from(data.imagePaths),

      isActive: existingProperty?.isActive ?? true,
      createdAt: existingProperty?.createdAt ?? now,
    );

    await PropertyStorage.instance.saveProperty(property);

    if (!mounted) return;

    widget.onSave?.call(property.toMap());

    if (widget.onSave == null) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.appBar,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
          title: Text(
            widget.property == null
                ? 'افزودن فایل رهن و اجاره'
                : 'ویرایش فایل اجاره',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        body: SafeArea(
          child: SharedPropertyForm(
            property: widget.property,
            priceSection: _buildRentPriceSection(),
            priceReviewSection: _buildRentPriceReviewSection(),
            saveButtonText: widget.property == null
                ? 'ثبت فایل اجاره'
                : 'ذخیره تغییرات',
            onSave: _saveProperty,
          ),
        ),
      ),
    );
  }
}
