import 'package:estate_management/constants/constant.dart';
import 'package:estate_management/models/customers_model.dart';
import 'package:estate_management/service/property_storage.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class AddCustomerPage extends StatefulWidget {
  final ValueChanged<CustomerModel>? onSave;

  const AddCustomerPage({super.key, this.onSave});

  @override
  State<AddCustomerPage> createState() => _AddCustomerPageState();
}

class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9۰-۹٠-٩]'), '');

    final englishDigits = digits
        .replaceAllMapped(
          RegExp(r'[۰-۹]'),
          (match) => String.fromCharCode(match.group(0)!.codeUnitAt(0) - 1728),
        )
        .replaceAllMapped(
          RegExp(r'[٠-٩]'),
          (match) => String.fromCharCode(match.group(0)!.codeUnitAt(0) - 1584),
        );

    final formatted = englishDigits.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class _AddCustomerPageState extends State<AddCustomerPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  // خرید
  final _minBudgetController = TextEditingController();
  final _maxBudgetController = TextEditingController();

  // رهن
  final _minDepositController = TextEditingController();
  final _maxDepositController = TextEditingController();

  // اجاره
  final _minRentController = TextEditingController();
  final _maxRentController = TextEditingController();

  // متراژ
  final _minAreaController = TextEditingController();
  final _maxAreaController = TextEditingController();

  final _neighborhoodController = TextEditingController();
  final _descriptionController = TextEditingController();

  final List<String> _availableRoles = [
    'خواهان خرید',
    'فروشنده',
    'مستأجر',
    'موجر',
    'سرمایه‌گذار',
  ];

  // امکاناتی که مشتری برای ملک در اولویت دارد.
  final List<String> _availableFeatures = [
    'پارکینگ',
    'آسانسور',
    'انباری',
    'بالکن',
    'مبله',
  ];

  final List<String> _selectedRoles = [];
  final List<String> _selectedFeatures = [];

  // نوع معامله تک‌انتخابی است.
  String _selectedTransaction = '';

  String _selectedBedrooms = '';
  bool _isSaving = false;

  bool get _isPurchaseSelected => _selectedTransaction == 'خرید';

  bool get _isRentSelected => _selectedTransaction == 'رهن و اجاره';

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();

    _minBudgetController.dispose();
    _maxBudgetController.dispose();

    _minDepositController.dispose();
    _maxDepositController.dispose();

    _minRentController.dispose();
    _maxRentController.dispose();

    _minAreaController.dispose();
    _maxAreaController.dispose();

    _neighborhoodController.dispose();
    _descriptionController.dispose();

    super.dispose();
  }

  void _toggleSelection(List<String> list, String value) {
    setState(() {
      if (list.contains(value)) {
        list.remove(value);
      } else {
        list.add(value);
      }
    });
  }

  Future<void> _saveCustomer() async {
    if (_isSaving) return;

    if (!_formKey.currentState!.validate()) return;

    if (_selectedRoles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لطفاً نقش مخاطب را انتخاب کنید.')),
      );
      return;
    }

    if (_selectedTransaction.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لطفاً نوع معامله را انتخاب کنید.')),
      );
      return;
    }

    final customer = CustomerModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),

      roles: List<String>.from(_selectedRoles),
      transactionType: _selectedTransaction,

      minBudget: _isPurchaseSelected ? _minBudgetController.text.trim() : '',
      maxBudget: _isPurchaseSelected ? _maxBudgetController.text.trim() : '',

      minDeposit: _isRentSelected ? _minDepositController.text.trim() : '',
      maxDeposit: _isRentSelected ? _maxDepositController.text.trim() : '',

      minRent: _isRentSelected ? _minRentController.text.trim() : '',
      maxRent: _isRentSelected ? _maxRentController.text.trim() : '',

      minArea: _minAreaController.text.trim(),
      maxArea: _maxAreaController.text.trim(),

      bedrooms: _selectedBedrooms,
      neighborhood: _neighborhoodController.text.trim(),
      features: List<String>.from(_selectedFeatures),
      description: _descriptionController.text.trim(),
    );

    setState(() {
      _isSaving = true;
    });

    try {
      await PropertyStorage.instance.saveCustomer(customer);

      if (!mounted) return;

      widget.onSave?.call(customer);

      if (!mounted) return;

      if (widget.onSave == null) {
        Navigator.of(context).pop(customer);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('مشتری با موفقیت ثبت شد.')),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('خطا در ثبت مشتری: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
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
          title: const Text(
            'افزودن مشتری',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // نام
              _buildLabel('نام و نام خانوادگی'),
              const SizedBox(height: 8),
              _buildTextField(
                controller: _nameController,
                hint: 'نام مشتری را وارد کنید',
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'نام مشتری را وارد کنید';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              // شماره تماس
              _buildLabel('شماره تماس'),
              const SizedBox(height: 8),
              _buildTextField(
                controller: _phoneController,
                hint: 'شماره تماس را وارد کنید',
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'شماره تماس را وارد کنید';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              // نقش مخاطب
              _buildLabel('نقش مخاطب'),
              const SizedBox(height: 10),

              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _availableRoles.map((role) {
                  return _buildSelectionOption(
                    title: role,
                    isSelected: _selectedRoles.contains(role),
                    onTap: () => _toggleSelection(_selectedRoles, role),
                  );
                }).toList(),
              ),

              const SizedBox(height: 24),

              // نوع معامله
              _buildLabel('نوع معامله'),
              const SizedBox(height: 10),

              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.appBar,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.white.withValues(alpha: 0.06),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildTransactionOption(
                        title: 'خرید',
                        icon: Icons.home_outlined,
                        isSelected: _isPurchaseSelected,
                        onTap: () {
                          setState(() => _selectedTransaction = 'خرید');
                        },
                      ),
                    ),
                    Expanded(
                      child: _buildTransactionOption(
                        title: 'رهن و اجاره',
                        icon: Icons.real_estate_agent_outlined,
                        isSelected: _isRentSelected,
                        onTap: () {
                          setState(() => _selectedTransaction = 'رهن و اجاره');
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // بودجه خرید
              if (_isPurchaseSelected) ...[
                const SizedBox(height: 24),

                _buildLabel('محدوده بودجه خرید (تومان)'),
                const SizedBox(height: 8),

                Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        controller: _minBudgetController,
                        hint: 'حداقل بودجه',
                        keyboardType: TextInputType.number,
                        useThousandsSeparator: true,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildTextField(
                        controller: _maxBudgetController,
                        hint: 'حداکثر بودجه',
                        keyboardType: TextInputType.number,
                        useThousandsSeparator: true,
                      ),
                    ),
                  ],
                ),
              ],

              // رهن و اجاره
              if (_isRentSelected) ...[
                const SizedBox(height: 24),

                _buildLabel('محدوده مبلغ رهن (تومان)'),
                const SizedBox(height: 8),

                Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        controller: _minDepositController,
                        hint: 'حداقل رهن',
                        keyboardType: TextInputType.number,
                        useThousandsSeparator: true,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildTextField(
                        controller: _maxDepositController,
                        hint: 'حداکثر رهن',
                        keyboardType: TextInputType.number,
                        useThousandsSeparator: true,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                _buildLabel('محدوده اجاره ماهانه (تومان)'),
                const SizedBox(height: 8),

                Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        controller: _minRentController,
                        hint: 'حداقل اجاره',
                        keyboardType: TextInputType.number,
                        useThousandsSeparator: true,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildTextField(
                        controller: _maxRentController,
                        hint: 'حداکثر اجاره',
                        keyboardType: TextInputType.number,
                        useThousandsSeparator: true,
                      ),
                    ),
                  ],
                ),
              ],

              // متراژ
              if (_isPurchaseSelected || _isRentSelected) ...[
                const SizedBox(height: 24),

                _buildLabel('محدوده متراژ (متر)'),
                const SizedBox(height: 8),

                Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        controller: _minAreaController,
                        hint: 'حداقل متراژ',
                        keyboardType: TextInputType.number,
                        useThousandsSeparator: true,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildTextField(
                        controller: _maxAreaController,
                        hint: 'حداکثر متراژ',
                        keyboardType: TextInputType.number,
                        useThousandsSeparator: true,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // تعداد خواب
                _buildLabel('تعداد خواب'),
                const SizedBox(height: 10),

                Center(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 14,
                    runSpacing: 12,
                    children: ['۱', '۲', '۳', '۴+'].map((bedroom) {
                      final isSelected = _selectedBedrooms == bedroom;

                      return InkWell(
                        onTap: () {
                          setState(() {
                            _selectedBedrooms = isSelected ? '' : bedroom;
                          });
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: 65,
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.addCustomer.withValues(alpha: 0.12)
                                : AppColors.appBar,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.addCustomer
                                  : AppColors.white.withValues(alpha: 0.06),
                            ),
                          ),
                          child: Text(
                            bedroom,
                            style: TextStyle(
                              color: isSelected
                                  ? AppColors.addCustomer
                                  : AppColors.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],

              const SizedBox(height: 24),

              // محله
              _buildLabel('محله'),
              const SizedBox(height: 8),
              _buildTextField(
                controller: _neighborhoodController,
                hint: 'محله موردنظر یا محل ملک',
              ),

              const SizedBox(height: 24),

              // اولویت‌های ملک
              _buildLabel('اولویت ها '),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _availableFeatures.map((feature) {
                  return _buildSelectionOption(
                    title: feature,
                    icon: _featureIcon(feature),
                    isSelected: _selectedFeatures.contains(feature),
                    onTap: () => _toggleSelection(_selectedFeatures, feature),
                  );
                }).toList(),
              ),

              const SizedBox(height: 20),

              // توضیحات
              _buildLabel('توضیحات'),
              const SizedBox(height: 8),
              _buildTextField(
                controller: _descriptionController,
                hint: 'توضیحات و نیازهای مشتری...',
                maxLines: 4,
              ),

              const SizedBox(height: 28),

              // دکمه ثبت
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveCustomer,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.addCustomer,
                    foregroundColor: AppColors.background,
                    disabledBackgroundColor: AppColors.addCustomer.withValues(
                      alpha: 0.6,
                    ),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.background,
                          ),
                        )
                      : const Text(
                          'ثبت مشتری',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
    bool useThousandsSeparator = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: useThousandsSeparator
          ? [ThousandsSeparatorInputFormatter()]
          : null,
      maxLines: maxLines,
      validator: validator,
      textDirection: TextDirection.rtl,
      style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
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
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppColors.white.withValues(alpha: 0.06),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.addCustomer,
            width: 1.2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
      ),
    );
  }

  IconData _featureIcon(String feature) {
    switch (feature) {
      case 'پارکینگ':
        return Icons.local_parking_outlined;
      case 'آسانسور':
        return Icons.swap_vert;
      case 'انباری':
        return Icons.storage;
      case 'بالکن':
        return Icons.wb_sunny_outlined;
      case 'مبله':
        return Icons.weekend_outlined;
      default:
        return Icons.check_circle_outline;
    }
  }

  Widget _buildTransactionOption({
    required String title,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.addCustomer.withValues(alpha: 0.14)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: isSelected ? AppColors.addCustomer : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected ? AppColors.addCustomer : AppColors.iconMuted,
            ),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isSelected
                      ? AppColors.addCustomer
                      : AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (isSelected) ...[
              const SizedBox(width: 5),
              Icon(Icons.check_circle, size: 16, color: AppColors.addCustomer),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSelectionOption({
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
    IconData? icon,
    bool expanded = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: expanded ? double.infinity : null,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.addCustomer.withValues(alpha: 0.12)
              : AppColors.appBar,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? AppColors.addCustomer
                : AppColors.white.withValues(alpha: 0.06),
          ),
        ),
        child: Row(
          mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                color: isSelected ? AppColors.addCustomer : AppColors.iconMuted,
                size: 21,
              ),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isSelected
                      ? AppColors.addCustomer
                      : AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (isSelected) ...[
              const SizedBox(width: 6),
              Icon(Icons.check_circle, color: AppColors.addCustomer, size: 17),
            ],
          ],
        ),
      ),
    );
  }
}
