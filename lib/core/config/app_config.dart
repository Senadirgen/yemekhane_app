/// Uygulamanın veri kaynakları.
///
/// Uygulama YTÜ'nün sitesine doğrudan istek atmaz: YTÜ API'si tarayıcıdan
/// gelen isteklere izin vermediği (CORS) için web sürümü çalışmaz. Bunun yerine
/// `.github/workflows/sync-ytu.yml` her gün YTÜ menüsünü bu repodaki `data/ytu/`
/// klasörüne kopyalar; KYK menüsü de elle `data/kyk/` klasörüne girilir.
/// Hem mobil hem web aynı adresten okur.
class AppConfig {
  static const dataBaseUrl = String.fromEnvironment(
    'DATA_BASE_URL',
    defaultValue:
        'https://raw.githubusercontent.com/Senadirgen/yemekhane_app/main/data',
  );

  /// `flutter run --dart-define=MOCK=true` ile internetsiz sahte veri.
  static const useMockData = bool.fromEnvironment('MOCK');

  static String ytuMonthUrl(DateTime month) =>
      '$dataBaseUrl/ytu/ytu-${_yyyyMm(month)}.json';

  static String kykMonthUrl(DateTime month) =>
      '$dataBaseUrl/kyk/kyk-${_yyyyMm(month)}.csv';

  static String _yyyyMm(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}';
}
