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
  final String constructionStatus;
  final String pricePerMeter;
  final String totalFloors;
  final String unitsPerFloor;
  final bool isRenovated;

  // اطلاعات مالک
  final String ownerName;
  final String ownerPhone;
  final String ownerSecondPhone;
  final String ownerDescription;

  // رهن و اجاره
  final String deposit;
  final String monthlyRent;
  final bool isRentConvertible;

  // بازه رهن و اجاره در حالت قابل تبدیل
  final String minDeposit;
  final String maxDeposit;
  final String rentAtMinDeposit;
  final String rentAtMaxDeposit;

  // امکانات
  final bool elevator;
  final bool parking;
  final bool storage;
  final bool balcony;
  final bool furnished;
  final bool cooling;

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
    this.constructionStatus = '',
    this.pricePerMeter = '',
    this.totalFloors = '',
    this.unitsPerFloor = '',
    this.isRenovated = false,

    this.ownerName = '',
    this.ownerPhone = '',
    this.ownerSecondPhone = '',
    this.ownerDescription = '',

    this.deposit = '',
    this.monthlyRent = '',
    this.isRentConvertible = false,

    this.minDeposit = '',
    this.maxDeposit = '',
    this.rentAtMinDeposit = '',
    this.rentAtMaxDeposit = '',

    required this.elevator,
    required this.parking,
    required this.storage,
    this.balcony = false,
    this.furnished = false,
    this.cooling = false,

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
      'constructionStatus': constructionStatus,
      'pricePerMeter': pricePerMeter,
      'totalFloors': totalFloors,
      'unitsPerFloor': unitsPerFloor,
      'isRenovated': isRenovated,

      'ownerName': ownerName,
      'ownerPhone': ownerPhone,
      'ownerSecondPhone': ownerSecondPhone,
      'ownerDescription': ownerDescription,

      'deposit': deposit,
      'monthlyRent': monthlyRent,
      'isRentConvertible': isRentConvertible,

      'minDeposit': minDeposit,
      'maxDeposit': maxDeposit,
      'rentAtMinDeposit': rentAtMinDeposit,
      'rentAtMaxDeposit': rentAtMaxDeposit,

      'elevator': elevator,
      'parking': parking,
      'storage': storage,
      'balcony': balcony,
      'furnished': furnished,
      'cooling': cooling,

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
      constructionStatus: map['constructionStatus']?.toString() ?? '',
      pricePerMeter: map['pricePerMeter']?.toString() ?? '',
      totalFloors: map['totalFloors']?.toString() ?? '',
      unitsPerFloor: map['unitsPerFloor']?.toString() ?? '',
      isRenovated: map['isRenovated'] as bool? ?? false,

      ownerName: map['ownerName']?.toString() ?? '',
      ownerPhone: map['ownerPhone']?.toString() ?? '',
      ownerSecondPhone: map['ownerSecondPhone']?.toString() ?? '',
      ownerDescription: map['ownerDescription']?.toString() ?? '',

      deposit: map['deposit']?.toString() ?? '',
      monthlyRent: map['monthlyRent']?.toString() ?? '',
      isRentConvertible: map['isRentConvertible'] as bool? ?? false,

      minDeposit: map['minDeposit']?.toString() ?? '',
      maxDeposit: map['maxDeposit']?.toString() ?? '',
      rentAtMinDeposit: map['rentAtMinDeposit']?.toString() ?? '',
      rentAtMaxDeposit: map['rentAtMaxDeposit']?.toString() ?? '',

      elevator: map['elevator'] as bool? ?? false,
      parking: map['parking'] as bool? ?? false,
      storage: map['storage'] as bool? ?? false,
      balcony: map['balcony'] as bool? ?? false,
      furnished: map['furnished'] as bool? ?? false,
      cooling: map['cooling'] as bool? ?? false,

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
    String? constructionStatus,
    String? pricePerMeter,
    String? totalFloors,
    String? unitsPerFloor,
    bool? isRenovated,

    String? ownerName,
    String? ownerPhone,
    String? ownerSecondPhone,
    String? ownerDescription,

    String? deposit,
    String? monthlyRent,
    bool? isRentConvertible,

    String? minDeposit,
    String? maxDeposit,
    String? rentAtMinDeposit,
    String? rentAtMaxDeposit,

    bool? elevator,
    bool? parking,
    bool? storage,
    bool? balcony,
    bool? furnished,
    bool? cooling,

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
      constructionStatus: constructionStatus ?? this.constructionStatus,
      pricePerMeter: pricePerMeter ?? this.pricePerMeter,
      totalFloors: totalFloors ?? this.totalFloors,
      unitsPerFloor: unitsPerFloor ?? this.unitsPerFloor,
      isRenovated: isRenovated ?? this.isRenovated,

      ownerName: ownerName ?? this.ownerName,
      ownerPhone: ownerPhone ?? this.ownerPhone,
      ownerSecondPhone: ownerSecondPhone ?? this.ownerSecondPhone,
      ownerDescription: ownerDescription ?? this.ownerDescription,

      deposit: deposit ?? this.deposit,
      monthlyRent: monthlyRent ?? this.monthlyRent,
      isRentConvertible: isRentConvertible ?? this.isRentConvertible,

      minDeposit: minDeposit ?? this.minDeposit,
      maxDeposit: maxDeposit ?? this.maxDeposit,
      rentAtMinDeposit: rentAtMinDeposit ?? this.rentAtMinDeposit,
      rentAtMaxDeposit: rentAtMaxDeposit ?? this.rentAtMaxDeposit,

      elevator: elevator ?? this.elevator,
      parking: parking ?? this.parking,
      storage: storage ?? this.storage,
      balcony: balcony ?? this.balcony,
      furnished: furnished ?? this.furnished,
      cooling: cooling ?? this.cooling,

      description: description ?? this.description,
      imagePaths: imagePaths ?? this.imagePaths,
      isActive: isActive ?? this.isActive,

      createdAt: createdAt,
    );
  }
}
