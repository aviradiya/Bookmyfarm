import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/farm_model.dart';

class FarmManagementService {
  FarmManagementService._();
  static final FarmManagementService instance = FarmManagementService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  CollectionReference<Map<String, dynamic>> get _farms => _db.collection('farms');

  Stream<List<FarmModel>> watchOwnerFarms(String ownerId) => _farms
      .where('ownerId', isEqualTo: ownerId)
      .snapshots()
      .map((s) => s.docs.map((d) => FarmModel.fromMap(d.id, d.data())).toList());

  Stream<List<FarmModel>> watchAllFarms() => _farms
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map((d) => FarmModel.fromMap(d.id, d.data())).toList());

  Future<void> createFarm(FarmModel farm) async {
    final ref = _farms.doc();
    final data = farm.toMap()
      ..['isApproved'] = false
      ..['subscriptionEndDate'] = null;
    await ref.set(data);
  }

  Future<void> updateBookedDates(String farmId, List<String> dates) async {
    await _farms.doc(farmId).update({'bookedDates': dates});
  }

  Future<void> approveFarm(String farmId) async {
    await _farms.doc(farmId).update({'isApproved': true});
  }

  Future<void> setSubscription(String farmId, DateTime endDate) async {
    await _farms.doc(farmId).update({
      'subscriptionEndDate': Timestamp.fromDate(endDate),
    });
  }
}
