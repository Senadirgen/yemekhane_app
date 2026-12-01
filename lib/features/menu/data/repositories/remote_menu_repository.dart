import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/config/app_config.dart';
import '../models/daily_menu_model.dart';
import '../sources/kyk_csv_parser.dart';
import '../sources/ytu_menu_parser.dart';
import 'menu_repository.dart';

/// Menüleri bu repodaki `data/` klasöründen (raw.githubusercontent.com) okur.
/// Başarılı her yanıt telefonda / tarayıcıda saklanır; internet yoksa
/// son saklanan sürüm gösterilir.
class RemoteMenuRepository implements MenuRepository {
  final http.Client _client;
  final Duration timeout;

  RemoteMenuRepository({
    http.Client? client,
    this.timeout = const Duration(seconds: 10),
  }) : _client = client ?? http.Client();

  @override
  Future<List<DailyMenuModel>> getMonthMenus(DateTime month) async {
    final results = await Future.wait([
      _fetch(AppConfig.ytuMonthUrl(month)),
      _fetch(AppConfig.kykMonthUrl(month)),
    ]);
    final ytuBody = results[0];
    final kykBody = results[1];

    if (ytuBody == null && kykBody == null) {
      throw MenuUnavailableException();
    }

    final ytu = ytuBody == null || ytuBody.isEmpty
        ? <DateTime, YtuMenu>{}
        : YtuMenuParser.parse(ytuBody);
    final kyk = kykBody == null || kykBody.isEmpty
        ? <DateTime, KykMenu>{}
        : KykCsvParser.parse(kykBody);

    final days = {...ytu.keys, ...kyk.keys}.toList()..sort();
    return [
      for (final day in days)
        DailyMenuModel(date: day, ytuMenu: ytu[day], kykMenu: kyk[day]),
    ];
  }

  /// Dosyanın içeriği; dosya henüz yoksa (404) boş metin; ağ hatasında
  /// önbellekteki sürüm; o da yoksa null.
  Future<String?> _fetch(String url) async {
    final prefs = await SharedPreferences.getInstance();
    final cacheKey = 'cache:$url';
    try {
      final response = await _client.get(Uri.parse(url)).timeout(timeout);
      if (response.statusCode == 200) {
        final body = _decodeUtf8(response);
        await prefs.setString(cacheKey, body);
        return body;
      }
      if (response.statusCode == 404) return '';
    } catch (_) {
      // Ağ hatası: aşağıda önbelleğe düşülür.
    }
    return prefs.getString(cacheKey);
  }

  /// raw.githubusercontent.com bazen charset belirtmez; Türkçe karakterler
  /// bozulmasın diye gövde her zaman UTF-8 olarak çözülür.
  String _decodeUtf8(http.Response response) => utf8.decode(response.bodyBytes);
}

class MenuUnavailableException implements Exception {
  @override
  String toString() => 'Menüler alınamadı. İnternet bağlantını kontrol et.';
}
