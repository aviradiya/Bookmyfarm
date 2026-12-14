import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/farm_model.dart';

class FirestoreService {
  FirestoreService._();
  static final FirestoreService instance = FirestoreService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<FarmModel>> watchAvailableFarms({String? area}) {
    Query<Map<String, dynamic>> query = _db
        .collection('farms')
        .where('isApproved', isEqualTo: true)
        .where('subscriptionEndDate', isGreaterThan: Timestamp.now());

    return query.snapshots().map((snapshot) {
      final farms = snapshot.docs
          .map((doc) => FarmModel.fromMap(doc.id, doc.data()))
          .where((farm) => farm.visibleToCustomers)
          .toList();
      if (area != null && area.isNotEmpty && area != 'All areas') {
        return farms.where((farm) => farm.area == area).toList();
      }
      return farms;
    });
  }

  Future<FarmModel?> getFarm(String farmId) async {
    final doc = await _db.collection('farms').doc(farmId).get();
    if (!doc.exists || doc.data() == null) return null;
    final farm = FarmModel.fromMap(doc.id, doc.data()!);
    return farm.visibleToCustomers ? farm : null;
  }
}
