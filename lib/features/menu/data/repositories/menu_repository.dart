import '../models/daily_menu_model.dart';

/// UI katmanı ile veri katmanı arasındaki sınır.
///
/// Cubit sadece bu arayüzü bilir; verinin GitHub'dan mı, sahte listeden mi
/// geldiğini bilmez. Yeni bir kaynak eklemek için bu sınıfı uygulamak yeterli.
abstract class MenuRepository {
  /// [month] ayındaki, en az bir kurumun verisi olan günler; tarihe göre sıralı.
  /// Ayın verisi henüz yayınlanmadıysa boş liste döner, hata fırlatmaz.
  /// Ağ yoksa ve önbellekte de veri yoksa hata fırlatır.
  Future<List<DailyMenuModel>> getMonthMenus(DateTime month);
}
