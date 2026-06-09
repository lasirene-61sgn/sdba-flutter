class CityModel {
  final String city;
  final int totalCustomers;

  CityModel({
    required this.city,
    required this.totalCustomers,
  });

  factory CityModel.fromJson(Map<String, dynamic> json) {
    return CityModel(
      city: json['city'] ?? '',
      totalCustomers: json['total_customers'] ?? 0,
    );
  }
}
