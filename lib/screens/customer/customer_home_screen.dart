import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../constants/app_colors.dart';
import '../../constants/surat_areas.dart';
import '../../models/ad_banner_model.dart';
import '../../models/farm_model.dart';
import '../../services/ad_banner_service.dart';
import '../../services/firestore_service.dart';
import '../../widgets/ad_banner_card.dart';
import '../../widgets/top_ad_carousel.dart';
import 'farm_detail_screen.dart';

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});
  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  String _selectedArea = 'All areas';

  @override
  Widget build(BuildContext context) {
    final areas = ['All areas', ...SuratAreas.all];
    return Scaffold(
      appBar: AppBar(
        title: const Text('BookMyFarm'),
        actions: [IconButton(tooltip: 'Refresh', onPressed: () => setState(() {}),
          icon: const Icon(Icons.refresh))],
      ),
      bottomNavigationBar: const SafeArea(top: false, child: _AdMobBottomBanner()),
      body: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Find your perfect celebration venue',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.royalMaroon, fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            const Text('Wedding farms and party plots across Surat'),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              isExpanded: true, value: _selectedArea,
              decoration: const InputDecoration(labelText: 'Choose area',
                prefixIcon: Icon(Icons.location_on_outlined)),
              items: areas.map((area) => DropdownMenuItem(value: area,
                child: Text(area, maxLines: 1, overflow: TextOverflow.ellipsis))).toList(),
              onChanged: (value) { if (value != null) setState(() => _selectedArea = value); },
            ),
          ]),
        ),
        Expanded(child: StreamBuilder<List<FarmModel>>(
          stream: FirestoreService.instance.watchAvailableFarms(area: _selectedArea),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const _StateMessage(icon: Icons.cloud_off_outlined,
                title: 'Unable to load farms',
                message: 'Please check your internet connection and try again.');
            }
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: AppColors.royalMaroon));
            }
            final farms = snapshot.data ?? const <FarmModel>[];
            return StreamBuilder<List<AdBannerModel>>(
              stream: AdBannerService.instance.watchActiveBanners('in_feed'),
              builder: (context, adSnapshot) {
                final ads = adSnapshot.data ?? const <AdBannerModel>[];
                if (farms.isEmpty) {
                  return ListView(children: [
                    const TopAdCarousel(),
                    const _StateMessage(icon: Icons.search_off,
                      title: 'No farms available in this area yet',
                      message: 'We are adding venues in this area. Please check again soon or choose another Surat area.'),
                    if (ads.isNotEmpty) Padding(
                      padding: const EdgeInsets.all(16),
                      child: AdBannerCard(banner: ads.first, compact: true)),
                  ]);
                }
                final adSlots = ads.isEmpty ? 0 : (farms.length ~/ 4);
                final total = farms.length + adSlots;
                return CustomScrollView(slivers: [
                  const SliverToBoxAdapter(child: TopAdCarousel()),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    sliver: SliverList(delegate: SliverChildBuilderDelegate((context, index) {
                      if (ads.isNotEmpty && (index + 1) % 5 == 0) {
                        final adIndex = ((index + 1) ~/ 5 - 1) % ads.length;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: AdBannerCard(banner: ads[adIndex], compact: true));
                      }
                      final farmIndex = index - (ads.isEmpty ? 0 : index ~/ 5);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _FarmCard(farm: farms[farmIndex]));
                    }, childCount: total)),
                  ),
                ]);
              },
            );
          },
        )),
      ]),
    );
  }
}

class _AdMobBottomBanner extends StatefulWidget {
  const _AdMobBottomBanner();
  @override
  State<_AdMobBottomBanner> createState() => _AdMobBottomBannerState();
}

class _AdMobBottomBannerState extends State<_AdMobBottomBanner> {
  BannerAd? _banner;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _banner = BannerAd(
      adUnitId: 'ca-app-pub-3940256099942544/9214589741',
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) { if (mounted) setState(() => _loaded = true); },
        onAdFailedToLoad: (ad, error) { ad.dispose(); },
      ),
    )..load();
  }

  @override
  void dispose() { _banner?.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    if (!_loaded || _banner == null) return const SizedBox.shrink();
    return SizedBox(width: _banner!.size.width.toDouble(),
      height: _banner!.size.height.toDouble(),
      child: AdWidget(ad: _banner!));
  }
}

class _FarmCard extends StatelessWidget {
  const _FarmCard({required this.farm});
  final FarmModel farm;

  @override
  Widget build(BuildContext context) {
    final image = farm.photos.isEmpty ? null : farm.photos.first;
    return Card(clipBehavior: Clip.antiAlias, child: InkWell(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => FarmDetailScreen(farmId: farm.id))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (image != null && image.isNotEmpty)
          Image.network(image, height: 176, width: double.infinity, fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const _ImagePlaceholder())
        else const _ImagePlaceholder(),
        Padding(padding: const EdgeInsets.all(14), child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(farm.farmName, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            Row(children: [const Icon(Icons.location_on_outlined, size: 16, color: AppColors.royalMaroon),
              const SizedBox(width: 4), Expanded(child: Text('${farm.area} · ${farm.address}'))]),
            const SizedBox(height: 10),
            Wrap(spacing: 12, runSpacing: 8, children: [
              _Feature(Icons.groups_outlined, '${farm.guestCapacity} guests'),
              _Feature(Icons.ac_unit, '${farm.acRooms} AC rooms'),
              _Feature(Icons.local_parking_outlined, '${farm.parkingCapacity} parking'),
            ]),
            const SizedBox(height: 12),
            const Align(alignment: Alignment.centerRight, child: Text('View details →',
              style: TextStyle(color: AppColors.royalMaroon, fontWeight: FontWeight.w600))),
          ])),
      ]),
    ));
  }
}

class _Feature extends StatelessWidget {
  const _Feature(this.icon, this.label);
  final IconData icon; final String label;
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
    Icon(icon, size: 16, color: AppColors.muted), const SizedBox(width: 4),
    Text(label, style: const TextStyle(fontSize: 12)),
  ]);
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();
  @override
  Widget build(BuildContext context) => Container(height: 176, width: double.infinity,
    color: const Color(0xFFF0EAE5),
    child: const Icon(Icons.church_outlined, size: 52, color: AppColors.royalMaroon));
}

class _StateMessage extends StatelessWidget {
  const _StateMessage({required this.icon, required this.title, required this.message});
  final IconData icon; final String title; final String message;
  @override
  Widget build(BuildContext context) => Center(child: Padding(
    padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 48, color: AppColors.royalMaroon), const SizedBox(height: 12),
      Text(title, style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center),
      const SizedBox(height: 6), Text(message, textAlign: TextAlign.center),
    ]),
  ));
}
