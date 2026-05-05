import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'dart:io';

class AdService {
  // Reklam Birimi ID'leri (Panelden aldığın / işaretli kodları buraya yapıştır)
  static String get bannerAdUnitId => Platform.isAndroid
      ? 'ca-app-pub-5346675578300986/8164964462' // Test Banner (Değiştirilecek)
      : 'ca-app-pub-3940256099942544/2934735716';

  static String get interstitialAdUnitId => Platform.isAndroid
      ? 'ca-app-pub-5346675578300986/8654602408' // Test Geçiş (Değiştirilecek)
      : 'ca-app-pub-3940256099942544/4411468910';

  static void initialize() {
    MobileAds.instance.initialize();
  }

  static InterstitialAd? _interstitialAd;

  static void loadInterstitial() {
    InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitialAd = ad,
        onAdFailedToLoad: (error) => _interstitialAd = null,
      ),
    );
  }

  static void showInterstitial(Function onAdClosed) {
    if (_interstitialAd != null) {
      _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          loadInterstitial();
          onAdClosed();
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          ad.dispose();
          onAdClosed();
        },
      );
      _interstitialAd!.show();
      _interstitialAd = null;
    } else {
      onAdClosed();
    }
  }
}