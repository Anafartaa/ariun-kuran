#!/usr/bin/env python3
"""Moğolistan mörgöl (namaz) vakitleri → data/vakit/<id>.json + data/vakit/index.json

Kaynak: namazvakitleri.diyanet.gov.tr şehir sayfaları (ülke 60 = MOGOLISTAN). Her sayfada o yılın tamamı (yıllık sekme)
ve bugünden itibaren 30 gün (aylık sekme) var. Sunucuyu yormamak için istekler arası 6 sn beklenir; 403 gelirse o yer atlanır.

Yalnız kimliği doğrulanan 35 yer alınır: vakitlerden çıkan güneş doğuş/öğle/batış saatleri, yerin gerçek koordinatlarıyla
0,2 dk içinde tutuyor (scratchpad doğrulaması, 19.12.2026). Diyanet listesindeki diğer yerler ya köy/bag (adı belirsiz),
ya aynı yerin kopyası, ya da yanlış saat diliminde (ör. Beleu, Jirgalant, Uliast Bayan-Ölgii/Hovd'da olduğu halde UTC+8).

Saat dilimi: tzdata (Asia/Hovd = Bayan-Ölgii, Hovd, Uvs → UTC+7; ülkenin geri kalanı UTC+8). Diyanet Altay'ı (Govi-Altay)
UTC+7 vermiş → +60 dk ile UTC+8'e çevrilir. Vakitlerin kendisi değiştirilmez; yalnız gösterildiği saat dilimi.

Kullanım:  python3 tools_vakit.py            (indir + birleştir)
           python3 tools_vakit.py --raw DIR  (önceden indirilmiş <id>.html dosyalarından)
"""
import datetime, html, json, os, re, sys, time, urllib.request
from pathlib import Path

R = Path(__file__).resolve().parent
OUT = R / 'data' / 'vakit'
BASE = 'https://namazvakitleri.diyanet.gov.tr/tr-TR/'
# id, ad (mn), ad (en), aymag (mn), aymag (en), enlem, boylam, Diyanet'in kullandığı UTC farkı, gösterilecek UTC farkı
PL = [
    (15534, 'Улаанбаатар', 'Ulaanbaatar', 'Улаанбаатар', 'Ulaanbaatar', 47.918, 106.917, 8, 8),
    (15533, 'Налайх', 'Nalaikh', 'Улаанбаатар', 'Ulaanbaatar', 47.77, 107.25, 8, 8),
    (15505, 'Зуунмод', 'Zuunmod', 'Төв', 'Töv', 47.707, 106.953, 8, 8),
    (15509, 'Батсүмбэр', 'Batsümber', 'Төв', 'Töv', 48.41, 106.73, 8, 8),
    (15500, 'Борнуур', 'Bornuur', 'Төв', 'Töv', 48.47, 106.27, 8, 8),
    (15508, 'Лүн', 'Lün', 'Төв', 'Töv', 47.87, 105.25, 8, 8),
    (15532, 'Дархан', 'Darkhan', 'Дархан-Уул', 'Darkhan-Uul', 49.47, 105.97, 8, 8),
    (15527, 'Шарын гол', 'Sharyngol', 'Дархан-Уул', 'Darkhan-Uul', 49.26, 106.42, 8, 8),
    (15475, 'Эрдэнэт', 'Erdenet', 'Орхон', 'Orkhon', 49.03, 104.08, 8, 8),
    (15476, 'Сүхбаатар', 'Sükhbaatar', 'Сэлэнгэ', 'Selenge', 50.23, 106.20, 8, 8),
    (15529, 'Алтанбулаг', 'Altanbulag', 'Сэлэнгэ', 'Selenge', 50.32, 106.49, 8, 8),
    (15504, 'Зүүнхараа', 'Züünkharaa', 'Сэлэнгэ', 'Selenge', 48.86, 106.45, 8, 8),
    (15524, 'Цэцэрлэг', 'Tsetserleg', 'Архангай', 'Arkhangai', 47.475, 101.45, 8, 8),
    (15525, 'Хархорин', 'Kharkhorin', 'Өвөрхангай', 'Övörkhangai', 47.197, 102.82, 8, 8),
    (15523, 'Арвайхээр', 'Arvaikheer', 'Өвөрхангай', 'Övörkhangai', 46.267, 102.775, 8, 8),
    (15522, 'Баянхонгор', 'Bayankhongor', 'Баянхонгор', 'Bayankhongor', 46.194, 100.718, 8, 8),
    (33281, 'Даланзадгад', 'Dalanzadgad', 'Өмнөговь', 'Ömnögovi', 43.57, 104.43, 8, 8),
    (33349, 'Оюу толгой', 'Oyu Tolgoi', 'Өмнөговь', 'Ömnögovi', 43.0, 106.85, 8, 8),
    (15531, 'Замын-Үүд', 'Zamyn-Üüd', 'Дорноговь', 'Dornogovi', 43.72, 111.90, 8, 8),
    (15530, 'Баруун-Урт', 'Baruun-Urt', 'Сүхбаатар', 'Sükhbaatar', 46.68, 113.28, 8, 8),
    (33414, 'Өндөрхаан', 'Öndörkhaan', 'Хэнтий', 'Khentii', 47.32, 110.66, 8, 8),
    (15521, 'Алтай', 'Altai', 'Говь-Алтай', 'Govi-Altai', 46.372, 96.258, 7, 8),
    (15520, 'Улиастай', 'Uliastai', 'Завхан', 'Zavkhan', 47.742, 96.844, 8, 8),
    (15517, 'Ховд', 'Khovd', 'Ховд', 'Khovd', 48.005, 91.642, 7, 7),
    (15519, 'Булган', 'Bulgan', 'Ховд', 'Khovd', 46.09, 91.55, 7, 7),
    (15518, 'Үенч', 'Üyench', 'Ховд', 'Khovd', 46.05, 92.03, 7, 7),
    (15515, 'Улаангом', 'Ulaangom', 'Увс', 'Uvs', 49.98, 92.07, 7, 7),
    (15477, 'Өлгий', 'Ölgii', 'Баян-Өлгий', 'Bayan-Ölgii', 48.968, 89.962, 7, 7),
    (15492, 'Цэнгэл', 'Tsengel', 'Баян-Өлгий', 'Bayan-Ölgii', 48.95, 89.15, 7, 7),
    (15483, 'Бугат', 'Bugat', 'Баян-Өлгий', 'Bayan-Ölgii', 49.04, 89.98, 7, 7),
    (15478, 'Баяннуур', 'Bayannuur', 'Баян-Өлгий', 'Bayan-Ölgii', 48.95, 91.17, 7, 7),
    (15513, 'Дэлүүн', 'Deluun', 'Баян-Өлгий', 'Bayan-Ölgii', 47.87, 90.73, 7, 7),
    (15512, 'Алтай', 'Altai', 'Баян-Өлгий', 'Bayan-Ölgii', 48.30, 89.52, 7, 7),
    (15514, 'Булган', 'Bulgan', 'Баян-Өлгий', 'Bayan-Ölgii', 46.94, 91.08, 7, 7),
    (33413, 'Ногооннуур', 'Nogoonnuur', 'Баян-Өлгий', 'Bayan-Ölgii', 49.62, 90.23, 7, 7),
]
TRM = {'Ocak': 1, 'Şubat': 2, 'Mart': 3, 'Nisan': 4, 'Mayıs': 5, 'Haziran': 6, 'Temmuz': 7, 'Ağustos': 8,
       'Eylül': 9, 'Ekim': 10, 'Kasım': 11, 'Aralık': 12}
HM = ['Muharrem', 'Safer', 'Rebiulevvel', 'Rebiulahir', 'Cemaziyelevvel', 'Cemaziyelahir', 'Recep', 'Şaban',
      'Ramazan', 'Şevval', 'Zilkade', 'Zilhicce']


def parse(h):
    """→ {date: (hicri gün, hicri ay 1-12, hicri yıl, [6 vakit 'HH:MM'])}"""
    out = {}
    for m in re.finditer(r'<tr>\s*<td>([^<]*)</td>((?:\s*<td>[^<]*</td>)+)', h):
        ds = html.unescape(m.group(1)).split()
        cells = [html.unescape(c).strip() for c in re.findall(r'<td>([^<]*)</td>', m.group(2))]
        if len(ds) < 3 or ds[1] not in TRM or len(cells) < 7:
            continue
        d = datetime.date(int(ds[2]), TRM[ds[1]], int(ds[0]))
        hj = cells[0].split()
        t = cells[1:7]
        if hj[1] not in HM or not all(re.fullmatch(r'\d\d:\d\d', x) for x in t):
            raise ValueError(f'beklenmeyen satır: {cells}')
        rec = (int(hj[0]), HM.index(hj[1]) + 1, int(hj[2]), t)
        if d in out and out[d] != rec:
            raise ValueError(f'{d}: sekmeler çelişiyor')
        out[d] = rec
    return out


def shift(hm, mins):
    v = (int(hm[:2]) * 60 + int(hm[3:]) + mins) % 1440
    return f'{v // 60:02d}{v % 60:02d}'


def fetch(pid):
    req = urllib.request.Request(f'{BASE}{pid}/', headers={'User-Agent': 'Mozilla/5.0'})
    with urllib.request.urlopen(req, timeout=40) as r:
        return r.read().decode('utf-8')


def main():
    raw = sys.argv[sys.argv.index('--raw') + 1] if '--raw' in sys.argv else None
    OUT.mkdir(parents=True, exist_ok=True)
    keep_from = datetime.date.today() - datetime.timedelta(days=45)
    ok = fail = 0
    for i, p in enumerate(PL):
        pid, dtz, tz = p[0], p[7], p[8]
        try:
            if raw:
                h = open(os.path.join(raw, f'{pid}.html'), encoding='utf-8').read()
            else:
                if i:
                    time.sleep(6)
                h = fetch(pid)
            new = parse(h)
            if len(new) < 7:
                raise ValueError('vakit tablosu yok')
        except Exception as e:
            print(f'{pid} {p[2]}: {e}', file=sys.stderr); fail += 1
            continue
        fn = OUT / f'{pid}.json'
        days = {}
        if fn.exists():  # eski veriyi koru (sunucu bir gün yanıt vermezse bile elde kalsın)
            o = json.load(open(fn))
            d0 = datetime.date.fromisoformat(o['d0'])
            for k, (t, hj) in enumerate(zip(o['t'], o['h'])):
                days[d0 + datetime.timedelta(days=k)] = (t, hj)
        for d, (hd, hmn, hy, t) in new.items():
            days[d] = (''.join(shift(x, (tz - dtz) * 60) for x in t), f'{hd}.{hmn}.{hy}')
        ds = sorted(d for d in days if d >= keep_from)
        d0 = ds[0]
        assert ds == [d0 + datetime.timedelta(days=k) for k in range(len(ds))], f'{pid}: tarih boşluğu'
        json.dump({'d0': d0.isoformat(), 't': [days[d][0] for d in ds], 'h': [days[d][1] for d in ds]},
                  open(fn, 'w'), separators=(',', ':'))
        ok += 1
    idx = [{'id': p[0], 'mn': p[1], 'en': p[2], 'am': p[3], 'ae': p[4], 'la': p[5], 'lo': p[6], 'tz': p[8]} for p in PL]
    json.dump(idx, open(OUT / 'index.json', 'w'), ensure_ascii=False, separators=(',', ':'))
    print(f'vakit: {ok} yer güncellendi, {fail} hata')
    return 0 if ok else 1


if __name__ == '__main__':
    sys.exit(main())
