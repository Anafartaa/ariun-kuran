"""Arama motorları için: her sure için ayrı sayfa (s/<n>/), sure listesi (s/), sitemap.xml, robots.txt.
Metinler yalnız data/quran.json (Arapça) ve data/meals.json (Moğolca meal) — yeni metin yok.
Arayüz kelimeleri uygulamanın Moğolca arayüzünden (T.mn) alındı."""
import html, os, re

SITE_URL = os.environ.get('SITE_URL', 'https://kuransudar.com').rstrip('/')  # alan adı alınınca burası değişir
UI = {'app': 'Куран Судар', 'home': 'Нүүр', 'read': 'Унших', 'surahs': 'Сурегийн жагсаалт', 'ayahs': 'айлдвар',
      'mecca': 'Мекке', 'medina': 'Мадина', 'prev': 'Өмнөх', 'next': 'Дараах', 'page': 'Хуудас', 'sure': 'суре',
      'sub': 'Кураны араб эх ба монгол утга агуулга'}
FONTS = ('<link rel="preconnect" href="https://fonts.googleapis.com"><link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>'
         '<link href="https://fonts.googleapis.com/css2?family=Amiri+Quran&family=Cormorant+Garamond:wght@600&family=Golos+Text:wght@400;500&family=Literata:wght@400&display=swap" rel="stylesheet">')
CSS = """:root{--bg:#f6f1e4;--card:#fffdf7;--ink:#1b2333;--mut:#5d6677;--nav:#0f1b38;--gold:#c9a24a;--line:#e6dcc4}
@media (prefers-color-scheme:dark){:root{--bg:#0d1424;--card:#141d31;--ink:#e7e9ef;--mut:#9aa3b5;--line:#26314a}}
*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--ink);font:16px/1.6 'Golos Text',system-ui,sans-serif}
a{color:inherit}header{background:var(--nav);color:#e8c77a;padding:14px 16px}header .w{display:flex;justify-content:space-between;align-items:center;gap:12px}
header a{text-decoration:none;font:600 26px 'Cormorant Garamond',serif}header nav a{font:500 15px 'Golos Text',sans-serif;color:#d9e0ee;margin-left:14px}
.w{max-width:860px;margin:0 auto}main{padding:20px 16px 40px}
h1{font:600 38px/1.2 'Cormorant Garamond',serif;margin:8px 0 4px;text-align:center}.ar1{font:44px/2 'Amiri Quran',serif;text-align:center;direction:rtl;color:var(--gold);margin:0}
.meta{text-align:center;color:var(--mut);font-size:14px;margin-bottom:18px}.btn{display:inline-block;background:var(--nav);color:#fff;text-decoration:none;padding:9px 18px;border-radius:999px;font-weight:500}
.cta{text-align:center;margin:0 0 22px}.ay{background:var(--card);border:1px solid var(--line);border-radius:14px;padding:14px 16px;margin:10px 0}
.ar{font:28px/2.3 'Amiri Quran',serif;direction:rtl;text-align:right;margin:0}.mn{font:16px/1.7 Literata,serif;margin:8px 0 0;padding-top:8px;border-top:1px solid var(--line)}
.an{font:24px 'Amiri Quran',serif;color:var(--gold);white-space:nowrap}header nav{white-space:nowrap}@media(max-width:520px){header nav a:first-child{display:none}header a{font-size:22px}}.n{display:inline-block;min-width:44px;font-size:12px;color:var(--mut)}.bsm{text-align:center}.pn{display:flex;justify-content:space-between;gap:10px;margin-top:24px}
.pn a{text-decoration:none;color:var(--mut)}ol.sl{list-style:none;padding:0;display:grid;grid-template-columns:repeat(auto-fill,minmax(230px,1fr));gap:8px}
ol.sl a{display:flex;justify-content:space-between;gap:8px;background:var(--card);border:1px solid var(--line);border-radius:10px;padding:10px 12px;text-decoration:none}
ol.sl small{color:var(--mut)}ol.sl .a{font:20px 'Amiri Quran',serif}footer{text-align:center;color:var(--mut);font-size:13px;padding:20px}"""

AD = str.maketrans('0123456789', '٠١٢٣٤٥٦٧٨٩')
def e(s): return html.escape(s, quote=True)

def page(title, desc, path, body, pre, lang='mn'):
    url = f'{SITE_URL}/{path}'
    return f"""<!DOCTYPE html><html lang="{lang}"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>{e(title)}</title><meta name="description" content="{e(desc)}"><link rel="canonical" href="{url}">
<meta property="og:type" content="article"><meta property="og:site_name" content="{UI['app']}"><meta property="og:title" content="{e(title)}">
<meta property="og:description" content="{e(desc)}"><meta property="og:url" content="{url}"><meta property="og:image" content="{SITE_URL}/icons/og.jpg">
<meta name="twitter:card" content="summary_large_image"><meta name="theme-color" content="#0f1b38"><link rel="icon" href="{pre}icons/icon-192.png">
{FONTS}<style>{CSS}</style></head><body>
<header><div class="w"><a href="{pre}">{UI['app']}</a><nav><a href="{pre}">{UI['home']}</a><a href="{pre}s/">{UI['surahs']}</a></nav></div></header>
<main class="w">{body}</main><footer>{UI['app']} · {UI['sub']}</footer></body></html>"""

def build(SITE, quran, meal, names):
    T, C, R, P = quran['t'], quran['c'], quran['r'], quran['p']
    arr, bism = meal['arr'], meal.get('bism', '')
    merged = {(s, b): a for s, a, b in meal.get('merged', [])}
    start = [0]
    for c in C: start.append(start[-1] + c)
    urls = [(f'{SITE_URL}/', '1.0'), (f'{SITE_URL}/s/', '0.9')]
    items = []
    for s in range(1, 115):
        nm, an, i0, n = names[s-1], quran['an'][s-1], start[s-1], C[s-1]
        place = UI['mecca'] if R[s-1] == 'M' else UI['medina']
        rows = []
        if s not in (1, 9):
            rows.append(f'<div class="ay bsm"><p class="ar" style="text-align:center">{e(T[0])}</p><p class="mn">{e(bism)}</p></div>')
        for a in range(1, n + 1):
            i = i0 + a - 1; m = (arr[i] or '').strip()
            if not m and (s, a) in merged: m = f'↑ {s}:{merged[(s, a)]}–{a}'
            rows.append(f'<div class="ay" id="{a}"><p class="ar">{e(T[i])} <span class="an">﴿{str(a).translate(AD)}﴾</span></p>'
                        f'<p class="mn"><span class="n">{s}:{a}</span>{e(m)}</p></div>')
        first = next((x for x in arr[i0:i0+n] if x), '')
        desc = f'{s}. {nm} {UI["sure"]} ({place}, {n} {UI["ayahs"]}) — {UI["sub"]}. ' + re.sub(r'\s+', ' ', first)[:120]
        nav = ('<div class="pn">' + (f'<a href="../{s-1}/">← {s-1}. {e(names[s-2])}</a>' if s > 1 else '<span></span>')
               + (f'<a href="../{s+1}/">{s+1}. {e(names[s])} →</a>' if s < 114 else '<span></span>') + '</div>')
        body = (f'<p class="ar1">سُورَةُ {e(an)}</p><h1>{s}. {e(nm)}</h1>'
                f'<div class="meta">{place} · {n} {UI["ayahs"]} · {UI["page"]} {P[i0]}</div>'
                f'<p class="cta"><a class="btn" href="../../#a-{s}-1">{UI["read"]}</a></p>' + ''.join(rows) + nav)
        d = SITE/'s'/str(s); d.mkdir(parents=True, exist_ok=True)
        (d/'index.html').write_text(page(f'{s}. {nm} {UI["sure"]} — Куран монгол хэлээр | {UI["app"]}', desc, f's/{s}/', body, '../../'), encoding='utf-8')
        urls.append((f'{SITE_URL}/s/{s}/', '0.8'))
        items.append(f'<li><a href="{s}/"><span>{s}. {e(nm)}<br><small>{place} · {n} {UI["ayahs"]}</small></span><span class="a">{e(an)}</span></a></li>')
    body = f'<h1>{UI["surahs"]}</h1><div class="meta">{UI["sub"]}</div><ol class="sl">{"".join(items)}</ol>'
    (SITE/'s'/'index.html').write_text(page(f'{UI["surahs"]} — Ариун Куран монгол хэлээр | {UI["app"]}', f'{UI["app"]}: 114 {UI["sure"]} — {UI["sub"]}.', 's/', body, '../'), encoding='utf-8')
    sm = ''.join(f'<url><loc>{u}</loc><priority>{p}</priority></url>' for u, p in urls)
    (SITE/'sitemap.xml').write_text(f'<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">{sm}</urlset>\n', encoding='utf-8')
    (SITE/'robots.txt').write_text(f'User-agent: *\nAllow: /\nSitemap: {SITE_URL}/sitemap.xml\n')
