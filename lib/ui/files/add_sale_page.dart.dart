import 'package:estate_management/constants/constant.dart';
import 'package:estate_management/models/property_model.dart';
import 'package:estate_management/service/property_storage.dart';
import 'package:estate_management/ui/customers/add_customers_page.dart';
import 'package:estate_management/widgets/shared_property_form.dart';
import 'package:material_ui/material_ui.dart';

class AddPropertyPage extends StatefulWidget {
  final ValueChanged<Map<String, dynamic>>? onSave;
  final PropertyModel? property;

  const AddPropertyPage({super.key, this.onSave, this.property});

  @override
  State<AddPropertyPage> createState() => _AddPropertyPageState();
}

class _AddPropertyPageState extends State<AddPropertyPage> {
  final _priceController = TextEditingController();
  final _pricePerMeterController = TextEditingController();

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    final property = widget.property;

    if (property != null) {
      _priceController.text = property.price;
      _pricePerMeterController.text = property.pricePerMeter;
    }
  }

  @override
  void dispose() {
    _priceController.dispose();
    _pricePerMeterController.dispose();
    super.dispose();
  }

  String _priceForStorage(String value) {
    return value.replaceAll(',', '').trim();
  }

  String _formatPrice(String value) {
    final digits = value.replaceAll(RegExp(r'[^0-9۰-۹٠-٩]'), '');

    final englishDigits = digits
        .replaceAllMapped(
          RegExp(r'[۰-۹]'),
          (match) => String.fromCharCode(match.group(0)!.codeUnitAt(0) - 1728),
        )
        .replaceAllMapped(
          RegExp(r'[٠-٩]'),
          (match) => String.fromCharCode(match.group(0)!.codeUnitAt(0) - 1584),
        );

    return englishDigits.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
  }

  // بخش اختصاصی قیمت فروش
  Widget _buildSalePriceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _fieldLabel('قیمت فروش', requiredField: true),
        const SizedBox(height: 7),
        _priceField(
          controller: _priceController,
          hint: 'مثلاً 400,000,000',
          requiredField: true,
        ),
        const SizedBox(height: 16),
        _fieldLabel('قیمت هر متر مربع'),
        const SizedBox(height: 7),
        _priceField(
          controller: _pricePerMeterController,
          hint: 'مثلاً 500,000,000',
        ),
      ],
    );
  }

  // بخش قیمت در مرحله بازبینی
  Widget _buildSalePriceReview() {
    return AnimatedBuilder(
      animation: Listenable.merge([_priceController, _pricePerMeterController]),
      builder: (context, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _reviewRow(
              'قیمت فروش',
              _priceController.text.trim().isEmpty
                  ? '-'
                  : '${_formatPrice(_priceController.text)} تومان',
            ),
            _reviewRow(
              'قیمت هر متر مربع',
              _pricePerMeterController.text.trim().isEmpty
                  ? '-'
                  : '${_formatPrice(_pricePerMeterController.text)} تومان',
            ),
          ],
        );
      },
    );
  }

  Widget _fieldLabel(String label, {bool requiredField = false}) {
    return Align(
      alignment: Alignment.centerRight,
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: label,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (requiredField)
              const TextSpan(
                text: ' *',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _priceField({
    required TextEditingController controller,
    String? hint,
    bool requiredField = false,
  }) {
    return Row(
      children: [
        Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.appBar,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF263449)),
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
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [ThousandsSeparatorInputFormatter()],
            textAlign: TextAlign.right,
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
            validator: requiredField
                ? (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'این فیلد الزامی است';
                    }
                    return null;
                  }
                : null,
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
              textAlign: TextAlign.start,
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

  // ذخیره فایل فروش
  Future<void> _saveProperty(SharedPropertyData data) async {
    if (_isSaving) return;

    if (_priceController.text.trim().isEmpty) {
      _showMessage('لطفاً قیمت فروش را وارد کنید.');
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final now = DateTime.now();
      final existingProperty = widget.property;

      final property = PropertyModel(
        id: existingProperty?.id ?? now.microsecondsSinceEpoch.toString(),

        title: data.title,
        propertyType: data.propertyType,
        dealType: 'sale',

        neighborhood: data.neighborhood,
        area: data.area,
        bedrooms: data.bedrooms,
        yearBuilt: data.yearBuilt,
        floor: data.floor,

        price: _priceForStorage(_priceController.text),
        pricePerMeter: _priceForStorage(_pricePerMeterController.text),

        constructionStatus: data.constructionStatus,
        totalFloors: data.totalFloors,
        unitsPerFloor: data.unitsPerFloor,
        isRenovated: data.isRenovated,

        ownerName: data.ownerName,
        ownerPhone: data.ownerPhone,
        ownerSecondPhone: data.ownerSecondPhone,
        ownerDescription: data.ownerDescription,

        // حفظ اطلاعات رهن و اجاره در صورت ویرایش
        deposit: existingProperty?.deposit ?? '',
        monthlyRent: existingProperty?.monthlyRent ?? '',
        isRentConvertible: existingProperty?.isRentConvertible ?? false,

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
    } catch (e, stackTrace) {
      debugPrint('خطا در ثبت ملک: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (mounted) {
        _showMessage('خطای ثبت ملک: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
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
            widget.property == null ? 'افزودن فایل فروش' : 'ویرایش فایل ملک',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        body: SafeArea(
          child: SharedPropertyForm(
            property: widget.property,
            priceSection: _buildSalePriceSection(),
            priceReviewSection: _buildSalePriceReview(),
            saveButtonText: widget.property == null
                ? 'ثبت نهایی ملک'
                : 'ذخیره تغییرات',
            onSave: _saveProperty,
          ),
        ),
      ),
    );
  }
}
