import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yemekhane_app/features/menu/data/food_normalizer.dart';
import 'package:yemekhane_app/features/menu/data/models/daily_menu_model.dart';
import 'package:yemekhane_app/features/menu/data/sources/kyk_csv_parser.dart';
import 'package:yemekhane_app/features/menu/data/sources/ytu_menu_parser.dart';

void main() {
  group('FoodNormalizer', () {
    test('kaloriyi ayırır ve Türkçe başlık harfine çevirir', () {
      final item = FoodNormalizer.parse('EZOGELİN ÇORBA (130 kcal)')!;
      expect(item.name, 'Ezogelin Çorba');
      expect(item.calories, 130);
      expect(item.category, FoodCategory.soup);
    });

    test('boşluksuz kalori yazımını da tanır', () {
      final item = FoodNormalizer.parse('PİRİNÇ PİLAV(350kcal)')!;
      expect(item.name, 'Pirinç Pilav');
      expect(item.calories, 350);
      expect(item.category, FoodCategory.sideDish);
    });

    test('parantez içi notu küçük harfle korur', () {
      final item = FoodNormalizer.parse('TAVUK BAGET(el.dil.pat) (350 kcal)')!;
      expect(item.name, 'Tavuk Baget (el.dil.pat)');
      expect(item.isVegetarian, isFalse);
      expect(item.isHighProtein, isTrue);
      expect(item.category, FoodCategory.mainDish);
    });

    test('V. önekini vejetaryen olarak işaretler', () {
      final item = FoodNormalizer.parse('V.BEZELYE YEMEĞİ (260 kcal)')!;
      expect(item.name, 'Bezelye Yemeği');
      expect(item.isVegetarian, isTrue);
    });

    test('bilinen yazım hatasını düzeltir', () {
      final item = FoodNormalizer.parse('AYRNA/MEYVE SUYU (120 kcal)')!;
      expect(item.name, 'Ayran / Meyve Suyu');
      expect(item.category, FoodCategory.dessertOrDrink);
    });

    test('I ve İ harflerini doğru dönüştürür', () {
      expect(FoodNormalizer.parse('IZGARA KÖFTE')!.name, 'Izgara Köfte');
      expect(FoodNormalizer.parse('İSKENDER KÖFTE')!.name, 'İskender Köfte');
    });

    test('mercimek köftesi vejetaryendir', () {
      expect(
        FoodNormalizer.parse('YEŞİL MERCİMEK KÖFTE')!.isVegetarian,
        isTrue,
      );
    });

    test('tavuk göğsü tatlıdır, hünkar beğendi etlidir', () {
      final tatli = FoodNormalizer.parse('TARÇINLI TAVUK GÖĞSÜ/MEYVE')!;
      expect(tatli.category, FoodCategory.dessertOrDrink);
      expect(tatli.isVegetarian, isTrue);
      expect(FoodNormalizer.parse('HÜNKAR BEĞENDİ')!.isVegetarian, isFalse);
    });

    test('omlet ve kroket etli sayılmaz (kelime içindeki "et")', () {
      expect(FoodNormalizer.parse('Sade Omlet')!.isVegetarian, isTrue);
      expect(FoodNormalizer.parse('Patates Kroket')!.isVegetarian, isTrue);
      expect(FoodNormalizer.parse('ETLİ NOHUT')!.isVegetarian, isFalse);
      expect(FoodNormalizer.parse('SEBZELİ ET SOTE')!.isVegetarian, isFalse);
    });

    test('yumurtalı yemek söğüşle birlikte de ana yemektir', () {
      final item = FoodNormalizer.parse('Haşlanmış Yumurta+Domates-Salatalık')!;
      expect(item.name, 'Haşlanmış Yumurta + Domates-Salatalık');
      expect(item.category, FoodCategory.mainDish);
    });

    test('KYK akşam menüsündeki seçenekli satırlar', () {
      expect(
        FoodNormalizer.parse('Nohut Yemeği / Mücver Kızartması + Yoğurt')!
            .category,
        FoodCategory.mainDish,
      );
      expect(
        FoodNormalizer.parse(
          'Patates Kızartması / Garnitürlü Makarna Salatası',
        )!.category,
        FoodCategory.sideDish,
      );
      expect(
        FoodNormalizer.parse('Halka / Tulumba Tatlısı')!.category,
        FoodCategory.dessertOrDrink,
      );
      expect(
        FoodNormalizer.parse('Fırında Palamut + Limon')!.isVegetarian,
        isFalse,
      );
    });

    test('birimleri küçük harf bırakır', () {
      expect(FoodNormalizer.parse('500 ML SU')!.name, '500 ml Su');
    });

    test('boş satırları ve başlık satırlarını atlar', () {
      expect(FoodNormalizer.parse(' '), isNull);
      expect(FoodNormalizer.parse('AKŞAM'), isNull);
    });
  });

  group('YtuMenuParser', () {
    final body = File('test/fixtures/ytu-2026-11.json').readAsStringSync();
    final menus = YtuMenuParser.parse(body);

    test('Kasım 2026: 21 hafta içi günü okur', () {
      expect(menus.length, 21);
      expect(menus.keys.every((d) => d.weekday <= DateTime.friday), isTrue);
    });

    test('2 Kasım öğle ve vejetaryen menüsünü ayırır', () {
      final day = menus[DateTime(2026, 11, 2)]!;
      expect(day.lunch!.items.first.name, 'Ezogelin Çorba');
      expect(day.lunch!.items[1].name, 'Sebzeli Et Sote');
      expect(day.lunchVegetarian!.items[1].name, 'Bezelye Yemeği');
      expect(day.lunchVegetarian!.items.every((i) => i.isVegetarian), isTrue);
      expect(day.dinner!.items[1].name, 'Tavuk Baget (el.dil.pat)');
    });

    test('&nbsp; ile başlayan boş satırları atlar', () {
      final day = menus[DateTime(2026, 11, 2)]!;
      expect(day.dinnerVegetarian!.items.first.name, 'Mantar Çorba');
    });

    test('boş ay için boş sonuç döner', () {
      expect(YtuMenuParser.parse('[]'), isEmpty);
    });
  });

  group('KykCsvParser', () {
    const csv = '''
tarih,ogun,yemek,kcal
2026-12-01,kahvalti,Haşlanmış Yumurta,80
2026-12-01,kahvalti,500 ml Su,
2026-12-01,aksam,Mercimek Çorbası,170
2026-12-01,aksam,Domates, Biber Kızartma,120
2026-12-02,aksam,Tavuk Sote,330
''';

    test('günleri ve öğünleri ayırır', () {
      final menus = KykCsvParser.parse(csv);
      expect(menus.length, 2);
      final first = menus[DateTime(2026, 12, 1)]!;
      expect(first.breakfast!.items.length, 2);
      expect(first.dinner!.items.length, 2);
      expect(first.isSample, isFalse);
      expect(menus[DateTime(2026, 12, 2)]!.breakfast, isNull);
    });

    test('virgüllü yemek adını ve boş kaloriyi destekler', () {
      final first = KykCsvParser.parse(csv)[DateTime(2026, 12, 1)]!;
      expect(first.dinner!.items[1].name, 'Domates, Biber Kızartma');
      expect(first.dinner!.items[1].calories, 120);
      expect(first.breakfast!.items[1].calories, 0);
    });

    test('ORNEK_VERI işaretini okur', () {
      final menus = KykCsvParser.parse('# ORNEK_VERI\n$csv');
      expect(menus.values.every((m) => m.isSample), isTrue);
    });

    test('repodaki Aralık dosyası okunabilir', () {
      final file = File('data/kyk/kyk-2026-12.csv').readAsStringSync();
      final menus = KykCsvParser.parse(file);
      expect(menus.length, 31);
      expect(menus.values.every((m) => m.breakfast != null), isTrue);
      expect(menus.values.every((m) => m.dinner != null), isTrue);
      expect(menus.values.any((m) => m.isSample), isFalse);
    });
  });
}
