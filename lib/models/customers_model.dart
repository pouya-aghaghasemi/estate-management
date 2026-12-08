class CustomerModel {
  final String id;
  final String name;
  final String phone;

  // برای سازگاری با داده‌های نسخه قدیمی
  final String type;
  final String budget;

  // نقش مخاطب؛ امکان انتخاب چند نقش وجود دارد.
  final List<String> roles;

  // نوع معامله؛ در هر درخواست فقط یک مقدار دارد.
  final String transactionType;

  // دسترسی سازگار برای بخش‌های قدیمی برنامه که هنوز این نام را می‌خوانند.
  List<String> get transactionTypes =>
      transactionType.isEmpty ? const [] : [transactionType];

  // بودجه خرید
  final String minBudget;
  final String maxBudget;

  // مبلغ رهن
  final String minDeposit;
  final String maxDeposit;

  // مبلغ اجاره ماهانه
  final String minRent;
  final String maxRent;

  // متراژ
  final String minArea;
  final String maxArea;

  final String bedrooms;
  final String neighborhood;

  // امکانات موردنظر مشتری
  final List<String> features;

  final String description;

  const CustomerModel({
    required this.id,
    required this.name,
    required this.phone,
    this.type = '',
    this.budget = '',
    this.roles = const [],
    this.transactionType = '',
    this.minBudget = '',
    this.maxBudget = '',
    this.minDeposit = '',
    this.maxDeposit = '',
    this.minRent = '',
    this.maxRent = '',
    this.minArea = '',
    this.maxArea = '',
    this.bedrooms = '',
    this.neighborhood = '',
    this.features = const [],
    this.description = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'type': type,
      'budget': budget,
      'roles': roles,
      'transactionType': transactionType,
      'minBudget': minBudget,
      'maxBudget': maxBudget,
      'minDeposit': minDeposit,
      'maxDeposit': maxDeposit,
      'minRent': minRent,
      'maxRent': maxRent,
      'minArea': minArea,
      'maxArea': maxArea,
      'bedrooms': bedrooms,
      'neighborhood': neighborhood,
      'features': features,
      'description': description,
    };
  }

  factory CustomerModel.fromMap(Map<String, dynamic> map) {
    final oldType = map['type'] as String? ?? '';
    final savedRoles = map['roles'];
    final savedFeatures = map['features'];
    final savedTransaction = map['transactionType'];
    final oldTransactions = map['transactionTypes'];

    // خواندن داده‌های نسخه جدید و همچنین داده‌های نسخه قبلی
    final String transaction;
    if (savedTransaction is String && savedTransaction.isNotEmpty) {
      transaction = savedTransaction;
    } else if (oldTransactions is List && oldTransactions.isNotEmpty) {
      transaction = oldTransactions.first.toString();
    } else if (oldType == 'buyer') {
      transaction = 'خرید';
    } else {
      transaction = '';
    }

    return CustomerModel(
      id: map['id'] as String,
      name: map['name'] as String? ?? '',
      phone: map['phone'] as String? ?? '',

      type: oldType,
      budget: map['budget'] as String? ?? '',

      roles: savedRoles is List
          ? List<String>.from(savedRoles.map((item) => item.toString()))
          : oldType == 'buyer'
          ? ['خواهان خرید']
          : oldType == 'seller'
          ? ['فروشنده']
          : [],

      transactionType: transaction,

      minBudget: map['minBudget'] as String? ?? '',
      maxBudget: map['maxBudget'] as String? ?? '',
      minDeposit: map['minDeposit'] as String? ?? '',
      maxDeposit: map['maxDeposit'] as String? ?? '',
      minRent: map['minRent'] as String? ?? '',
      maxRent: map['maxRent'] as String? ?? '',
      minArea: map['minArea'] as String? ?? '',
      maxArea: map['maxArea'] as String? ?? '',
      bedrooms: map['bedrooms'] as String? ?? '',
      neighborhood: map['neighborhood'] as String? ?? '',
      features: savedFeatures is List
          ? List<String>.from(savedFeatures.map((item) => item.toString()))
          : [],
      description: map['description'] as String? ?? '',
    );
  }
}
