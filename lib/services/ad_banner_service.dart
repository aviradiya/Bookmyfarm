import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/ad_banner_model.dart';

class AdBannerService {
  AdBannerService._();
  static final AdBannerService instance = AdBannerService._();
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<AdBannerModel>> watchActiveBanners(String position) {
    return _db.collection('ad_banners')
        .where('position', isEqualTo: position)
        .where('isActive', isEqualTo: true)
        .where('startDate', isLessThanOrEqualTo: Timestamp.now())
        .where('expiryDate', isGreaterThan: Timestamp.now())
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AdBannerModel.fromMap(doc.id, doc.data()))
            .where((banner) => banner.isCurrentlyActive && banner.imageUrl.isNotEmpty)
            .toList());
  }

  Future<void> recordClick(String bannerId) async {
    await _db.collection('ad_banners').doc(bannerId).update({
      'clickCount': FieldValue.increment(1),
      'lastClickedAt': FieldValue.serverTimestamp(),
    });
  }
}
