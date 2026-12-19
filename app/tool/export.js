// Sitenin src/ ve i18n verisini Flutter varlıklarına aktarır: node app/tool/export.js
const fs=require('fs'),path=require('path');
const R=path.resolve(__dirname,'../..'),OUT=path.join(__dirname,'../assets/data');
const app=fs.readFileSync(R+'/src/app.js','utf8');
const I18X={kk:JSON.parse(fs.readFileSync(R+'/i18n/kk.json')),ky:JSON.parse(fs.readFileSync(R+'/i18n/ky.json'))};
// `const NAME=` ifadesinin değerini (dengeli parantez) metin olarak çıkar
function lit(src,name){const m=new RegExp('(?:const|let) '+name+'=').exec(src);if(!m)throw name;let i=m.index+m[0].length,st=[],q=null,out='';const s0=i;
  for(;i<src.length;i++){const c=src[i];
    if(q){if(c==='\\'){i++;continue}if(c===q)q=null;continue}
    if(c==='"'||c==="'"||c==='`'){q=c;continue}
    if(c==='{'||c==='['||c==='(')st.push(c);else if(c==='}'||c===']'||c===')'){st.pop();if(!st.length)return src.slice(s0,i+1)}}
  throw 'eof '+name}
fs.mkdirSync(OUT,{recursive:true});
const ev=(code,ctx={})=>Function(...Object.keys(ctx),'return ('+code+')')(...Object.values(ctx));
const content=fs.readFileSync(R+'/src/content.js','utf8');
const names=['TOPICS','LETTERS','LNAME','NONJOIN','ELIFBA','SIGNS','INTRO','RECITERS','REC_OLD','KB','ELF_T','EXTRA_MEALS','BOOKS','BK_T','SOC','YTV','CONTACT_EMAIL'];
const C=Function('I18X',content+';return {'+names.join(',')+'}')(I18X);
const D={quran:JSON.parse(fs.readFileSync(R+'/data/quran.json'))};
const NM=ev(lit(app,'NM'),{D:D.quran});NM.kk=I18X.kk.sn;NM.ky=I18X.ky.sn;delete NM.tr;
const T=ev(lit(app,'T'));delete T.tr;
for(const l of ['kk','ky'])T[l]=Object.assign({},T.en,I18X[l].T);
['mn','en','kk','ky'].forEach(l=>{T[l].sentAt=T[l].sentAt??''});
let fnk=[];for(const l in T)for(const k in T[l])if(typeof T[l][k]==='function')fnk.push(l+'.'+k);
const IC=ev(lit(app,'IC')),IMGST=ev(lit(app,'IMGST'));
const out={T,NM,IC,IMGST,...C,I18X:{kk:{topics:I18X.kk.topics,recit:I18X.kk.recit,lname:I18X.kk.lname,intro:I18X.kk.intro},ky:{topics:I18X.ky.topics,recit:I18X.ky.recit,lname:I18X.ky.lname,intro:I18X.ky.intro}}};
const s=JSON.stringify(out,(k,v)=>typeof v==='function'?(fnk.push('fn:'+k),undefined):v instanceof Set?[...v]:v);
fs.writeFileSync(OUT+'/content.json',s);
for(const f of ['quran','meals','meal-kk','meal-ky','trm'])fs.copyFileSync(R+'/data/'+f+'.json',OUT+'/'+f+'.json');
fs.mkdirSync(OUT+'/vakit',{recursive:true});for(const f of fs.readdirSync(R+'/data/vakit'))fs.copyFileSync(R+'/data/vakit/'+f,OUT+'/vakit/'+f);
fs.mkdirSync(OUT+'/wt',{recursive:true});for(const f of fs.readdirSync(R+'/data/wt'))fs.copyFileSync(R+'/data/wt/'+f,OUT+'/wt/'+f);
// QCF sayfa düzeni (mushaf/pages/NNN.json) tek dosya
const qp={};for(let i=1;i<=604;i++){const f=R+'/mushaf/pages/'+String(i).padStart(3,'0')+'.json';if(fs.existsSync(f))qp[i]=JSON.parse(fs.readFileSync(f))}
fs.writeFileSync(OUT+'/qcf_pages.json',JSON.stringify(qp));
const IMG=path.join(__dirname,'../assets/img');fs.mkdirSync(IMG+'/books',{recursive:true});fs.mkdirSync(IMG+'/sn',{recursive:true});
for(const f of fs.readdirSync(R+'/assets/books'))fs.copyFileSync(R+'/assets/books/'+f,IMG+'/books/'+f);
for(const f of fs.readdirSync(R+'/mushaf/tr/sn'))fs.copyFileSync(R+'/mushaf/tr/sn/'+f,IMG+'/sn/'+f);
fs.copyFileSync(R+'/mushaf/tr/bsm.webp',IMG+'/bsm.webp');fs.copyFileSync(R+'/assets/icon-512.png',IMG+'/icon-512.png');
console.log('content.json',s.length,'fonksiyon:',fnk.join(' ')||'yok');
