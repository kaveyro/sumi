// node tests/browser.mjs "http://127.0.0.1:8438/index.html" --ablauf=tests/fort_ablauf.mjs     Angefangenen Lauf einspielen, Seite neu laden, fortsetzen. Braucht vorher: bash tests/teil.sh fort
import { readFileSync } from 'node:fs';
const DATEI = readFileSync('web/zwischen/leer_fort/Godot/app_userdata/Sumi/fort_probe.sumi', 'utf8');
export default async ({ js, tipp, foto, warte }) => {
  let gut = true; const ok = (n, x) => { console.log(x ? '  ok    ' : '  FEHLER', n); gut &&= !!x; };
  const los = async () => { await js(`document.querySelector('#los').click()`); await warte(6000); };
  await js(`(()=>{const k=HTMLInputElement.prototype.click;HTMLInputElement.prototype.click=function(){if(this.type==='file')window.FELD=this;else k.call(this)}})()`);
  await los(); await foto('fort_1'); for (let i = 0; i < 3; i++) await tipp('ArrowDown'); await tipp('Enter'); await warte(700); for (let i = 0; i < 6; i++) await tipp('ArrowDown'); await tipp('Enter'); await warte(600); await tipp('ArrowDown'); await tipp('Enter'); await warte(700); await foto('fort_2');
  ok('Dateiauswahl geht auf', await js(`!!window.FELD`)); await js(`(()=>{const d=new DataTransfer();d.items.add(new File([${JSON.stringify(DATEI)}],'a.sumi'));FELD.files=d.files;FELD.dispatchEvent(new Event('change'))})()`); await warte(3500); await foto('fort_3');
  await js(`setTimeout(()=>location.reload(),50)`); await warte(9000); await los(); await foto('fort_4'); await tipp('Enter'); await warte(3500); await foto('fort_5'); return gut; };
