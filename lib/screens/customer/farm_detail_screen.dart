import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../constants/app_colors.dart';
import '../../models/farm_model.dart';
import '../../services/firestore_service.dart';

class FarmDetailScreen extends StatelessWidget {
  const FarmDetailScreen({super.key, required this.farmId});
  final String farmId;

  Future<void> _openLink(BuildContext context, String value) async {
    final uri = Uri.tryParse(value);
    if (uri == null || !await canLaunchUrl(uri) ||
        !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open this link.')),
        );
      }
    }
  }

  Future<void> _contactOwner(
    BuildContext context,
    FarmModel farm, {
    required bool whatsapp,
  }) async {
    final phone = (whatsapp && farm.whatsappNumber.isNotEmpty)
        ? farm.whatsappNumber
        : farm.ownerPhone;
    final digits = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    final message = Uri.encodeComponent(
      'નમસ્તે, મને ${farm.farmName} વિશે માહિતી અને ઉપલબ્ધ તારીખ જાણવા માંગું છું.',
    );
    final url = whatsapp
        ? 'https://wa.me/${digits.replaceAll('+', '')}?text=$message'
        : 'tel:$digits';
    await _openLink(context, url);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Farm details')),
      body: FutureBuilder<FarmModel?>(
        future: FirestoreService.instance.getFarm(farmId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.royalMaroon),
            );
          }
          final farm = snapshot.data;
          if (snapshot.hasError || farm == null) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('This farm is no longer available.'),
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.only(bottom: 28),
            children: [
              if (farm.photos.isNotEmpty)
                SizedBox(
                  height: 240,
                  child: PageView(
                    children: farm.photos
                        .map((url) => Image.network(
                              url,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const ColoredBox(
                                color: Color(0xFFF0EAE5),
                                child: Icon(Icons.image_not_supported_outlined),
                              ),
                            ))
                        .toList(),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(farm.farmName,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                          color: AppColors.royalMaroon,
                          fontWeight: FontWeight.bold,
                        )),
                    const SizedBox(height: 8),
                    Text('${farm.area} · ${farm.address}'),
                    const SizedBox(height: 18),
                    Text(farm.description),
                    const SizedBox(height: 18),
                    _InfoRow(Icons.groups_outlined,
                        'Guest capacity: ${farm.guestCapacity}'),
                    _InfoRow(Icons.ac_unit, 'AC rooms: ${farm.acRooms}'),
                    _InfoRow(Icons.local_parking_outlined,
                        'Parking capacity: ${farm.parkingCapacity}'),
                    _InfoRow(Icons.restaurant_outlined,
                        'Outside catering: ${farm.outsideCateringAllowed ? 'Allowed' : 'Not allowed'}'),
                    const SizedBox(height: 18),
                    Text('Availability calendar', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Card(child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: TableCalendar(
                        firstDay: DateTime.utc(2020, 1, 1),
                        lastDay: DateTime.utc(2035, 12, 31),
                        focusedDay: DateTime.now(),
                        selectedDayPredicate: (day) => farm.isDateBooked(day),
                        onDaySelected: (_, __) {},
                        calendarStyle: const CalendarStyle(
                          selectedDecoration: BoxDecoration(color: AppColors.royalMaroon, shape: BoxShape.circle),
                          todayDecoration: BoxDecoration(color: AppColors.royalGold, shape: BoxShape.circle),
                        ),
                      ),
                    )),
                    const SizedBox(height: 20),
                    if (farm.googleMapsLink.isNotEmpty)
                      OutlinedButton.icon(
                        onPressed: () => _openLink(context, farm.googleMapsLink),
                        icon: const Icon(Icons.map_outlined),
                        label: const Text('Open in Google Maps'),
                      ),
                    if (farm.youtubeVideoLink.isNotEmpty)
                      OutlinedButton.icon(
                        onPressed: () =>
                            _openLink(context, farm.youtubeVideoLink),
                        icon: const Icon(Icons.play_circle_outline),
                        label: const Text('Watch venue video'),
                      ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () =>
                            _contactOwner(context, farm, whatsapp: true),
                        icon: const Icon(Icons.chat),
                        label: const Text('WhatsApp owner'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            _contactOwner(context, farm, whatsapp: false),
                        icon: const Icon(Icons.call_outlined),
                        label: const Text('Call owner'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Owner: ${farm.ownerName}',
                      style: const TextStyle(color: AppColors.muted),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.icon, this.label);
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          children: [
            Icon(icon, color: AppColors.royalMaroon, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(label)),
          ],
        ),
      );
}
