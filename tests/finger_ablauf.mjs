// node tests/browser.mjs http://127.0.0.1:8437/ --handy --gross=844x390 --ablauf=tests/finger_ablauf.mjs     Laden, Titelbild, Kampf und Pause nur mit Fingern
export default async ({ js, cdp, foto, warte }) => {
  const F = new Map(), sende = type => cdp('Input.dispatchTouchEvent', { type, touchPoints: [...F].map(([id, [x, y]]) => ({ x, y, id })) });
  const runter = async (id, x, y) => { F.set(id, [x, y]); await sende('touchStart'); await warte(60); }, zieh = async (id, x, y) => { F.set(id, [x, y]); await sende('touchMove'); await warte(60); }, hoch = async id => { F.delete(id); await sende(F.size ? 'touchMove' : 'touchEnd'); await warte(60); };
  const tipp = async (x, y) => { await runter(0, x, y); await hoch(0); await warte(250); }, H = await js('innerHeight'), B = await js('innerWidth'), k = H / 1080;
  const los = async () => { const [x, y] = await js(`(()=>{const r=document.querySelector('#los').getBoundingClientRect();return[r.x+r.width/2,r.y+r.height/2]})()`); await tipp(x, y); };
  for (let i = 0; i < 60 && !(await js('window.DRIN===true')); i++) { await los(); await warte(900); }
  const drin = await js('window.DRIN===true'); console.log(drin ? '  ok     im Spiel' : '  FEHLER Start'); await warte(3000); await foto('fa1');
  await tipp(300 * k, 726 * k); await warte(7000); await foto('fa2');
  for (let i = 0; i < 6; i++) { await tipp(B * .6, H * .5); await warte(300); }
  await runter(0, 110, H - 90); await zieh(0, 150, H - 110); await warte(900); await runter(1, B - 215 * k, H - 215 * k); await warte(150); await foto('fa3'); await hoch(1); await warte(300); await hoch(0);
  await tipp(84 * k, 275 * k); await warte(900); await foto('fa4'); return drin;
};
