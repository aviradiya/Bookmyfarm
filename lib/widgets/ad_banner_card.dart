import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/ad_banner_model.dart';
import '../services/ad_banner_service.dart';
import '../constants/app_colors.dart';

class AdBannerCard extends StatelessWidget {
  const AdBannerCard({super.key, required this.banner, this.compact = false});
  final AdBannerModel banner;
  final bool compact;

  Future<void> _open(BuildContext context) async {
    await AdBannerService.instance.recordClick(banner.id);
    Uri? uri;
    if (banner.link.trim().isNotEmpty) {
      uri = Uri.tryParse(banner.link.trim());
    } else if (banner.whatsappNumber.trim().isNotEmpty) {
      final number = banner.whatsappNumber.replaceAll(RegExp(r'[^0-9]'), '');
      uri = Uri.parse('https://wa.me/$number');
    } else if (banner.phone.trim().isNotEmpty) {
      uri = Uri(scheme: 'tel', path: banner.phone.replaceAll(RegExp(r'[^0-9+]'), ''));
    }
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Advertiser contact is not available.')));
    }
  }

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => _open(context),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Image.network(banner.imageUrl, width: double.infinity,
          height: compact ? 118 : 156, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(height: compact ? 118 : 156,
            color: const Color(0xFFF0EAE5), alignment: Alignment.center,
            child: const Icon(Icons.storefront, color: AppColors.royalMaroon, size: 38))),
        Padding(padding: const EdgeInsets.all(10), child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(banner.businessName, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(banner.category, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
          ])),
          const Icon(Icons.open_in_new, color: AppColors.royalMaroon, size: 18),
        ])),
      ]),
    ),
  );
}
