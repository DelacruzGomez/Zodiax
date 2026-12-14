import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {
  RewardedAd? _rewardedAd;
  final String _adUnitId = 'ca-app-pub-3940256099942544/5224354917'; // ID Prueba Google

  void cargarAnuncioRecompensado() {
    RewardedAd.load(
      adUnitId: _adUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) => _rewardedAd = ad,
        onAdFailedToLoad: (error) => _rewardedAd = null,
      ),
    );
  }

  void mostrarAnuncio({required Function onRecompensaObtenida}) {
    if (_rewardedAd != null) {
      _rewardedAd!.show(
        onUserEarnedReward: (AdWithoutView ad, RewardItem reward) {
          onRecompensaObtenida();
        },
      );
      _rewardedAd = null;
      cargarAnuncioRecompensado();
    } else {
      onRecompensaObtenida();
      cargarAnuncioRecompensado();
    }
  }
}
