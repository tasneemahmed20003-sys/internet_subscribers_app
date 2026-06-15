class Subscriber {
  final int? id;
  final String name;
  final String phone;
  final String address;
  final String packageName;
  final double monthlyPrice;
  final String startDate;
  final String endDate;
  final String paymentStatus;
  final String notes;
  final int isSynced;

  Subscriber({
    this.id,
    required this.name,
    required this.phone,
    required this.address,
    required this.packageName,
    required this.monthlyPrice,
    required this.startDate,
    required this.endDate,
    required this.paymentStatus,
    required this.notes,
    this.isSynced = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'address': address,
      'packageName': packageName,
      'monthlyPrice': monthlyPrice,
      'startDate': startDate,
      'endDate': endDate,
      'paymentStatus': paymentStatus,
      'notes': notes,
      'isSynced': isSynced,
    };
  }

  factory Subscriber.fromMap(Map<String, dynamic> map) {
    return Subscriber(
      id: map['id'],
      name: map['name'],
      phone: map['phone'],
      address: map['address'],
      packageName: map['packageName'],
      monthlyPrice: map['monthlyPrice'],
      startDate: map['startDate'],
      endDate: map['endDate'],
      paymentStatus: map['paymentStatus'],
      notes: map['notes'],
      isSynced: map['isSynced'],
    );
  }
}