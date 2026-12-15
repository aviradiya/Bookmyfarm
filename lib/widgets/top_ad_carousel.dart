import 'dart:async';
import 'package:flutter/material.dart';
import '../models/ad_banner_model.dart';
import '../services/ad_banner_service.dart';
import 'ad_banner_card.dart';

class TopAdCarousel extends StatefulWidget {
  const TopAdCarousel({super.key});
  @override
  State<TopAdCarousel> createState() => _TopAdCarouselState();
}

class _TopAdCarouselState extends State<TopAdCarousel> {
  final PageController _controller = PageController(viewportFraction: 0.92);
  Timer? _timer;
  int _index = 0;

  @override
  void dispose() { _timer?.cancel(); _controller.dispose(); super.dispose(); }

  void _start(int count) {
    _timer?.cancel();
    if (count < 2) return;
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_controller.hasClients) return;
      _index = (_index + 1) % count;
      _controller.animateToPage(_index, duration: const Duration(milliseconds: 450), curve: Curves.easeInOut);
    });
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<List<AdBannerModel>>(
    stream: AdBannerService.instance.watchActiveBanners('top'),
    builder: (context, snapshot) {
      final banners = snapshot.data ?? const <AdBannerModel>[];
      if (banners.isEmpty) return const SizedBox.shrink();
      _start(banners.length);
      return SizedBox(height: 222, child: PageView.builder(
        controller: _controller, itemCount: banners.length,
        onPageChanged: (i) => _index = i,
        itemBuilder: (_, i) => AdBannerCard(banner: banners[i]),
      ));
    },
  );
}
