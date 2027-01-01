// node tests/browser.mjs "http://127.0.0.1:8438/index.html?args=pruefung,szene=pause,seite=profil,fokus=1,bei=120,bilder=99999" --ablauf=tests/profil_ablauf.mjs     Profil im Browser laden und wieder herunterladen
const DATEI = '[rekord]\n\nlaeufe=7\n\n[werk]\n\npigment=123\nhat=["nodachi"]\ntaten=[]\n';
export default async ({ js, tipp, foto, warte }) => {
  let gut = true; const ok = (n, x) => { console.log(x ? '  ok    ' : '  FEHLER', n); gut &&= !!x; };
  await js(`(()=>{const k=HTMLInputElement.prototype.click;HTMLInputElement.prototype.click=function(){if(this.type==='file')window.FELD=this;else k.call(this)};const c=URL.createObjectURL;URL.createObjectURL=b=>{if(b instanceof Blob)b.text().then(t=>window.RAUS=t);return c.call(URL,b)};document.querySelector('#los').click()})()`);
  await warte(6000); await foto('profil_1'); await tipp('Enter'); await warte(700); ok('Dateiauswahl geht auf', await js(`!!window.FELD && FELD.accept==='.sumi'`));
  const gib = async t => { await js(`(()=>{const d=new DataTransfer();d.items.add(new File([${JSON.stringify(t)}],'a.sumi'));FELD.files=d.files;FELD.dispatchEvent(new Event('change'))})()`); await warte(1200); };
  await gib('kein Profil'); await foto('profil_2'); await gib(DATEI); await warte(1500); await foto('profil_3');
  // Nach dem Laden steht das Titelbild da. Was jetzt im Speicher liegt, gibt das Spiel beim Herunterladen wieder her
  await js(`window.RAUS=''`); for (let i = 0; i < 3; i++) await tipp('ArrowDown'); await foto('profil_4'); await tipp('Enter'); await warte(700); for (let i = 0; i < 6; i++) await tipp('ArrowDown'); await tipp('Enter'); await warte(600); await foto('profil_5'); await tipp('Enter'); await warte(1200); await foto('profil_6');
  ok('Geladenes Profil kommt beim Herunterladen wieder heraus', await js(`/pigment=123/.test(RAUS) && /laeufe=7/.test(RAUS) && /nodachi/.test(RAUS)`));
  return gut; };
