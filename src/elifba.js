/* ---------- Elif-Ba (v13): Diyanet'in Elif-Ba'sı (kuran.diyanet.gov.tr/elifba) birebir ----------
   Kullanıcı Diyanet'ten izin aldığını bildirdi (11.12.2026). Ders verisi data/elifba.json (Diyanet portalının ders tanımlarından),
   sesler ve resimler kullanıcının tarayıcısından doğrudan Diyanet'ten (kuran.diyanet.gov.tr/elifba/data/sound|img/…)
   Açıklama metinleri ve anlatım sesleri Diyanet'in Türkçe metni (çevrilmedi). Bu dosya build.py ile app.js'in içine eklenir. */
const ELS=Object.assign({les:-1,sub:0},LS.get('elfpos2',{}));let ELD=null,ELDP=null;let ELV=LS.get('elf2',{});
const EB_T={
 cur:{mn:"Сургалтын хөтөлбөр",tr:"Müfredat",en:"Curriculum",kk:"Оқу бағдарламасы",ky:"Окуу программасы"},
 seq:{mn:"Дарааллаар унших",tr:"Sırayla Oku",en:"Read in order",kk:"Ретімен оқу",ky:"Ирети менен окуу"},
 rit:{mn:"Хэмнэлтэйгээр унших",tr:"Ritmik Usulle Oku",en:"Read rhythmically",kk:"Ырғақпен оқу",ky:"Ыргак менен окуу"},
 stop:{mn:"Зогсоох",tr:"Durdur",en:"Stop",kk:"Тоқтату",ky:"Токтотуу"},
 prev:{mn:"Өмнөх хичээл",tr:"Önceki ders",en:"Previous lesson",kk:"Алдыңғы сабақ",ky:"Мурунку сабак"},
 next:{mn:"Дараах хичээл",tr:"Sonraki ders",en:"Next lesson",kk:"Келесі сабақ",ky:"Кийинки сабак"},
 pdf:{mn:"Хичээлийн PDF",tr:"Ders PDF'i",en:"Lesson PDF",kk:"Сабақ PDF",ky:"Сабак PDF"},
 tr:{mn:"Тайлбар, яриа нь Турк хэлээр (Diyanet).",tr:"Açıklamalar ve anlatım sesleri Diyanet'in Türkçe metnidir.",en:"Explanations and narration are Diyanet's Turkish originals.",kk:"Түсіндірмелер мен дыбыстық түсіндірме түрік тілінде (Diyanet).",ky:"Түшүндүрмөлөр жана үн түрк тилинде (Diyanet)."},
 snderr:{mn:"Дуу тоглогдсонгүй (Diyanet сервер). Дахин оролдоно уу.",tr:"Ses çalınamadı (Diyanet sunucusu). Lütfen tekrar deneyin.",en:"Sound could not be played (Diyanet server). Please try again.",kk:"Дыбыс ойнатылмады (Diyanet сервері). Қайта көріңіз.",ky:"Үн ойнотулган жок (Diyanet сервери). Кайра аракет кылыңыз."},
 load:{mn:"Ачаалж байна…",tr:"Yükleniyor…",en:"Loading…",kk:"Жүктелуде…",ky:"Жүктөлүүдө…"},
 err:{mn:"Элифба өгөгдөл ачаалагдсангүй.",tr:"Elif-Ba verisi yüklenemedi.",en:"Could not load the alphabet lessons.",kk:"Әліппе деректері жүктелмеді.",ky:"Алиппе маалыматы жүктөлгөн жок."},
 lesson:{mn:"хичээл",tr:"ders",en:"lessons",kk:"сабақ",ky:"сабак"},
 thin:{mn:"Нарийн авиатай үсгүүд",tr:"İnce Sesli Harfler",en:"Thin letters",kk:"Жіңішке дыбысты әріптер",ky:"Ичке үндүү тамгалар"},
 thick:{mn:"Бүдүүн авиатай үсгүүд",tr:"Kalın Sesli Harfler",en:"Thick letters",kk:"Жуан дыбысты әріптер",ky:"Жоон үндүү тамгалар"},
 parts:{'on-soz-giris':{mn:"Өмнөх үг ба оршил",tr:"Ön Söz ve Giriş",en:"Preface & introduction",kk:"Алғысөз және кіріспе",ky:"Баш сөз жана киришүү"},
  elifba:{mn:"Элифба",tr:"Elif-Ba",en:"Alphabet",kk:"Әліппе",ky:"Алиппе"},tecvid:{mn:"Тажвид",tr:"Tecvid",en:"Tajwid",kk:"Тәжуид",ky:"Тажвид"},
  ekler:{mn:"Хавсралт",tr:"Ekler",en:"Appendix",kk:"Қосымшалар",ky:"Тиркемелер"}}};
const ebT=k=>L(EB_T[k]);
const loadEL=()=>ELDP||(ELDP=getJSON('elifba').then(d=>{ELD=d;return d}));
const ebBase=l=>l.soundBasePath||[l.partKey,l.chapterKey,l.lessonKey].join('/');
const EBD='https://kuran.diyanet.gov.tr/elifba/data/';
const ebSnd=(l,n)=>EBD+'sound/'+ebBase(l)+'/'+n+(n.includes('.')?'':'.mp3');
const ebImg=u=>u.replace(/^\/elifba\/data\//,EBD);
const ebAr=s=>esc(s).replace(/\{/g,'<span class="ebhl">').replace(/\}/g,'</span>');
const isAr=s=>/[؀-ۿ]/.test(s);
/* ses: tek bir Audio; sıra (seq) = [{snd, el}] */
const EAU=new Audio();EAU.preload='auto';let EQ=null,EQI=0,ESL={list:[],k:-1,open:false};
function ebStop(){EAU.pause();EQ=null;document.querySelectorAll('#v-elifba .ebon').forEach(x=>x.classList.remove('ebon'));ebPaintBtns()}
function ebPlay(src,mark){try{EAU.pause();EAU.src=src;EAU.currentTime=0;EAU.play().catch(()=>{})}catch(e){}
  document.querySelectorAll('#v-elifba .ebon').forEach(x=>x.classList.remove('ebon'));if(mark)mark.forEach(x=>x&&x.classList.add('ebon'))}
function ebRun(q,kind){ebStop();if(!q.length)return;EQ={q,kind};EQI=0;ebStep();ebPaintBtns()}
function ebStep(){if(!EQ)return;const it=EQ.q[EQI];if(!it){ebStop();return}
  if(it.k!=null){ESL.k=it.k;ebPanel()}ebPlay(it.src,[it.el]);if(it.el&&innerWidth>900){const r=it.el.getBoundingClientRect();if(r.top<80||r.bottom>innerHeight-ESLH())it.el.scrollIntoView({block:'center',behavior:'smooth'})}}
const ESLH=()=>{const p=$('ebpanel');return p&&p.classList.contains('on')?p.offsetHeight+30:60};
EAU.onended=()=>{if(EQ){EQI++;setTimeout(ebStep,EQ.kind==='rit'?150:350)}else{document.querySelectorAll('#v-elifba .ebon').forEach(x=>x.classList.remove('ebon'));ebPaintBtns()}};
EAU.ontimeupdate=()=>{const b=$('ebbar');if(b&&EAU.duration)b.style.width=(EAU.currentTime/EAU.duration*100)+'%'};
EAU.onplay=EAU.onpause=()=>ebPaintBtns();
EAU.onerror=()=>{if(!EAU.src)return;EQ=null;document.querySelectorAll('#v-elifba .ebon').forEach(x=>x.classList.remove('ebon'));ebPaintBtns();toast(ebT('snderr'))};
function ebPaintBtns(){const p=$('ebpp');if(p)p.innerHTML=ic(EAU.paused?'play':'pause',22);
  document.querySelectorAll('#v-elifba [data-eb="seq"]').forEach(b=>{const on=EQ&&EQ.kind==='seq';b.classList.toggle('on',!!on);b.innerHTML=(on?ic('x',15)+' '+ebT('stop'):ic('play',15)+' '+ebT('seq'))})}
function elfSync(){}
/* ders listesi (Diyanet sırası) */
function ebLessonsOf(ch,part){return ch.lessons.map(x=>ELD.lessons.findIndex(l=>l.chapterKey===ch.key&&l.lessonKey===x.key)).filter(i=>i>=0)}
function renderElifba(){LS.set('elfpos2',{les:ELS.les,sub:0});ebStop();ESL.open=false;
  const v=$('v-elifba');if(!ELD){v.innerHTML=`<h2>${t('elifba')}</h2><p class="muted">${ebT('load')}</p>`;loadEL().then(()=>{if(VIEW==='elifba')renderElifba()}).catch(()=>{v.innerHTML=`<h2>${t('elifba')}</h2><p class="muted">${ebT('err')}</p>`});return}
  if(ELS.les<0||!ELD.lessons[ELS.les]){ebHome(v);return}ebLesson(v,ELD.lessons[ELS.les])}
function ebHome(v){let n=0;
  v.innerHTML=`<div class="ebtop"><h2>${t('elifba')}</h2></div><p class="muted ebnote">${ebT('tr')}</p>`+ELD.parts.map(p=>`<section class="ebpart"><h3>${esc(L(EB_T.parts[p.key]||{tr:p.key}))}</h3>${p.description?`<p class="mt ebdesc">${esc(p.description)}</p>`:''}
  <div class="ebchs">${p.chapters.map(ch=>{const ids=ebLessonsOf(ch,p.key);if(!ids.length)return '';const first=ELD.lessons[ids[0]];const done=ids.filter(i=>ELV[i]).length;
    return `<div class="ebch"><div class="ebchh">${ch.number?`<span class="ebno">${ch.number}</span>`:''}<b>${esc(first.title)}</b><span class="muted">${done}/${ids.length}</span></div>
    <div class="ebls">${ids.map(i=>`<button data-ebl="${i}" class="${ELV[i]?'done':''}">${ELV[i]?ic('check',13):'<i class="dot"></i>'}${esc(ELD.lessons[i].title)}</button>`).join('')}</div></div>`}).join('')}</div></section>`).join('')}
function ebTitleOf(g){return g.title||(g.titleKey==='lesson_groups.thin_letters'?EB_T.thin.tr:g.titleKey==='lesson_groups.thick_letters'?EB_T.thick.tr:'')}
const spk=(src,cls)=>`<button class="ebspk${cls?' '+cls:''}" data-ebs="${esc(src)}" aria-label="▶">${ic('vol',18)}</button>`;
function ebLesson(v,l){ELV[ELS.les]=1;LS.set('elf2',ELV);
  const slides=[];let gi=0;
  const tile=(t,ri)=>{if(t.isHeader)return `<button class="ebtile hd" ${t.sound?`data-ebs="${esc(ebSnd(l,t.sound))}"`:''}><span class="lg">${esc(t.arabic)}</span>${t.label?`<span class="sm">${esc(t.label)}</span>`:''}</button>`;
    const k=t.noSlide?-1:slides.push({ar:t.arabic,src:ebSnd(l,t.sound),img:t.image})-1;
    return `<button class="ebtile${t.image?' im':''}" ${k>=0?`data-ebk="${k}"`:`data-ebs="${esc(ebSnd(l,t.sound))}"`}>${t.image?`<img src="${ebImg(t.image)}" alt="${esc(t.arabic||'')}" loading="lazy">`:isAr(t.arabic)?`<span class="ar" dir="rtl">${ebAr(t.arabic)}</span>`:`<span class="lg">${esc(t.arabic)}</span>`}</button>`};
  const verses=vs=>`<div class="ebay" dir="rtl">${vs.map(x=>{const k=slides.push({ar:x.words.map(w=>w.text).join(' '),src:ebSnd(l,x.sound),ay:1})-1;return `<span class="ebv" data-ebk="${k}">${x.words.map(w=>ebAr(w.text)).join(' ')}${x.number?` <span class="ebvn">${arD(x.number)}</span>`:''}</span>`}).join(' ')}</div>`;
  const groups=l.groups.map(g=>{const gidx=gi++;let h='';
    if(g.preNote)h+=`<div class="ebpre">${g.preNoteSound?spk(ebSnd(l,g.preNoteSound)):''}<p>${esc(g.preNote).replace(/\n/g,'<br>')}</p></div>`;
    const ttl=ebTitleOf(g);if(ttl||g.titleImage)h+=`<div class="ebgt">${g.titleSound?spk(ebSnd(l,g.titleSound)):''}${g.titleImage?`<img src="${ebImg(g.titleImage)}" alt="">`:''}${ttl?`<b>${esc(ttl)}</b>`:''}</div>`;
    if(g.ritmik)h+=`<button class="ebrit" data-ebr="${gidx}">${ic('vol',16)} ${ebT('rit')}</button>`;
    if(g.type==='ayet'&&g.ayetVerses)h+=verses(g.ayetVerses);
    if(g.rows&&g.rows.length)h+=`<div class="ebrows${g.type==='sib'?' sib':''}">${g.rows.map((r,ri)=>`<div class="ebrow${r.isGray?' gray':''}" data-g="${gidx}" ${r.ritmikSound?`data-rs="${esc(ebSnd(l,r.ritmikSound))}"`:''} style="--n:${r.tiles.length}">${r.tiles.map(x=>tile(x,ri)).join('')}</div>`).join('')}</div>`;
    if(g.footerVerses)h+=verses(g.footerVerses);
    if(g.note)h+=`<div class="ebpre note">${g.noteSound?spk(ebSnd(l,g.noteSound)):''}<p>${esc(g.note)}</p></div>`;
    return `<div class="ebgrp">${h}</div>`}).join('');
  ESL.list=slides;ESL.k=-1;
  const all=ELD.lessons,i=ELS.les,pdf=ELD.pdfs[l.chapterKey+'/'+l.lessonKey];
  v.innerHTML=`<div class="ebnav"><button class="chip" data-eb="home">${ic('cl',16)} ${t('elifba')}</button><button class="chip" data-eb="home">${ic('layers',16)} ${ebT('cur')}</button></div>
  <div class="ebtop">${l.titleSound?spk(ebSnd(l,l.titleSound),'big'):''}<h2>${esc(l.title)}</h2><div class="ebact">${slides.length?`<button class="chip" data-eb="seq"></button>`:''}</div></div>
  ${l.description?`<div class="ebpre desc">${l.descriptionSound?spk(ebSnd(l,l.descriptionSound)):''}<div class="ebtx"><p>${esc(l.description).replace(/\n\n/g,'</p><p>').replace(/\n/g,'<br>')}</p></div></div>`:''}
  ${groups}
  <div class="ebfoot">${i>0?`<button class="btn s" data-ebl="${i-1}">${ic('cl',16)} ${ebT('prev')}</button>`:'<span></span>'}${pdf?`<a class="btn s" href="https://kuran.diyanet.gov.tr/elifba/data/ders_pdf/${pdf}" target="_blank" rel="noopener">${ic('dl',16)} ${ebT('pdf')}</a>`:''}${i<all.length-1?`<button class="btn" data-ebl="${i+1}">${ebT('next')} ${ic('cr',16)}</button>`:'<span></span>'}</div>
  <div class="ebpanel" id="ebpanel"></div>`;
  ebPaintBtns()}
/* alttaki büyük harf paneli (Diyanet'teki gibi): büyük yazı, önceki/sonraki, oynat, ilerleme, n/N */
function ebPanel(){const p=$('ebpanel');if(!p)return;const s=ESL.list[ESL.k];if(!s){p.classList.remove('on');return}ESL.open=true;
  p.innerHTML=`<button class="ebx" data-eb="close" aria-label="${t('close')}">${ic('cdn',18)}</button>
  <div class="ebbig"><button class="ebar" data-eb="next" aria-label="${t('next')}"${ESL.k>=ESL.list.length-1?' disabled':''}>${ic('cl',24)}</button>
  <div class="ebbt" dir="rtl">${s.img?`<img src="${ebImg(s.img)}" alt="">`:`<span class="${s.ay?'ay':''}">${ebAr(s.ar)}</span>`}</div>
  <button class="ebar" data-eb="prev" aria-label="${t('prev')}"${ESL.k<=0?' disabled':''}>${ic('cr',24)}</button></div>
  <div class="ebctl"><button class="ebpp" id="ebpp" data-eb="pp"></button><div class="ebprog"><i id="ebbar"></i></div><span class="muted">${ESL.k+1}/${ESL.list.length}</span></div>`;
  p.classList.add('on');ebPaintBtns()}
function ebGo(k,play){if(k<0||k>=ESL.list.length)return;ESL.k=k;ebPanel();const el=document.querySelector(`#v-elifba [data-ebk="${k}"]`);if(play)ebPlay(ESL.list[k].src,[el])}
function elfClick(e){if(VIEW!=='elifba')return false;
  const l=e.target.closest('[data-ebl]');if(l){ELS.les=+l.dataset.ebl;renderElifba();setHash();scrollTo(0,0);return true}
  const k=e.target.closest('[data-ebk]');if(k){EQ=null;ebGo(+k.dataset.ebk,true);return true}
  const s=e.target.closest('[data-ebs]');if(s){EQ=null;ebPlay(s.dataset.ebs,[s.closest('.ebtile')||s]);return true}
  const r=e.target.closest('[data-ebr]');if(r){if(EQ&&EQ.kind==='rit'&&EQ.g===r.dataset.ebr){ebStop();return true}
    const rows=[...document.querySelectorAll(`#v-elifba .ebrow[data-g="${r.dataset.ebr}"][data-rs]`)];ebRun(rows.map(x=>({src:x.dataset.rs,el:x})),'rit');if(EQ)EQ.g=r.dataset.ebr;return true}
  const a=e.target.closest('[data-eb]');if(!a)return false;const act=a.dataset.eb;
  if(act==='home'){ELS.les=-1;renderElifba();setHash();scrollTo(0,0);return true}
  if(act==='seq'){if(EQ&&EQ.kind==='seq'){ebStop();return true}const from=Math.max(0,ESL.k);ebRun(ESL.list.map((x,j)=>({src:x.src,k:j,el:document.querySelector(`#v-elifba [data-ebk="${j}"]`)})).slice(from),'seq');return true}
  if(act==='prev'||act==='next'){EQ=null;ebGo(ESL.k+(act==='next'?1:-1),true);return true}
  if(act==='pp'){if(EAU.paused){if(EAU.src&&EAU.currentTime>0&&!EAU.ended)EAU.play().catch(()=>{});else if(ESL.k>=0)ebGo(ESL.k,true)}else EAU.pause();return true}
  if(act==='close'){ebStop();$('ebpanel').classList.remove('on');ESL.open=false;return true}
  return false}
