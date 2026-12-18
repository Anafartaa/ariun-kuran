"""Arama motorları için: her sure için ayrı sayfa (s/<n>/), sure listesi (s/), sitemap.xml, robots.txt.
Metinler yalnız data/quran.json (Arapça) ve data/meals.json (Moğolca meal) — yeni metin yok.
Arayüz kelimeleri uygulamanın Moğolca arayüzünden (T.mn) alındı."""
import html, json, os, re

SITE_URL = os.environ.get('SITE_URL', 'https://kuransudar.com').rstrip('/')  # alan adı alınınca burası değişir
UI = {'app': 'Куран Судар', 'home': 'Нүүр', 'read': 'Унших', 'surahs': 'Сурегийн жагсаалт', 'ayahs': 'айлдвар',
      'mecca': 'Мекке', 'medina': 'Мадина', 'prev': 'Өмнөх', 'next': 'Дараах', 'page': 'Хуудас', 'sure': 'суре',
      'sub': 'Кураны араб эх ба монгол утга агуулга', 'play': 'Сонсох', 'pause': 'Зогсоох', 'reciter': 'Уншигч',
      'vid': 'Энэ сурег видеогоор үзэх', 'aerr': 'Аудио тоглуулж чадсангүй. Интернэт холболтоо шалгана уу.'}
PLAY = '<svg viewBox="0 0 24 24"><path d="M7 4.5v15l12.5-7.5z" fill="currentColor"/></svg>'
PAUSE = '<svg viewBox="0 0 24 24"><path d="M7 4.5h3.5v15H7zM13.5 4.5H17v15h-3.5z" fill="currentColor"/></svg>'
YT = '<svg viewBox="0 0 24 24"><path d="M21.6 7.2a2.6 2.6 0 00-1.8-1.8C18.2 5 12 5 12 5s-6.2 0-7.8.4A2.6 2.6 0 002.4 7.2 27 27 0 002 12a27 27 0 00.4 4.8 2.6 2.6 0 001.8 1.8C5.8 19 12 19 12 19s6.2 0 7.8-.4a2.6 2.6 0 001.8-1.8A27 27 0 0022 12a27 27 0 00-.4-4.8z" fill="#e62117"/><path d="M10 15.2V8.8l5.4 3.2z" fill="#fff"/></svg>'
SOCF = ''
PA = f'<button class="pa" type="button" aria-label="Сонсох">{PLAY}</button>'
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
ol.sl small{color:var(--mut)}
.ytf{max-width:640px;margin:0 auto 22px;text-align:center}.ytf button{display:inline-flex;align-items:center;gap:10px;background:var(--card);color:var(--ink);border:1px solid var(--line);border-radius:999px;padding:9px 18px;font:500 15px 'Golos Text',sans-serif;cursor:pointer}
.ytf button svg{width:22px;height:22px}.ytf .yb{position:relative;aspect-ratio:16/9;border-radius:12px;overflow:hidden;background:#000}.ytf iframe{position:absolute;inset:0;width:100%;height:100%;border:0}
footer .so{display:flex;justify-content:center;gap:16px;margin-top:8px}footer .so a{color:var(--mut)}
.ay{position:relative;scroll-margin:90px 0 120px}.ay.on{border-color:var(--gold);box-shadow:0 0 0 2px rgba(201,162,74,.35);background:color-mix(in srgb,var(--card) 88%,var(--gold))}
.pa{float:left;margin:6px 12px 4px 0;width:34px;height:34px;border-radius:50%;border:1px solid var(--line);background:var(--bg);color:var(--ink);cursor:pointer;display:grid;place-items:center;padding:0}
.pa svg{width:14px;height:14px}.ay.on .pa{background:var(--nav);color:#e8c77a;border-color:var(--nav)}a.n{text-decoration:none}
#bar{position:sticky;bottom:0;z-index:5;background:var(--nav);color:#fff;padding:10px 12px;padding-bottom:max(10px,env(safe-area-inset-bottom));box-shadow:0 -4px 18px rgba(0,0,0,.18)}
#bar .w{display:flex;align-items:center;gap:10px}#pb{flex:none;display:flex;align-items:center;gap:8px;background:#e8c77a;color:#0f1b38;border:0;border-radius:999px;padding:9px 18px;font:600 15px 'Golos Text',sans-serif;cursor:pointer}
#pb svg{width:16px;height:16px}#rc{flex:1;min-width:0;max-width:300px;background:#1b2a4f;color:#fff;border:1px solid #33467a;border-radius:10px;padding:8px;font:14px 'Golos Text',sans-serif}
#cur{margin-left:auto;font-size:14px;color:#d9e0ee;white-space:nowrap}#bar #er{display:none;color:#ffb4a8;font-size:13px;padding-top:6px}
@media(max-width:520px){#cur{display:none}#pb{padding:9px 14px}}ol.sl .a{font:20px 'Amiri Quran',serif}footer{text-align:center;color:var(--mut);font-size:13px;padding:20px}"""

AD = str.maketrans('0123456789', '٠١٢٣٤٥٦٧٨٩')
def e(s): return html.escape(s, quote=True)

def page(title, desc, path, body, pre, lang='mn', bar='', ld=''):
    url = f'{SITE_URL}/{path}'
    return f"""<!DOCTYPE html><html lang="{lang}"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>{e(title)}</title><meta name="description" content="{e(desc)}"><link rel="canonical" href="{url}">
<meta property="og:type" content="article"><meta property="og:site_name" content="{UI['app']}"><meta property="og:title" content="{e(title)}">
<meta property="og:description" content="{e(desc)}"><meta property="og:url" content="{url}"><meta property="og:image" content="{SITE_URL}/icons/og.jpg">
<meta name="twitter:card" content="summary_large_image"><meta name="theme-color" content="#0f1b38"><link rel="icon" href="{pre}icons/icon-192.png">
{FONTS}<style>{CSS}</style>{ld}</head><body>
<header><div class="w"><a href="{pre}">{UI['app']}</a><nav><a href="{pre}">{UI['home']}</a><a href="{pre}s/">{UI['surahs']}</a></nav></div></header>
<main class="w">{body}</main>{bar}<footer>{UI['app']} · {UI['sub']}{SOCF}</footer></body></html>"""

def build(SITE, quran, meal, names, recs=(), ytv=None, soc=None):
    ytv = ytv or {}; soc = soc or {}
    global SOCF
    SOCF = ('<div class="so">' + ''.join(f'<a href="{soc[k]}" target="_blank" rel="noopener">{n}</a>' for k, n in (('yt', 'YouTube'), ('fb', 'Facebook'), ('ig', 'Instagram')) if k in soc) + '</div>') if soc else ''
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
            rows.append(f'<div class="ay bsm" data-a="0">{PA}<p class="ar" style="text-align:center">{e(T[0])}</p><p class="mn">{e(bism)}</p></div>')
        for a in range(1, n + 1):
            i = i0 + a - 1; m = (arr[i] or '').strip()
            if not m and (s, a) in merged: m = f'↑ {s}:{merged[(s, a)]}–{a}'
            rows.append(f'<div class="ay" id="{a}" data-a="{a}">{PA}<p class="ar">{e(T[i])} <span class="an">﴿{str(a).translate(AD)}﴾</span></p>'
                        f'<p class="mn"><a class="n" href="../../#a-{s}-{a}">{s}:{a}</a>{e(m)}</p></div>')
        first = next((x for x in arr[i0:i0+n] if x), '')
        desc = f'{s}. {nm} {UI["sure"]} ({place}, {n} {UI["ayahs"]}) — {UI["sub"]}. ' + re.sub(r'\s+', ' ', first)[:120]
        nav = ('<div class="pn">' + (f'<a href="../{s-1}/">← {s-1}. {e(names[s-2])}</a>' if s > 1 else '<span></span>')
               + (f'<a href="../{s+1}/">{s+1}. {e(names[s])} →</a>' if s < 114 else '<span></span>') + '</div>')
        body = (f'<p class="ar1">سُورَةُ {e(an)}</p><h1>{s}. {e(nm)}</h1>'
                f'<div class="meta">{place} · {n} {UI["ayahs"]} · {UI["page"]} {P[i0]}</div>'
                f'<p class="cta"><a class="btn" href="../../#a-{s}-1">{UI["read"]}</a></p>'
                + (f'<div class="ytf" data-v="{ytv[str(s)]}" data-l="{soc.get("ytl","")}"><button type="button">{YT}<span>{UI["vid"]}</span></button></div>' if str(s) in ytv else '')
                + ''.join(rows) + nav)
        d = SITE/'s'/str(s); d.mkdir(parents=True, exist_ok=True)
        title = f'{s}. {nm} {UI["sure"]} — Куран монгол хэлээр | {UI["app"]}'
        ld = '<script type="application/ld+json">' + json.dumps({"@context": "https://schema.org", "@type": "BreadcrumbList", "itemListElement": [
            {"@type": "ListItem", "position": 1, "name": UI['app'], "item": f'{SITE_URL}/'},
            {"@type": "ListItem", "position": 2, "name": UI['surahs'], "item": f'{SITE_URL}/s/'},
            {"@type": "ListItem", "position": 3, "name": f'{s}. {nm} {UI["sure"]}', "item": f'{SITE_URL}/s/{s}/'}]}, ensure_ascii=False) + '</script>'
        bar = (f'<div id="bar"><div class="w"><button id="pb" type="button">{PLAY}<span>{UI["play"]}</span></button>'
               f'<select id="rc" aria-label="{UI["reciter"]}"></select><span id="cur"></span></div><div class="w" id="er">{UI["aerr"]}</div></div>'
               f'<script>window.SP={{s:{s},i0:{i0},n:{n},b:{"true" if s not in (1, 9) else "false"}}}</script><script src="../p.js" defer></script>')
        (d/'index.html').write_text(page(title, desc, f's/{s}/', body, '../../', bar=bar, ld=ld), encoding='utf-8')
        urls.append((f'{SITE_URL}/s/{s}/', '0.8'))
        items.append(f'<li><a href="{s}/"><span>{s}. {e(nm)}<br><small>{place} · {n} {UI["ayahs"]}</small></span><span class="a">{e(an)}</span></a></li>')
    body = f'<h1>{UI["surahs"]}</h1><div class="meta">{UI["sub"]}</div><ol class="sl">{"".join(items)}</ol>'
    (SITE/'s'/'index.html').write_text(page(f'{UI["surahs"]} — Ариун Куран монгол хэлээр | {UI["app"]}', f'{UI["app"]}: 114 {UI["sure"]} — {UI["sub"]}.', 's/', body, '../'), encoding='utf-8')
    js = (P_JS.replace('__RECS__', json.dumps([list(r) for r in recs], ensure_ascii=False))
          .replace('__PLAY__', json.dumps(PLAY)).replace('__PAUSE__', json.dumps(PAUSE))
          .replace('__UI__', json.dumps({k: UI[k] for k in ('play', 'pause', 'sure')}, ensure_ascii=False)))
    (SITE/'s'/'p.js').write_text(js, encoding='utf-8')
    sm = ''.join(f'<url><loc>{u}</loc><priority>{p}</priority></url>' for u, p in urls)
    (SITE/'sitemap.xml').write_text(f'<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">{sm}</urlset>\n', encoding='utf-8')
    (SITE/'robots.txt').write_text(f'User-agent: *\nAllow: /\nSitemap: {SITE_URL}/sitemap.xml\n')

P_JS = r"""(()=>{
const R=__RECS__,U=__UI__,PL=__PLAY__,PS=__PAUSE__,P=window.SP;if(!P)return;
const DIB='https://webdosya.diyanet.gov.tr/kuran/kuranikerim/Sound/';
const $=q=>document.querySelector(q),pb=$('#pb'),rc=$('#rc'),cur=$('#cur'),er=$('#er');
let st={};try{st=JSON.parse(localStorage.getItem('qk_set')||'{}')||{}}catch(e){}
const ord=[...R.filter(r=>r[3]),...R.filter(r=>r[4]),...R.filter(r=>!r[3]&&!r[4])];
rc.innerHTML=ord.map(r=>`<option value="${r[0]}">${r[1]}</option>`).join('');
if(R.some(r=>r[0]===st.rec))rc.value=st.rec;
rc.onchange=()=>{try{const o=JSON.parse(localStorage.getItem('qk_set')||'{}')||{};o.rec=rc.value;localStorage.setItem('qk_set',JSON.stringify(o))}catch(e){}if(!au.paused)go(a)};
const rec=()=>R.find(r=>r[0]===rc.value)||R[0];
const url=k=>{const r=rec();if(r[4])return `${DIB}${r[4]}/${P.s}_${k}.mp3`;return `https://cdn.islamic.network/quran/audio/${r[2]}/${r[0]}/${k?P.i0+k:1}.mp3`};
const au=new Audio();au.preload='auto';let a=P.b?0:1;
const card=k=>document.querySelector(`.ay[data-a="${k}"]`);
const vis=el=>{const b=el.getBoundingClientRect(),h=innerHeight-($('#bar').offsetHeight||0);return b.top>=60&&b.bottom<=h};
function mark(){document.querySelectorAll('.ay.on').forEach(x=>x.classList.remove('on'));const c=card(a);if(c){c.classList.add('on');if(!vis(c))c.scrollIntoView({behavior:'smooth',block:'center'})}
 cur.textContent=a?`${P.s}:${a}`:'';}
function ui(){const p=!au.paused;pb.innerHTML=(p?PS:PL)+`<span>${p?U.pause:U.play}</span>`;
 document.querySelectorAll('.ay').forEach(c=>{const b=c.querySelector('.pa');if(b)b.innerHTML=(p&&+c.dataset.a===a)?PS:PL})}
function go(k){a=k;er.style.display='none';au.src=url(k);au.play().catch(()=>{});mark();
 if('mediaSession' in navigator)try{navigator.mediaSession.metadata=new MediaMetadata({title:document.querySelector('h1').textContent+(k?` · ${P.s}:${k}`:''),artist:rec()[1],album:'Куран Судар'})}catch(e){}}
au.onended=()=>{if(a<P.n)go(a+1);else{document.querySelectorAll('.ay.on').forEach(x=>x.classList.remove('on'));a=P.b?0:1;ui()}};
au.onplay=au.onpause=ui;au.onerror=()=>{if(au.src){er.style.display='block';ui()}};
pb.onclick=()=>{if(!au.paused)au.pause();else if(au.src)au.play().catch(()=>{});else go(a)};
document.querySelectorAll('.ay .pa').forEach(b=>b.onclick=()=>{const k=+b.closest('.ay').dataset.a;if(k===a&&!au.paused)au.pause();else if(k===a&&au.src)au.play().catch(()=>{});else go(k)});
if('mediaSession' in navigator)try{navigator.mediaSession.setActionHandler('nexttrack',()=>{if(a<P.n)go(a+1)});navigator.mediaSession.setActionHandler('previoustrack',()=>{if(a>(P.b?0:1))go(a-1)})}catch(e){}
const yf=document.querySelector('.ytf');if(yf)yf.querySelector('button').onclick=()=>{au.pause();yf.innerHTML=`<div class="yb"><iframe src="https://www.youtube-nocookie.com/embed/${yf.dataset.v}?autoplay=1&rel=0" title="YouTube" allow="autoplay; encrypted-media; picture-in-picture; fullscreen" allowfullscreen></iframe></div>`};
const h=+location.hash.slice(1);if(h>=1&&h<=P.n)a=h;
})();"""
