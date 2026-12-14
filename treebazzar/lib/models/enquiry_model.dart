class FarmerEnquiry {
  final String id;
  final String plantId;
  final String plantName;
  final String varietyName;
  final double pricePerPlant;
  final int quantity;
  final double totalEstimatedAmount;
  final String customerName;
  final String customerPhone;
  final String customerLocation;
  final String nurseryId;
  final String nurseryName;
  final String nurseryPhone;
  final DateTime timestamp;
  final String? note;

  FarmerEnquiry({
    required this.id,
    required this.plantId,
    required this.plantName,
    required this.varietyName,
    required this.pricePerPlant,
    required this.quantity,
    required this.totalEstimatedAmount,
    required this.customerName,
    required this.customerPhone,
    required this.customerLocation,
    required this.nurseryId,
    required this.nurseryName,
    required this.nurseryPhone,
    required this.timestamp,
    this.note,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'plantId': plantId,
      'plantName': plantName,
      'varietyName': varietyName,
      'pricePerPlant': pricePerPlant,
      'quantity': quantity,
      'totalEstimatedAmount': totalEstimatedAmount,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'customerLocation': customerLocation,
      'nurseryId': nurseryId,
      'nurseryName': nurseryName,
      'nurseryPhone': nurseryPhone,
      'timestamp': timestamp.toIso8601String(),
      'note': note,
    };
  }

  factory FarmerEnquiry.fromMap(Map<String, dynamic> map, [String? docId]) {
    return FarmerEnquiry(
      id: docId ?? map['id'] ?? '',
      plantId: map['plantId'] ?? '',
      plantName: map['plantName'] ?? '',
      varietyName: map['varietyName'] ?? '',
      pricePerPlant: (map['pricePerPlant'] is num) ? (map['pricePerPlant'] as num).toDouble() : 0.0,
      quantity: (map['quantity'] is num) ? (map['quantity'] as num).toInt() : 1,
      totalEstimatedAmount: (map['totalEstimatedAmount'] is num) ? (map['totalEstimatedAmount'] as num).toDouble() : 0.0,
      customerName: map['customerName'] ?? '',
      customerPhone: map['customerPhone'] ?? '',
      customerLocation: map['customerLocation'] ?? '',
      nurseryId: map['nurseryId'] ?? '',
      nurseryName: map['nurseryName'] ?? '',
      nurseryPhone: map['nurseryPhone'] ?? '',
      timestamp: map['timestamp'] != null ? DateTime.tryParse(map['timestamp'].toString()) ?? DateTime.now() : DateTime.now(),
      note: map['note'],
    );
  }
}
