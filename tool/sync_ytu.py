"""YTÜ yemek menüsünü SKS API'sinden çekip data/ytu/ klasörüne yazar.

GitHub Actions her gün çalıştırır (.github/workflows/sync-ytu.yml).
Elle çalıştırmak için:  python3 tool/sync_ytu.py

Bu ayı ve gelecek ayı çeker. Yanıt boşsa (ay henüz yayınlanmadıysa) dosyaya
dokunmaz. Dosya değişmediyse yeniden yazmaz, böylece gereksiz commit oluşmaz.
"""

import json
import pathlib
import sys
import urllib.request
from datetime import datetime, timedelta, timezone

API = (
    "https://sks.yildiz.edu.tr/api/food-menu"
    "?type=student_food_menu&list_date={yyyymm}&sort_by=date_asc"
)
OUT_DIR = pathlib.Path(__file__).resolve().parent.parent / "data" / "ytu"
ISTANBUL = timezone(timedelta(hours=3))


def months_to_sync(now):
    this_month = now.replace(day=1)
    next_month = (this_month + timedelta(days=32)).replace(day=1)
    return [this_month, next_month]


def fetch(yyyymm):
    request = urllib.request.Request(
        API.format(yyyymm=yyyymm),
        headers={"User-Agent": "yemekhane-app-sync (GitHub Actions, gunde 1-2 istek)"},
    )
    with urllib.request.urlopen(request, timeout=30) as response:
        return json.loads(response.read().decode("utf-8"))


def main():
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    failed = False
    for month in months_to_sync(datetime.now(ISTANBUL)):
        yyyymm = month.strftime("%Y%m")
        path = OUT_DIR / f"ytu-{month.strftime('%Y-%m')}.json"
        try:
            data = fetch(yyyymm)
        except Exception as error:  # ağ hatası: diğer ayı denemeye devam et
            print(f"{yyyymm}: HATA {error}")
            failed = True
            continue

        if not isinstance(data, list) or not data:
            print(f"{yyyymm}: henüz yayınlanmamış, atlandı")
            continue

        text = json.dumps(data, ensure_ascii=False, indent=1) + "\n"
        if path.exists() and path.read_text(encoding="utf-8") == text:
            print(f"{yyyymm}: değişiklik yok ({len(data)} gün)")
            continue

        path.write_text(text, encoding="utf-8")
        print(f"{yyyymm}: güncellendi ({len(data)} gün)")

    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
