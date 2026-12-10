import 'package:estate_management/constants/constant.dart';
import 'package:estate_management/models/property_model.dart';
import 'package:estate_management/service/property_storage.dart';
import 'package:estate_management/ui/customers/add_customers_page.dart';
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

  final _minDepositController = TextEditingController();
  final _maxDepositController = TextEditingController();
  final _rentAtMinDepositController = TextEditingController();
  final _rentAtMaxDepositController = TextEditingController();

  bool _isRentConvertible = false;

  @override
  void initState() {
    super.initState();

    final property = widget.property;

    if (property != null) {
      _depositController.text = property.deposit;
      _monthlyRentController.text = property.monthlyRent;

      _isRentConvertible = property.isRentConvertible;

      _minDepositController.text = property.minDeposit;
      _maxDepositController.text = property.maxDeposit;
      _rentAtMinDepositController.text = property.rentAtMinDeposit;
      _rentAtMaxDepositController.text = property.rentAtMaxDeposit;

      // سازگاری با فایل‌های قدیمی قابل تبدیل
      if (_isRentConvertible) {
        if (_minDepositController.text.isEmpty) {
          _minDepositController.text = property.deposit;
        }

        if (_rentAtMinDepositController.text.isEmpty) {
          _rentAtMinDepositController.text = property.monthlyRent;
        }
      }
    }
  }

  @override
  void dispose() {
    _depositController.dispose();
    _monthlyRentController.dispose();

    _minDepositController.dispose();
    _maxDepositController.dispose();
    _rentAtMinDepositController.dispose();
    _rentAtMaxDepositController.dispose();

    super.dispose();
  }

  String _priceForStorage(String value) {
    return value
        .replaceAll(',', '')
        .replaceAll('٬', '')
        .replaceAllMapped(
          RegExp(r'[۰-۹]'),
          (match) => String.fromCharCode(match.group(0)!.codeUnitAt(0) - 1728),
        )
        .replaceAllMapped(
          RegExp(r'[٠-٩]'),
          (match) => String.fromCharCode(match.group(0)!.codeUnitAt(0) - 1584),
        )
        .trim();
  }

  String _formatPrice(String value) {
    final digits = value
        .replaceAll(',', '')
        .replaceAll(RegExp(r'[^0-9۰-۹٠-٩]'), '')
        .replaceAll('۰', '0')
        .replaceAll('۱', '1')
        .replaceAll('۲', '2')
        .replaceAll('۳', '3')
        .replaceAll('۴', '4')
        .replaceAll('۵', '5')
        .replaceAll('۶', '6')
        .replaceAll('۷', '7')
        .replaceAll('۸', '8')
        .replaceAll('۹', '9')
        .replaceAll('٠', '0')
        .replaceAll('١', '1')
        .replaceAll('٢', '2')
        .replaceAll('٣', '3')
        .replaceAll('٤', '4')
        .replaceAll('٥', '5')
        .replaceAll('٦', '6')
        .replaceAll('٧', '7')
        .replaceAll('٨', '8')
        .replaceAll('٩', '9');

    if (digits.isEmpty) return '-';

    final number = int.tryParse(digits);
    if (number == null) return '-';

    final text = number.toString();
    return text.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );
  }

  // بخش قیمت رهن و اجاره
  Widget _buildRentPriceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_isRentConvertible) ...[
          Row(
            children: [
              Expanded(
                child: _priceField(
                  controller: _minDepositController,
                  label: 'کف رهن',
                  hint: 'مبلغ حداقل رهن',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _priceField(
                  controller: _maxDepositController,
                  label: 'سقف رهن',
                  hint: 'مبلغ حداکثر رهن',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _priceField(
                  controller: _rentAtMinDepositController,
                  label: 'اجاره در کف رهن',
                  hint: 'مبلغ اجاره',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _priceField(
                  controller: _rentAtMaxDepositController,
                  label: 'اجاره در سقف رهن',
                  hint: 'مبلغ اجاره',
                ),
              ),
            ],
          ),
        ] else ...[
          _priceField(
            controller: _depositController,
            label: 'مبلغ ودیعه',
            hint: 'مثلاً ۵۰۰۰۰۰۰۰۰',
          ),
          const SizedBox(height: 12),
          _priceField(
            controller: _monthlyRentController,
            label: 'اجاره ماهانه',
            hint: 'مثلاً ۱۵۰۰۰۰۰۰',
          ),
        ],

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
            activeThumbColor: AppColors.addFile,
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

  Widget _priceField({
    required TextEditingController controller,
    required String label,
    required String hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 7, right: 3),
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Row(
          children: [
            Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.appBar,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.avatar),
              ),
              child: const Text(
                'تومان',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextFormField(
                controller: controller,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [ThousandsSeparatorInputFormatter()],
                textAlign: TextAlign.right,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                ),
                decoration: InputDecoration(
                  hintText: hint,
                  hintStyle: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                  filled: true,
                  fillColor: AppColors.appBar,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 15,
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
                    borderSide: const BorderSide(
                      color: AppColors.addFile,
                      width: 1.4,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // نمایش قیمت‌ها در مرحله بازبینی
  Widget _buildRentPriceReviewSection() {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _depositController,
        _monthlyRentController,
        _minDepositController,
        _maxDepositController,
        _rentAtMinDepositController,
        _rentAtMaxDepositController,
      ]),
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.appBar,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF263449)),
          ),
          child: Column(
            children: [
              if (_isRentConvertible) ...[
                _reviewRow('کف رهن', _priceText(_minDepositController.text)),
                _reviewRow('سقف رهن', _priceText(_maxDepositController.text)),
                _reviewRow(
                  'اجاره در کف رهن',
                  _priceText(_rentAtMinDepositController.text),
                ),
                _reviewRow(
                  'اجاره در سقف رهن',
                  _priceText(_rentAtMaxDepositController.text),
                ),
              ] else ...[
                _reviewRow('مبلغ ودیعه', _priceText(_depositController.text)),
                _reviewRow(
                  'اجاره ماهانه',
                  _priceText(_monthlyRentController.text),
                ),
              ],
              const Divider(),
              _reviewRow('قابل تبدیل', _isRentConvertible ? 'بله' : 'خیر'),
            ],
          ),
        );
      },
    );
  }

  String _priceText(String value) {
    final text = value.trim();
    return text.isEmpty ? '-' : '${_formatPrice(text)} تومان';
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
    if (_isRentConvertible) {
      if (_minDepositController.text.trim().isEmpty ||
          _maxDepositController.text.trim().isEmpty ||
          _rentAtMinDepositController.text.trim().isEmpty ||
          _rentAtMaxDepositController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('لطفاً هر چهار مبلغ رهن و اجاره را وارد کنید.'),
          ),
        );
        return;
      }
    } else {
      if (_depositController.text.trim().isEmpty &&
          _monthlyRentController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('حداقل مبلغ ودیعه یا اجاره ماهانه را وارد کنید.'),
          ),
        );
        return;
      }
    }

    final now = DateTime.now();
    final existingProperty = widget.property;

    final minDeposit = _priceForStorage(_minDepositController.text);
    final maxDeposit = _priceForStorage(_maxDepositController.text);
    final rentAtMinDeposit = _priceForStorage(_rentAtMinDepositController.text);
    final rentAtMaxDeposit = _priceForStorage(_rentAtMaxDepositController.text);

    final deposit = _isRentConvertible
        ? minDeposit
        : _priceForStorage(_depositController.text);

    final monthlyRent = _isRentConvertible
        ? rentAtMinDeposit
        : _priceForStorage(_monthlyRentController.text);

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

      deposit: deposit,
      monthlyRent: monthlyRent,
      isRentConvertible: _isRentConvertible,

      minDeposit: minDeposit,
      maxDeposit: maxDeposit,
      rentAtMinDeposit: rentAtMinDeposit,
      rentAtMaxDeposit: rentAtMaxDeposit,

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
