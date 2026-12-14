import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../models/farm_model.dart';
import '../../services/farm_management_service.dart';

class SuperAdminScreen extends StatelessWidget {
  const SuperAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('BookMyFarm Admin')),
      body: StreamBuilder<List<FarmModel>>(
        stream: FarmManagementService.instance.watchAllFarms(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text('Unable to load farms. Check admin access and Firestore rules.'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final farms = snapshot.data!;
          if (farms.isEmpty) return const Center(child: Text('No farm submissions yet.'));
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: farms.length,
            itemBuilder: (context, index) {
              final farm = farms[index];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(farm.farmName, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text('${farm.area} · ${farm.address}'),
                      Text('Owner: ${farm.ownerName} · ${farm.ownerPhone}'),
                      Text('Status: ${farm.isApproved ? 'Approved' : 'Pending'}'),
                      Text('Subscription: ${farm.subscriptionEndDate == null ? 'Not set' : farm.subscriptionEndDate!.toLocal().toString().split(' ').first}'),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (!farm.isApproved)
                            ElevatedButton.icon(
                              onPressed: () async {
                                try {
                                  await FarmManagementService.instance.approveFarm(farm.id);
                                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Farm approved.')));
                                } catch (_) {
                                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Approval failed. Check admin permissions.')));
                                }
                              },
                              icon: const Icon(Icons.verified_outlined),
                              label: const Text('Approve'),
                            ),
                          OutlinedButton.icon(
                            onPressed: () => _setSubscription(context, farm),
                            icon: const Icon(Icons.card_membership),
                            label: const Text('Set / renew 1 year'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _setSubscription(BuildContext context, FarmModel farm) async {
    final now = DateTime.now();
    final base = farm.subscriptionEndDate != null && farm.subscriptionEndDate!.isAfter(now)
        ? farm.subscriptionEndDate!
        : now;
    final end = DateTime(base.year + 1, base.month, base.day);
    try {
      await FarmManagementService.instance.setSubscription(farm.id, end);
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Subscription active until ${end.toLocal().toString().split(' ').first}.')));
    } catch (_) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Subscription update failed. Check admin permissions.')));
    }
  }
}
