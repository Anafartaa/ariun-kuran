#!/usr/bin/env python3
"""Куран Судар — derleme.
python3 build.py        → site/ (yayınlanacak web sitesi) + preview/index.html (tek dosya önizleme)
"""
import json, os, hashlib, shutil, pathlib, sys
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from tools_strip import strip_js, strip_css, strip_html
R = pathlib.Path(__file__).parent
SRC, DATA, SITE, PREV = R/'src', R/'data', R/'site', R/'preview'

def rd(p): return open(p, encoding='utf-8').read()
def js(o): return json.dumps(o, ensure_ascii=False, separators=(',', ':')).replace('</', '<\\/')

quran = json.load(open(DATA/'quran.json', encoding='utf-8'))
meals = json.load(open(DATA/'meals.json', encoding='utf-8'))
extra = {p.stem: json.load(open(p, encoding='utf-8')) for p in sorted(DATA.glob('meal-*.json'))}  # seçilince yüklenen ek mealler
css = strip_css(rd(SRC/'style.css'))
tpl = strip_html(rd(SRC/'template.html')).replace('/*CSS*/', css)
app, content = rd(SRC/'app.js'), rd(SRC/'content.js')
i18x = {p.stem: json.load(open(p, encoding='utf-8')) for p in sorted((R/'i18n').glob('*.json'))}
content = 'const I18X=' + js(i18x) + ';\n' + content
app = app.replace('/*@ELIFBA@*/', rd(SRC/'elifba.js'))  # Elifba modülü uygulamanın içine eklenir
app, content = strip_js(app), strip_js(content)  # yayına açıklama satırları gitmez

# ---------- site/ ----------
if SITE.exists(): shutil.rmtree(SITE)
(SITE/'data').mkdir(parents=True); (SITE/'icons').mkdir()
for name, obj in [('quran', quran), ('meals', meals)] + list(extra.items()):
    open(SITE/'data'/f'{name}.json', 'w', encoding='utf-8').write(js(obj))
open(SITE/'app.js', 'w', encoding='utf-8').write(app)
open(SITE/'content.js', 'w', encoding='utf-8').write(content)
for f in (R/'assets').glob('*'):
    if f.is_file(): shutil.copy(f, SITE/'icons'/f.name)
shutil.copytree(R/'assets'/'books', SITE/'icons'/'books')  # kitap kapakları (Diyanet Dijital)
shutil.copytree(R/'mushaf', SITE/'mushaf')
# mobil uygulama (Flutter) için QCF sayfa fontlarının TTF kopyası: Flutter WOFF2 okumaz. Depoda yok; derlemede üretilir (fonttools + brotli).
if not (SITE/'mushaf'/'ttf').exists():
    try:
        from fontTools.ttLib import TTFont
        (SITE/'mushaf'/'ttf').mkdir()
        for f in sorted((R/'mushaf'/'fonts').glob('*.woff2')):
            t = TTFont(str(f)); t.flavor = None; t.save(str(SITE/'mushaf'/'ttf'/(f.stem + '.ttf')))
    except ImportError:
        print('uyarı: fonttools yok, mushaf/ttf üretilmedi')
shutil.copytree(R/'books', SITE/'books')  # kitap sayfaları (Diyanet Dijital PDF'lerinden, 900px WebP)
if (DATA/'wt').exists(): shutil.copytree(DATA/'wt', SITE/'data'/'wt')  # kelime zamanlamaları (Diyanet)
if (DATA/'trm.json').exists(): shutil.copy(DATA/'trm.json', SITE/'data'/'trm.json')  # Osmanlı hattı mushaf: sayfa → âyet alanları
if (DATA/'vakit').exists(): shutil.copytree(DATA/'vakit', SITE/'data'/'vakit')  # mörgöl vakitleri (tools_vakit.py)
ver = hashlib.sha1((app + content + css + tpl).encode() + open(SITE/'data'/'meals.json','rb').read()[:2000]).hexdigest()[:10]
pwa = ('<link rel="manifest" href="manifest.webmanifest">\n<link rel="icon" href="icons/icon-192.png">\n'
       '<link rel="apple-touch-icon" href="icons/apple-touch-icon.png">\n<meta name="apple-mobile-web-app-capable" content="yes">\n'
       '<meta name="apple-mobile-web-app-title" content="Куран Судар">')
html = tpl.replace('<!--PWA-->', pwa).replace('<!--INLINE-->', '').replace('src="app.js"', f'src="app.js?v={ver}"').replace('src="content.js"', f'src="content.js?v={ver}"')
open(SITE/'index.html', 'w', encoding='utf-8').write(html)
manifest = {"name": "Куран Судар", "short_name": "Куран Судар", "description": "Кураны араб эх ба монгол утга агуулга",
            "lang": "mn", "start_url": "./", "scope": "./", "display": "standalone", "background_color": "#f4efe2", "theme_color": "#0f5c4a",
            "icons": [{"src": "icons/icon-192.png", "sizes": "192x192", "type": "image/png"},
                      {"src": "icons/icon-512.png", "sizes": "512x512", "type": "image/png"},
                      {"src": "icons/icon-maskable-512.png", "sizes": "512x512", "type": "image/png", "purpose": "maskable"}]}
open(SITE/'manifest.webmanifest', 'w', encoding='utf-8').write(json.dumps(manifest, ensure_ascii=False, indent=1))
sw = strip_js(rd(SRC/'sw.js')).replace('__VER__', ver).replace('__APPV__', ver)
open(SITE/'sw.js', 'w', encoding='utf-8').write(sw)
open(SITE/'.nojekyll','w').write('')
# Arama motorları: Cloudflare (ve yerel) yayında açık; GitHub Pages kopyası kapalı kalır (çift içerik olmasın)
if os.environ.get('GITHUB_ACTIONS'):
    open(SITE/'robots.txt','w').write('User-agent: *\nDisallow: /\n')
else:
    import re, tools_seo
    names = re.search(r'const NM=\{mn:"([^"]*)"', rd(SRC/'app.js')).group(1).split('|'); assert len(names) == 114
    recs = [(m[0], m[1], int(m[2]), m[3] == '1', m[4] or '') for m in re.findall(r"\['([a-z.]+)',\"([^\"]+)\",\"[^\"]*\",\"[^\"]*\",(\d+)(?:,(\d))?(?:,'([^']+)')?\]", rd(SRC/'content.js'))]
    assert len(recs) >= 12, recs
    cj = rd(SRC/'content.js')
    ytv = json.loads(re.search(r'const YTV=(\{[^}]*\});', cj).group(1))
    soc = json.loads(re.sub(r'(\w+):"', r'"\1":"', re.search(r'const SOC=(\{[^}]*\});', cj).group(1)))
    tools_seo.build(SITE, quran, meals[0], names, recs, ytv, soc)
    U = tools_seo.SITE_URL
    seo = (f'<link rel="canonical" href="{U}/">\n<meta property="og:type" content="website"><meta property="og:site_name" content="Куран Судар">'
           f'<meta property="og:title" content="Куран Судар — Ариун Куран монгол хэлээр"><meta property="og:description" content="Кураны араб эх ба монгол утга агуулга. Унших, сонсох, хайх, тэмдэглэх.">'
           f'<meta property="og:url" content="{U}/"><meta property="og:image" content="{U}/icons/og.jpg"><meta name="twitter:card" content="summary_large_image">'
           '<script type="application/ld+json">' + json.dumps({"@context": "https://schema.org", "@type": "WebSite", "name": "Куран Судар", "sameAs": [soc["yt"], soc["fb"], soc["ig"]], "alternateName": ["Ариун Куран", "Куран монгол хэлээр", "Коран", "Quran in Mongolian"], "url": U + "/", "inLanguage": "mn"}, ensure_ascii=False) + '</script>')
    ns = '<noscript><div style="padding:16px"><h1>Куран Судар — Ариун Куран монгол хэлээр</h1><p><a href="s/">Сурегийн жагсаалт</a></p><ol>' + ''.join(f'<li><a href="s/{i+1}/">{n}</a></li>' for i, n in enumerate(names)) + '</ol></div></noscript>'
    html = re.sub(r'<noscript>.*?</noscript>', lambda m: ns, html, count=1, flags=re.S)
    html = html.replace('<meta name="robots" content="noindex, nofollow">', seo)
    open(SITE/'index.html', 'w', encoding='utf-8').write(html)
shutil.copy(SRC/'_headers', SITE/'_headers')

# ---------- preview/ (tek dosya, claude.ai önizlemesi için) ----------
PREV.mkdir(exist_ok=True)
import base64
covers = {p.stem: 'data:image/webp;base64,' + base64.b64encode(p.read_bytes()).decode() for p in sorted((R/'assets'/'books').glob('*.webp'))}
inline = f'<script>window.__INLINE__={{quran:{js(quran)},meals:{js(meals)},covers:{js(covers)}' + ''.join(f',"{k}":{js(v)}' for k, v in extra.items()) + f'}};</script>\n<script>\n{content}\n</script>\n<script>\n{app}\n</script>'
ph = tpl.replace('<!--PWA-->', '').replace('<!--INLINE-->', inline).replace('<script src="content.js"></script>\n', '').replace('<script src="app.js"></script>\n', '')
open(PREV/'index.html', 'w', encoding='utf-8').write(ph)
tot = sum(f.stat().st_size for f in SITE.rglob('*') if f.is_file())
print('site/', round(tot/1e6, 2), 'MB · preview', round((PREV/'index.html').stat().st_size/1e6, 2), 'MB · ver', ver)
