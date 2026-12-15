import 'package:cloud_firestore/cloud_firestore.dart';

class AdBannerModel {
  const AdBannerModel({
    required this.id,
    required this.businessName,
    required this.category,
    required this.imageUrl,
    required this.position,
    this.whatsappNumber = '',
    this.phone = '',
    this.link = '',
    this.clickCount = 0,
    this.isActive = false,
    this.startDate,
    this.expiryDate,
  });

  final String id, businessName, category, imageUrl, position;
  final String whatsappNumber, phone, link;
  final int clickCount;
  final bool isActive;
  final DateTime? startDate, expiryDate;

  bool get isCurrentlyActive {
    final now = DateTime.now();
    return isActive &&
        (startDate == null || !startDate!.isAfter(now)) &&
        (expiryDate == null || expiryDate!.isAfter(now));
  }

  factory AdBannerModel.fromMap(String id, Map<String, dynamic> map) {
    DateTime? date(dynamic value) => value is Timestamp ? value.toDate() : value is DateTime ? value : null;
    return AdBannerModel(
      id: id,
      businessName: map['businessName'] as String? ?? '',
      category: map['category'] as String? ?? '',
      imageUrl: map['imageUrl'] as String? ?? '',
      position: map['position'] as String? ?? 'in_feed',
      whatsappNumber: map['whatsappNumber'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      link: map['link'] as String? ?? '',
      clickCount: (map['clickCount'] as num?)?.toInt() ?? 0,
      isActive: map['isActive'] as bool? ?? false,
      startDate: date(map['startDate']),
      expiryDate: date(map['expiryDate']),
    );
  }
}
