class PropertyModel {
  final String id;
  final String title;
  final String propertyType;
  final String dealType;

  final String neighborhood;
  final String area;
  final String bedrooms;
  final String yearBuilt;
  final String floor;

  // خرید و فروش
  final String price;

  // رهن و اجاره
  final String deposit;
  final String monthlyRent;
  final bool isRentConvertible;

  final bool elevator;
  final bool parking;
  final bool storage;
  final String description;
  final List<String> imagePaths;
  final bool isActive;
  final DateTime createdAt;

  const PropertyModel({
    required this.id,
    required this.title,
    required this.propertyType,
    this.dealType = 'sale',
    required this.neighborhood,
    required this.area,
    required this.bedrooms,
    required this.yearBuilt,
    required this.floor,
    this.price = '',
    this.deposit = '',
    this.monthlyRent = '',
    this.isRentConvertible = false,
    required this.elevator,
    required this.parking,
    required this.storage,
    required this.description,
    this.imagePaths = const [],
    this.isActive = true,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'propertyType': propertyType,
      'dealType': dealType,
      'neighborhood': neighborhood,
      'area': area,
      'bedrooms': bedrooms,
      'yearBuilt': yearBuilt,
      'floor': floor,
      'price': price,
      'deposit': deposit,
      'monthlyRent': monthlyRent,
      'isRentConvertible': isRentConvertible,
      'elevator': elevator,
      'parking': parking,
      'storage': storage,
      'description': description,
      'imagePaths': imagePaths,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory PropertyModel.fromMap(Map<String, dynamic> map) {
    return PropertyModel(
      id: map['id']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      propertyType: map['propertyType']?.toString() ?? 'آپارتمان',
      dealType: map['dealType']?.toString() ?? 'sale',
      neighborhood: map['neighborhood']?.toString() ?? '',
      area: map['area']?.toString() ?? '',
      bedrooms: map['bedrooms']?.toString() ?? '',
      yearBuilt: map['yearBuilt']?.toString() ?? '',
      floor: map['floor']?.toString() ?? '',
      price: map['price']?.toString() ?? '',
      deposit: map['deposit']?.toString() ?? '',
      monthlyRent: map['monthlyRent']?.toString() ?? '',
      isRentConvertible: map['isRentConvertible'] as bool? ?? false,
      elevator: map['elevator'] as bool? ?? false,
      parking: map['parking'] as bool? ?? false,
      storage: map['storage'] as bool? ?? false,
      description: map['description']?.toString() ?? '',
      imagePaths:
          (map['imagePaths'] as List<dynamic>?)
              ?.map((path) => path.toString())
              .toList() ??
          [],
      isActive: map['isActive'] as bool? ?? true,
      createdAt:
          DateTime.tryParse(map['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  PropertyModel copyWith({
    String? title,
    String? propertyType,
    String? dealType,
    String? neighborhood,
    String? area,
    String? bedrooms,
    String? yearBuilt,
    String? floor,
    String? price,
    String? deposit,
    String? monthlyRent,
    bool? isRentConvertible,
    bool? elevator,
    bool? parking,
    bool? storage,
    String? description,
    List<String>? imagePaths,
    bool? isActive,
  }) {
    return PropertyModel(
      id: id,
      title: title ?? this.title,
      propertyType: propertyType ?? this.propertyType,
      dealType: dealType ?? this.dealType,
      neighborhood: neighborhood ?? this.neighborhood,
      area: area ?? this.area,
      bedrooms: bedrooms ?? this.bedrooms,
      yearBuilt: yearBuilt ?? this.yearBuilt,
      floor: floor ?? this.floor,
      price: price ?? this.price,
      deposit: deposit ?? this.deposit,
      monthlyRent: monthlyRent ?? this.monthlyRent,
      isRentConvertible: isRentConvertible ?? this.isRentConvertible,
      elevator: elevator ?? this.elevator,
      parking: parking ?? this.parking,
      storage: storage ?? this.storage,
      description: description ?? this.description,
      imagePaths: imagePaths ?? this.imagePaths,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
    );
  }
}
