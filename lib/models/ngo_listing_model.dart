import 'package:cloud_firestore/cloud_firestore.dart';

class NgoListingModel {
  final String listingId;
  final String ngoId;
  final String ngoName;
  final String ngoLocation;
  final String type; // food / product
  
  // Food fields
  final String? foodType;
  final int? quantity;
  final String? unit; // kg / packs / members

  // Product fields
  final String? category;
  final String? productName;

  final String availability;
  final DateTime liveUntil;
  final DateTime createdAt;
  final String status; // open / claimed

  NgoListingModel({
    required this.listingId,
    required this.ngoId,
    required this.ngoName,
    required this.ngoLocation,
    required this.type,
    this.foodType,
    this.quantity,
    this.unit,
    this.category,
    this.productName,
    required this.availability,
    required this.liveUntil,
    required this.createdAt,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'listingId': listingId,
      'ngoId': ngoId,
      'ngoName': ngoName,
      'ngoLocation': ngoLocation,
      'type': type,
      'foodType': foodType,
      'quantity': quantity,
      'unit': unit,
      'category': category,
      'productName': productName,
      'availability': availability,
      'liveUntil': Timestamp.fromDate(liveUntil),
      'createdAt': Timestamp.fromDate(createdAt),
      'status': status,
    };
  }

  factory NgoListingModel.fromMap(Map<String, dynamic> map, String documentId) {
    return NgoListingModel(
      listingId: documentId,
      ngoId: map['ngoId'] ?? '',
      ngoName: map['ngoName'] ?? '',
      ngoLocation: map['ngoLocation'] ?? '',
      type: map['type'] ?? 'food',
      foodType: map['foodType'],
      quantity: map['quantity'],
      unit: map['unit'],
      category: map['category'],
      productName: map['productName'],
      availability: map['availability'] ?? '',
      liveUntil: (map['liveUntil'] as Timestamp).toDate(),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      status: map['status'] ?? 'open',
    );
  }
}
