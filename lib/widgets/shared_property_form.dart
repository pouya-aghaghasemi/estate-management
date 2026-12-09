import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:estate_management/constants/constant.dart';
import 'package:estate_management/models/property_model.dart';

/// اطلاعات مشترک ملک که در پایان فرم به صفحه فروش یا اجاره تحویل داده می‌شود.
class SharedPropertyData {
  final String title;
  final String propertyType;
  final String constructionStatus;
  final String neighborhood;
  final String area;
  final String bedrooms;
  final String yearBuilt;
  final String floor;
  final String totalFloors;
  final String unitsPerFloor;
  final bool isRenovated;

  final String ownerName;
  final String ownerPhone;
  final String ownerSecondPhone;
  final String ownerDescription;

  final bool elevator;
  final bool parking;
  final bool storage;
  final bool balcony;
  final bool furnished;
  final bool cooling;

  final String description;
  final List<String> imagePaths;

  const SharedPropertyData({
    required this.title,
    required this.propertyType,
    required this.constructionStatus,
    required this.neighborhood,
    required this.area,
    required this.bedrooms,
    required this.yearBuilt,
    required this.floor,
    required this.totalFloors,
    required this.unitsPerFloor,
    required this.isRenovated,
    required this.ownerName,
    required this.ownerPhone,
    required this.ownerSecondPhone,
    required this.ownerDescription,
    required this.elevator,
    required this.parking,
    required this.storage,
    required this.balcony,
    required this.furnished,
    required this.cooling,
    required this.description,
    required this.imagePaths,
  });
}

class SharedPropertyForm extends StatefulWidget {
  final PropertyModel? property;

  /// بخش قیمت مخصوص فروش یا اجاره، در مرحله اطلاعات ملک.
  final Widget? priceSection;

  /// بخش قیمت مخصوص فروش یا اجاره، در مرحله بازبینی.
  final Widget? priceReviewSection;

  /// اطلاعات مشترک فرم را برای ذخیره‌سازی به صفحه اصلی تحویل می‌دهد.
  final Future<void> Function(SharedPropertyData data) onSave;

  final String saveButtonText;

  const SharedPropertyForm({
    super.key,
    this.property,
    this.priceSection,
    this.priceReviewSection,
    required this.onSave,
    this.saveButtonText = 'ثبت نهایی ملک',
  });

  @override
  State<SharedPropertyForm> createState() => _SharedPropertyFormState();
}

class _SharedPropertyFormState extends State<SharedPropertyForm> {
  final _propertyFormKey = GlobalKey<FormState>();

  static const int _maxImages = 7;

  final _titleController = TextEditingController();
  final _neighborhoodController = TextEditingController();
  final _areaController = TextEditingController();
  final _yearController = TextEditingController();
  final _floorController = TextEditingController();
  final _totalFloorsController = TextEditingController();
  final _unitsPerFloorController = TextEditingController();
  final _descriptionController = TextEditingController();

  final _ownerNameController = TextEditingController();
  final _ownerPhoneController = TextEditingController();
  final _ownerSecondPhoneController = TextEditingController();
  final _ownerDescriptionController = TextEditingController();

  final ImagePicker _imagePicker = ImagePicker();

  final List<String> _propertyTypes = ['آپارتمان', 'خانه ویلایی'];

  final List<String> _constructionStatuses = ['آماده', 'در حال ساخت', 'نوساز'];

  final List<String> _bedroomOptions = ['1', '2', '3', '4+'];

  String _propertyType = 'آپارتمان';
  String _constructionStatus = '';
  String _bedrooms = '';

  bool _isRenovated = false;

  bool _elevator = false;
  bool _parking = false;
  bool _storage = false;
  bool _balcony = false;
  bool _furnished = false;
  bool _cooling = false;

  bool _isSaving = false;

  int _currentStep = 0;

  List<String> _imagePaths = [];

  @override
  void initState() {
    super.initState();
    _loadProperty();
  }

  void _loadProperty() {
    final property = widget.property;
    if (property == null) return;

    _imagePaths = List<String>.from(property.imagePaths);

    _titleController.text = property.title;
    _neighborhoodController.text = property.neighborhood;
    _areaController.text = property.area;
    _yearController.text = property.yearBuilt;
    _floorController.text = property.floor;
    _totalFloorsController.text = property.totalFloors;
    _unitsPerFloorController.text = property.unitsPerFloor;
    _descriptionController.text = property.description;

    _ownerNameController.text = property.ownerName;
    _ownerPhoneController.text = property.ownerPhone;
    _ownerSecondPhoneController.text = property.ownerSecondPhone;
    _ownerDescriptionController.text = property.ownerDescription;

    if (_propertyTypes.contains(property.propertyType)) {
      _propertyType = property.propertyType;
    }

    if (_constructionStatuses.contains(property.constructionStatus)) {
      _constructionStatus = property.constructionStatus;
    }

    if (_bedroomOptions.contains(property.bedrooms)) {
      _bedrooms = property.bedrooms;
    }

    _isRenovated = property.isRenovated;

    _elevator = property.elevator;
    _parking = property.parking;
    _storage = property.storage;
    _balcony = property.balcony;
    _furnished = property.furnished;
    _cooling = property.cooling;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _neighborhoodController.dispose();
    _areaController.dispose();
    _yearController.dispose();
    _floorController.dispose();
    _totalFloorsController.dispose();
    _unitsPerFloorController.dispose();
    _descriptionController.dispose();

    _ownerNameController.dispose();
    _ownerPhoneController.dispose();
    _ownerSecondPhoneController.dispose();
    _ownerDescriptionController.dispose();

    super.dispose();
  }

  // --------------------------------------------------
  // مدیریت مراحل
  // --------------------------------------------------

  void _goToOwnerStep() {
    if (!_propertyFormKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _currentStep = 1;
    });
  }

  void _goToReviewStep() {
    FocusScope.of(context).unfocus();

    setState(() {
      _currentStep = 2;
    });
  }

  void _goToPropertyStep() {
    FocusScope.of(context).unfocus();

    setState(() {
      _currentStep = 0;
    });
  }

  void _goToOwnerStepBack() {
    FocusScope.of(context).unfocus();

    setState(() {
      _currentStep = 1;
    });
  }

  // --------------------------------------------------
  // انتخاب و مدیریت تصاویر
  // --------------------------------------------------

  Future<void> _pickImages() async {
    try {
      final remaining = _maxImages - _imagePaths.length;

      if (remaining <= 0) {
        _showMessage('حداکثر $_maxImages عکس برای هر ملک مجاز است.');
        return;
      }

      final files = await _imagePicker.pickMultiImage(
        imageQuality: 70,
        maxWidth: 1200,
        maxHeight: 1200,
      );

      if (!mounted || files.isEmpty) return;

      final selectedFiles = files.take(remaining).toList();
      final newImages = <String>[];

      for (final file in selectedFiles) {
        final bytes = await file.readAsBytes();
        final name = file.name.toLowerCase();

        String mimeType = 'image/jpeg';

        if (name.endsWith('.png')) {
          mimeType = 'image/png';
        } else if (name.endsWith('.webp')) {
          mimeType = 'image/webp';
        } else if (name.endsWith('.gif')) {
          mimeType = 'image/gif';
        }

        newImages.add('data:$mimeType;base64,${base64Encode(bytes)}');
      }

      if (!mounted) return;

      setState(() {
        _imagePaths = [..._imagePaths, ...newImages];
      });

      if (files.length > remaining) {
        _showMessage(
          'حداکثر $_maxImages عکس مجاز است؛ فقط $remaining عکس اضافه شد.',
        );
      }
    } catch (e) {
      if (!mounted) return;
      _showMessage('انتخاب عکس ناموفق بود.');
    }
  }

  void _removeImage(int index) {
    setState(() {
      _imagePaths.removeAt(index);
    });
  }

  Widget _imagePlaceholder() {
    return Container(
      width: 120,
      height: 110,
      color: AppColors.appBar,
      alignment: Alignment.center,
      child: const Icon(
        Icons.image_not_supported_outlined,
        color: AppColors.textSecondary,
        size: 30,
      ),
    );
  }

  Widget _buildImagePreview(String image, int index) {
    Widget imageWidget;

    if (image.startsWith('data:image/') && image.contains(',')) {
      try {
        final bytes = base64Decode(image.split(',').last);

        imageWidget = Image.memory(
          bytes,
          width: 120,
          height: 110,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _imagePlaceholder(),
        );
      } catch (_) {
        imageWidget = _imagePlaceholder();
      }
    } else if (image.startsWith('http://') || image.startsWith('https://')) {
      imageWidget = Image.network(
        image,
        width: 120,
        height: 110,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _imagePlaceholder(),
      );
    } else {
      imageWidget = _imagePlaceholder();
    }

    return Stack(
      children: [
        ClipRRect(borderRadius: BorderRadius.circular(10), child: imageWidget),
        Positioned(
          top: 4,
          left: 4,
          child: IconButton(
            tooltip: 'حذف عکس',
            onPressed: () => _removeImage(index),
            icon: const Icon(Icons.close, color: Colors.white, size: 20),
            style: IconButton.styleFrom(
              backgroundColor: Colors.black54,
              padding: const EdgeInsets.all(6),
              minimumSize: const Size(32, 32),
            ),
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // اطلاعات مشترک برای تحویل به صفحه اصلی
  // --------------------------------------------------

  SharedPropertyData _getFormData() {
    return SharedPropertyData(
      title: _titleController.text.trim(),
      propertyType: _propertyType,
      constructionStatus: _constructionStatus,
      neighborhood: _neighborhoodController.text.trim(),
      area: _areaController.text.trim(),
      bedrooms: _bedrooms,
      yearBuilt: _yearController.text.trim(),
      floor: _floorController.text.trim(),
      totalFloors: _totalFloorsController.text.trim(),
      unitsPerFloor: _unitsPerFloorController.text.trim(),
      isRenovated: _isRenovated,
      ownerName: _ownerNameController.text.trim(),
      ownerPhone: _ownerPhoneController.text.trim(),
      ownerSecondPhone: _ownerSecondPhoneController.text.trim(),
      ownerDescription: _ownerDescriptionController.text.trim(),
      elevator: _elevator,
      parking: _parking,
      storage: _storage,
      balcony: _balcony,
      furnished: _furnished,
      cooling: _cooling,
      description: _descriptionController.text.trim(),
      imagePaths: List<String>.from(_imagePaths),
    );
  }

  Future<void> _save() async {
    if (_isSaving) return;

    setState(() {
      _isSaving = true;
    });

    FocusScope.of(context).unfocus();

    try {
      await widget.onSave(_getFormData());
    } catch (e) {
      if (mounted) {
        _showMessage('خطا در ثبت اطلاعات: $e');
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

  // --------------------------------------------------
  // رابط اصلی فرم
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        children: [
          _buildStepIndicator(),
          Expanded(
            child: Form(
              key: _currentStep == 0 ? _propertyFormKey : null,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_currentStep == 0)
                    _buildPropertyStep()
                  else if (_currentStep == 1)
                    _buildOwnerStep()
                  else
                    _buildReviewStep(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // نشانگر مراحل
  // --------------------------------------------------

  Widget _buildStepIndicator() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
      child: Row(
        children: [
          Expanded(
            child: _stepItem(
              number: '۱',
              title: 'اطلاعات ملک',
              active: _currentStep == 0,
              completed: _currentStep > 0,
            ),
          ),
          _stepLine(_currentStep > 0),
          Expanded(
            child: _stepItem(
              number: '۲',
              title: 'اطلاعات مالک',
              active: _currentStep == 1,
              completed: _currentStep > 1,
            ),
          ),
          _stepLine(_currentStep > 1),
          Expanded(
            child: _stepItem(
              number: '۳',
              title: 'بازبینی',
              active: _currentStep == 2,
              completed: false,
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepLine(bool completed) {
    return Container(
      width: 18,
      height: 2,
      color: completed ? AppColors.addFile : const Color(0xFF263449),
    );
  }

  Widget _stepItem({
    required String number,
    required String title,
    required bool active,
    required bool completed,
  }) {
    return Column(
      children: [
        CircleAvatar(
          radius: 15,
          backgroundColor: active || completed
              ? AppColors.addFile
              : AppColors.appBar,
          child: completed
              ? const Icon(Icons.check, size: 17, color: AppColors.white)
              : Text(
                  number,
                  style: TextStyle(
                    color: active ? AppColors.white : AppColors.textSecondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: active ? AppColors.addFile : AppColors.textSecondary,
            fontSize: 11,
            fontWeight: active ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // مرحله اول: اطلاعات ملک
  // --------------------------------------------------

  Widget _buildPropertyStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _fieldLabel('نوع ملک'),
        const SizedBox(height: 8),

        Row(
          children: [
            Expanded(
              child: _selectionCard(
                title: 'آپارتمان',
                selected: _propertyType == 'آپارتمان',
                icon: Icons.apartment,
                onTap: () {
                  setState(() {
                    _propertyType = 'آپارتمان';
                  });
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _selectionCard(
                title: 'خانه ویلایی',
                selected: _propertyType == 'خانه ویلایی',
                icon: Icons.house_outlined,
                onTap: () {
                  setState(() {
                    _propertyType = 'خانه ویلایی';
                  });
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        _fieldLabel('وضعیت ساخت'),
        const SizedBox(height: 8),

        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppColors.appBar,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF263449)),
          ),
          child: Row(
            children: _constructionStatuses.map((status) {
              final selected = _constructionStatus == status;

              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _constructionStatus = status;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 4,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.addFile : Colors.transparent,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      status,
                      style: TextStyle(
                        color: selected
                            ? AppColors.white
                            : AppColors.textSecondary,
                        fontSize: 13,
                        fontWeight: selected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),

        // قیمت فروش یا اجاره از صفحه اصلی دریافت می‌شود.
        if (widget.priceSection != null) ...[
          const SizedBox(height: 20),
          widget.priceSection!,
        ],

        const SizedBox(height: 20),

        _fieldLabel('عنوان فایل', requiredField: true),
        const SizedBox(height: 7),
        _textField(
          controller: _titleController,
          hint: 'مثلاً آپارتمان نوساز قدوسی غربی',
          requiredField: true,
        ),

        const SizedBox(height: 14),

        _fieldLabel('محله', requiredField: true),
        const SizedBox(height: 7),
        _textField(
          controller: _neighborhoodController,
          hint: 'مثلاً فرهنگ شهر',
          requiredField: true,
        ),

        const SizedBox(height: 14),

        Row(
          children: [
            Expanded(
              child: _labeledTextField(
                label: 'متراژ',
                controller: _areaController,
                hint: 'مثلاً 120',
                requiredField: true,
                number: true,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _labeledTextField(
                label: 'تعداد واحد در هر طبقه',
                controller: _unitsPerFloorController,
                hint: 'مثلاً 2',
                number: true,
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        Row(
          children: [
            Expanded(
              child: _labeledTextField(
                label: 'طبقه',
                controller: _floorController,
                hint: 'مثلاً 3',
                number: true,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _labeledTextField(
                label: 'تعداد کل طبقات',
                controller: _totalFloorsController,
                hint: 'مثلاً 5',
                number: true,
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: _labeledTextField(
                label: 'سال ساخت',
                controller: _yearController,
                hint: 'مثلاً 1400',
                number: true,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 1),
                child: _renovatedButton(),
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        _fieldLabel('تعداد خواب'),
        const SizedBox(height: 8),

        Row(
          children: [
            _bedroomCard('1', '۱'),
            const SizedBox(width: 8),
            _bedroomCard('2', '۲'),
            const SizedBox(width: 8),
            _bedroomCard('3', '۳'),
            const SizedBox(width: 8),
            _bedroomCard('4+', '۴+'),
          ],
        ),

        const SizedBox(height: 22),

        _sectionTitle(icon: Icons.photo_library_outlined, title: 'تصاویر ملک'),
        const SizedBox(height: 12),

        InkWell(
          onTap: _pickImages,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 110,
            decoration: BoxDecoration(
              color: AppColors.appBar,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.addFile, width: 1.2),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.add_a_photo_outlined,
                  color: AppColors.addFile,
                  size: 30,
                ),
                SizedBox(height: 8),
                Text(
                  'انتخاب عکس از گالری',
                  style: TextStyle(color: AppColors.textPrimary),
                ),
              ],
            ),
          ),
        ),

        if (_imagePaths.isNotEmpty) ...[
          const SizedBox(height: 12),
          SizedBox(
            height: 110,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _imagePaths.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                return _buildImagePreview(_imagePaths[index], index);
              },
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${_imagePaths.length} عکس انتخاب شده',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ],

        const SizedBox(height: 22),

        _sectionTitle(icon: Icons.description_outlined, title: 'توضیحات ملک'),
        const SizedBox(height: 12),

        TextFormField(
          controller: _descriptionController,
          maxLines: 4,
          textAlign: TextAlign.right,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: _inputDecoration(hint: 'توضیحات ملک را وارد کنید...'),
        ),

        const SizedBox(height: 22),

        _sectionTitle(icon: Icons.checklist_outlined, title: 'امکانات ملک'),
        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: _amenityCard(
                icon: Icons.elevator,
                label: 'آسانسور',
                value: _elevator,
                onTap: () {
                  setState(() => _elevator = !_elevator);
                },
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: _amenityCard(
                icon: Icons.directions_car_outlined,
                label: 'پارکینگ',
                value: _parking,
                onTap: () {
                  setState(() => _parking = !_parking);
                },
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: _amenityCard(
                icon: Icons.warehouse_outlined,
                label: 'انباری',
                value: _storage,
                onTap: () {
                  setState(() => _storage = !_storage);
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        Row(
          children: [
            Expanded(
              child: _amenityCard(
                icon: Icons.balcony_outlined,
                label: 'بالکن',
                value: _balcony,
                onTap: () {
                  setState(() => _balcony = !_balcony);
                },
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: _amenityCard(
                icon: Icons.weekend_outlined,
                label: 'مبله',
                value: _furnished,
                onTap: () {
                  setState(() => _furnished = !_furnished);
                },
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: _amenityCard(
                icon: Icons.ac_unit,
                label: 'سرمایش',
                value: _cooling,
                onTap: () {
                  setState(() => _cooling = !_cooling);
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 28),

        SizedBox(
          height: 52,
          child: ElevatedButton.icon(
            onPressed: _goToOwnerStep,
            icon: const Icon(Icons.arrow_back),
            label: const Text(
              'ادامه و اطلاعات مالک',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            style: _primaryButtonStyle(),
          ),
        ),

        const SizedBox(height: 16),
      ],
    );
  }

  // --------------------------------------------------
  // مرحله دوم: اطلاعات مالک
  // --------------------------------------------------

  Widget _buildOwnerStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionTitle(icon: Icons.person_outline, title: 'اطلاعات مالک'),

        const SizedBox(height: 8),

        const Text(
          'اطلاعات تماس مالک این ملک را وارد کنید.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),

        const SizedBox(height: 22),

        _fieldLabel('نام و نام خانوادگی مالک'),
        const SizedBox(height: 7),
        _textField(
          controller: _ownerNameController,
          hint: 'نام مالک را وارد کنید',
        ),

        const SizedBox(height: 16),

        _fieldLabel('شماره تماس مالک'),
        const SizedBox(height: 7),
        _textField(
          controller: _ownerPhoneController,
          hint: 'مثلاً 09123456789',
          number: true,
        ),

        const SizedBox(height: 16),

        _fieldLabel('شماره تماس دوم'),
        const SizedBox(height: 7),
        _textField(
          controller: _ownerSecondPhoneController,
          hint: 'شماره تماس دوم مالک',
          number: true,
        ),

        const SizedBox(height: 16),

        _fieldLabel('توضیحات مالک'),
        const SizedBox(height: 7),
        TextFormField(
          controller: _ownerDescriptionController,
          maxLines: 4,
          textAlign: TextAlign.right,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: _inputDecoration(hint: 'توضیحات مربوط به مالک...'),
        ),

        const SizedBox(height: 28),

        SizedBox(
          height: 52,
          child: ElevatedButton.icon(
            onPressed: _goToReviewStep,
            icon: const Icon(Icons.arrow_back),
            label: const Text(
              'ادامه و بازبینی اطلاعات',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            style: _primaryButtonStyle(),
          ),
        ),

        const SizedBox(height: 12),

        SizedBox(
          height: 48,
          child: OutlinedButton.icon(
            onPressed: _goToPropertyStep,
            icon: const Icon(Icons.arrow_forward),
            label: const Text('بازگشت به اطلاعات ملک'),
            style: _outlinedButtonStyle(),
          ),
        ),

        const SizedBox(height: 16),
      ],
    );
  }

  // --------------------------------------------------
  // مرحله سوم: بازبینی
  // --------------------------------------------------

  Widget _buildReviewStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionTitle(
          icon: Icons.fact_check_outlined,
          title: 'بازبینی اطلاعات ملک',
        ),

        const SizedBox(height: 8),

        const Text(
          'اطلاعات واردشده را بررسی کنید. در صورت نیاز می‌توانید به مراحل قبل برگردید و آن‌ها را اصلاح کنید.',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
            height: 1.8,
          ),
        ),

        const SizedBox(height: 20),

        _reviewSection(
          title: 'مشخصات اصلی ملک',
          icon: Icons.home_work_outlined,
          onEdit: _goToPropertyStep,
          rows: [
            _reviewRow('عنوان فایل', _value(_titleController.text)),
            _reviewRow('نوع ملک', _propertyType),
            _reviewRow('وضعیت ساخت', _value(_constructionStatus)),
            _reviewRow('محله', _value(_neighborhoodController.text)),
            _reviewRow('متراژ', '${_value(_areaController.text)} متر'),
            _reviewRow(
              'تعداد خواب',
              _bedrooms.isEmpty ? '-' : _bedroomLabel(_bedrooms),
            ),
            _reviewRow('سال ساخت', _value(_yearController.text)),
            _reviewRow('طبقه', _value(_floorController.text)),
            _reviewRow('تعداد کل طبقات', _value(_totalFloorsController.text)),
            _reviewRow(
              'واحد در هر طبقه',
              _value(_unitsPerFloorController.text),
            ),
            _reviewRow('بازسازی شده', _isRenovated ? 'بله' : 'خیر'),
          ],
        ),

        if (widget.priceReviewSection != null) ...[
          const SizedBox(height: 14),
          widget.priceReviewSection!,
        ],

        const SizedBox(height: 14),

        _reviewSection(
          title: 'امکانات و تصاویر',
          icon: Icons.checklist_outlined,
          onEdit: _goToPropertyStep,
          rows: [
            _reviewRow(
              'امکانات انتخاب‌شده',
              _selectedAmenities().isEmpty
                  ? '-'
                  : _selectedAmenities().join('، '),
            ),
            _reviewRow('تعداد تصاویر', '${_imagePaths.length} عکس'),
          ],
        ),

        const SizedBox(height: 14),

        _reviewSection(
          title: 'توضیحات ملک',
          icon: Icons.description_outlined,
          onEdit: _goToPropertyStep,
          rows: [_reviewRow('توضیحات', _value(_descriptionController.text))],
        ),

        const SizedBox(height: 14),

        _reviewSection(
          title: 'اطلاعات مالک',
          icon: Icons.person_outline,
          onEdit: _goToOwnerStepBack,
          rows: [
            _reviewRow('نام مالک', _value(_ownerNameController.text)),
            _reviewRow('شماره تماس', _value(_ownerPhoneController.text)),
            _reviewRow(
              'شماره تماس دوم',
              _value(_ownerSecondPhoneController.text),
            ),
            _reviewRow(
              'توضیحات مالک',
              _value(_ownerDescriptionController.text),
            ),
          ],
        ),

        const SizedBox(height: 28),

        SizedBox(
          height: 54,
          child: ElevatedButton.icon(
            onPressed: _isSaving ? null : _save,
            icon: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.white,
                    ),
                  )
                : const Icon(Icons.check_circle_outline),
            label: Text(
              _isSaving ? 'در حال ثبت...' : widget.saveButtonText,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            style: _primaryButtonStyle(),
          ),
        ),

        const SizedBox(height: 12),

        SizedBox(
          height: 48,
          child: OutlinedButton.icon(
            onPressed: _isSaving ? null : _goToOwnerStepBack,
            icon: const Icon(Icons.arrow_forward),
            label: const Text('بازگشت به اطلاعات مالک'),
            style: _outlinedButtonStyle(),
          ),
        ),

        const SizedBox(height: 16),
      ],
    );
  }

  // --------------------------------------------------
  // ابزارهای طراحی فرم
  // --------------------------------------------------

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

  Widget _labeledTextField({
    required String label,
    required TextEditingController controller,
    String? hint,
    bool requiredField = false,
    bool number = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _fieldLabel(label, requiredField: requiredField),
        const SizedBox(height: 7),
        _textField(
          controller: controller,
          hint: hint,
          requiredField: requiredField,
          number: number,
        ),
      ],
    );
  }

  Widget _textField({
    required TextEditingController controller,
    String? hint,
    bool requiredField = false,
    bool number = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: number
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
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
      decoration: _inputDecoration(hint: hint),
    );
  }

  InputDecoration _inputDecoration({String? hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
      filled: true,
      fillColor: AppColors.appBar,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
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
        borderSide: const BorderSide(color: AppColors.addFile, width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 1.4),
      ),
    );
  }

  Widget _selectionCard({
    required String title,
    required bool selected,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 82,
        decoration: BoxDecoration(
          color: selected
              ? AppColors.addFile.withValues(alpha: 0.16)
              : AppColors.appBar,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.addFile : const Color(0xFF263449),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: selected ? AppColors.addFile : AppColors.textSecondary,
              size: 24,
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                color: selected ? AppColors.addFile : AppColors.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            if (selected) ...[
              const SizedBox(width: 5),
              const Icon(
                Icons.check_circle,
                color: AppColors.addFile,
                size: 17,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _renovatedButton() {
    return InkWell(
      onTap: () {
        setState(() {
          _isRenovated = !_isRenovated;
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 52,
        decoration: BoxDecoration(
          color: _isRenovated
              ? AppColors.addFile.withValues(alpha: 0.16)
              : AppColors.appBar,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _isRenovated ? AppColors.addFile : const Color(0xFF263449),
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          'بازسازی شده',
          style: TextStyle(
            color: _isRenovated ? AppColors.addFile : AppColors.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _bedroomCard(String value, String label) {
    final selected = _bedrooms == value;

    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _bedrooms = _bedrooms == value ? '' : value;
          });
        },
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 48,
          decoration: BoxDecoration(
            color: selected
                ? AppColors.addFile.withValues(alpha: 0.18)
                : AppColors.appBar,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? AppColors.addFile : const Color(0xFF263449),
              width: selected ? 1.5 : 1,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: selected ? AppColors.addFile : AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _amenityCard({
    required IconData icon,
    required String label,
    required bool value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 90,
        decoration: BoxDecoration(
          color: value
              ? AppColors.addFile.withValues(alpha: 0.16)
              : AppColors.appBar,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: value ? AppColors.addFile : const Color(0xFF263449),
            width: value ? 1.4 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 25,
              color: value ? AppColors.addFile : AppColors.textSecondary,
            ),
            const SizedBox(height: 7),
            Text(
              label,
              style: TextStyle(
                color: value ? AppColors.addFile : AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle({required IconData icon, required String title}) {
    return Row(
      children: [
        Icon(icon, color: AppColors.addFile, size: 22),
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

  ButtonStyle _primaryButtonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: AppColors.addFile,
      foregroundColor: AppColors.white,
      disabledBackgroundColor: AppColors.addFile.withValues(alpha: 0.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  ButtonStyle _outlinedButtonStyle() {
    return OutlinedButton.styleFrom(
      foregroundColor: AppColors.addFile,
      side: const BorderSide(color: AppColors.addFile),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  // --------------------------------------------------
  // ابزارهای بازبینی
  // --------------------------------------------------

  String _value(String value) {
    return value.trim().isEmpty ? '-' : value.trim();
  }

  String _bedroomLabel(String value) {
    switch (value) {
      case '1':
        return '۱ خواب';
      case '2':
        return '۲ خواب';
      case '3':
        return '۳ خواب';
      case '4+':
        return '۴ خواب و بیشتر';
      default:
        return '-';
    }
  }

  List<String> _selectedAmenities() {
    final result = <String>[];

    if (_elevator) result.add('آسانسور');
    if (_parking) result.add('پارکینگ');
    if (_storage) result.add('انباری');
    if (_balcony) result.add('بالکن');
    if (_furnished) result.add('مبله');
    if (_cooling) result.add('سرمایش');

    return result;
  }

  Widget _reviewSection({
    required String title,
    required IconData icon,
    required VoidCallback onEdit,
    required List<Widget> rows,
  }) {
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
              Icon(icon, color: AppColors.addFile, size: 20),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              TextButton(
                onPressed: onEdit,
                child: const Text(
                  'ویرایش',
                  style: TextStyle(color: AppColors.addFile, fontSize: 12),
                ),
              ),
            ],
          ),
          const Divider(color: Color(0xFF263449), height: 14),
          ...rows,
        ],
      ),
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
}
