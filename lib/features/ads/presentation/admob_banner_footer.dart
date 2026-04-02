import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// A fixed-height AdMob banner area intended to be placed at the very bottom
/// of the app (below bottom navigation).
///
/// Web/Preview safe:
/// - On web, it renders a lightweight placeholder container.
/// - On mobile, it attempts to load a real [BannerAd]. If loading fails, it
///   falls back to a placeholder.
class AdMobBannerFooter extends StatefulWidget {
  const AdMobBannerFooter({super.key, this.adUnitId = _defaultAdUnitId});

  /// AdMob banner unit id.
  final String adUnitId;

  static const String _defaultAdUnitId = 'ca-app-pub-7440735419775613/8263866614';

  // Google-provided test banner unit ids.
  // Ref: https://developers.google.com/admob/flutter/test-ads
  static const String _testAndroidBannerUnitId = 'ca-app-pub-3940256099942544/6300978111';
  static const String _testIosBannerUnitId = 'ca-app-pub-3940256099942544/2934735716';

  @override
  State<AdMobBannerFooter> createState() => _AdMobBannerFooterState();
}

class _AdMobBannerFooterState extends State<AdMobBannerFooter> {
  static Future<InitializationStatus>? _mobileAdsInit;
  BannerAd? _bannerAd;
  bool _loaded = false;
  Object? _lastError;

  @override
  void initState() {
    super.initState();
    _maybeLoad();
  }

  Future<void> _maybeLoad() async {
    if (kIsWeb) return;

    // google_mobile_ads relies on platform channels; keep non-mobile platforms safe.
    if (!(defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS)) return;

    try {
      _mobileAdsInit ??= MobileAds.instance.initialize();
      await _mobileAdsInit;

      final String unitId;
      if (kDebugMode) {
        unitId = defaultTargetPlatform == TargetPlatform.iOS ? AdMobBannerFooter._testIosBannerUnitId : AdMobBannerFooter._testAndroidBannerUnitId;
      } else {
        unitId = widget.adUnitId;
      }

      final ad = BannerAd(
        adUnitId: unitId,
        size: AdSize.banner,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            if (!mounted) return;
            setState(() {
              _bannerAd = ad as BannerAd;
              _loaded = true;
              _lastError = null;
            });
          },
          onAdFailedToLoad: (ad, error) {
            debugPrint('BannerAd failed to load: $error');
            ad.dispose();
            if (!mounted) return;
            setState(() {
              _bannerAd = null;
              _loaded = false;
              _lastError = error;
            });
          },
        ),
      );
      await ad.load();
    } catch (e, st) {
      debugPrint('BannerAd creation/load failed (non-fatal): $e');
      debugPrint('$st');
      if (!mounted) return;
      setState(() {
        _bannerAd = null;
        _loaded = false;
        _lastError = e;
      });
    }
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final double height;
    if (_loaded && _bannerAd != null) {
      height = _bannerAd!.size.height.toDouble();
    } else {
      height = 50;
    }

    return SafeArea(
      top: false,
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: cs.surface,
          border: Border(top: BorderSide(color: cs.outline.withValues(alpha: 0.12), width: 1)),
        ),
        alignment: Alignment.center,
        child: _loaded && _bannerAd != null
            ? AdWidget(ad: _bannerAd!)
            : _Placeholder(
                isWeb: kIsWeb,
                error: _lastError,
              ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.isWeb, required this.error});
  final bool isWeb;
  final Object? error;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textStyle = Theme.of(context).textTheme.labelMedium?.copyWith(color: cs.onSurfaceVariant);

    final String title = isWeb ? 'Reklam (Preview)' : 'Reklam Alanı';
    final String? subtitle = error == null ? null : 'Yüklenemedi: ${error.toString()}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      color: cs.surfaceContainerHighest.withValues(alpha: 0.55),
      child: Row(
        children: [
          Icon(Icons.ads_click, color: cs.onSurfaceVariant, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textStyle?.copyWith(fontWeight: FontWeight.w600)),
                if (subtitle != null) Text(subtitle, style: textStyle?.copyWith(fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
