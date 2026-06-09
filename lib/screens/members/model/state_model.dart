class StateModel {
  final String state;
  final int totalCustomers;

  StateModel({required this.state, required this.totalCustomers});

  factory StateModel.fromJson(Map<String, dynamic> json) {
    return StateModel(
      state: json['state'] ?? '',
      totalCustomers: json['total_customers'] ?? 0,
    );
  }
}
