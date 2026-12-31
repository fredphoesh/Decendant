#pragma once

// Decendant: the phone page at /phone. Machine on/off, temperature, water and connection, and
// the tablet's own screen to tap ("Remote control").
inline constexpr const char* WEB_PHONE_PAGE = R"HTML(<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover, user-scalable=no">
<meta name="theme-color" content="#17172a">
<meta name="mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-title" content="Decendant">
<meta name="apple-mobile-web-app-status-bar-style" content="black">
<link rel="manifest" href="/phone.webmanifest" crossorigin="use-credentials">
<link rel="icon" href="/favicon.png">
<link rel="apple-touch-icon" href="/apple-touch-icon.png">
<title>Decendant</title>
<style>
*{box-sizing:border-box;margin:0;-webkit-tap-highlight-color:transparent}
html,body{height:100%}
body{background:#17172a;color:#fff;font-family:system-ui,-apple-system,Roboto,sans-serif;overflow:hidden;
  user-select:none;-webkit-user-select:none;overscroll-behavior:none}
button{font:inherit;color:#fff;border:0;cursor:pointer}
button:focus-visible{outline:3px solid #ffb000;outline-offset:3px}
#app{height:100%;display:flex;flex-direction:column;max-width:460px;margin:0 auto;
  padding:calc(20px + env(safe-area-inset-top)) 20px calc(20px + env(safe-area-inset-bottom))}
header{display:flex;justify-content:space-between;align-items:center;gap:12px}
h1{font-size:26px;font-weight:600}
#conn{display:flex;align-items:center;gap:9px;font-size:16px;color:#c4c4d6;text-align:right}
#dot{width:18px;height:18px;border-radius:50%;background:#77778c;flex:none}
#dot.ok{background:#00cc6d}#dot.part{background:#ffb000}#dot.bad{background:#e9455f}
.card{background:#242438;border-radius:18px;padding:16px;text-align:center}
.label{font-size:15px;color:#b4b4c8}
.value{font-size:32px;font-weight:600;margin-top:2px}
#stateCard{margin-top:22px}
#pair{display:grid;grid-template-columns:1fr 1fr;gap:14px;margin-top:14px}
#temp{color:#ff6b7f}#water{color:#7ba6ff}
#middle{flex:1;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:16px;min-height:0}
#power{width:min(52vw,210px,32vh);aspect-ratio:1;border-radius:50%;background:#242438;border:6px solid #77778c;
  font-size:22px;font-weight:600;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:8px}
#power.on{border-color:#00cc6d}
#power.off{border-color:#e9455f}
#power.busy{border-color:#ffb000}
#power:disabled{opacity:.4;cursor:default}
#power svg{width:28%;height:28%}
#note{min-height:22px;font-size:16px;color:#ffb000;text-align:center}
#install{height:44px;padding:0 22px;border-radius:22px;background:#33334d;font-size:17px;flex:none}
#install[hidden]{display:none}
#remote{height:60px;border-radius:18px;background:#4d86f7;font-size:20px;font-weight:600;flex:none}
#remote:disabled{opacity:.4}
#mirror{display:none;position:fixed;inset:0;background:#0b0b14;flex-direction:column}
#stage{flex:1;min-height:0;display:flex;align-items:center;justify-content:center;touch-action:none;position:relative}
#screen{display:block;max-width:100%;max-height:100%;touch-action:none;-webkit-touch-callout:none}
#screenNote{position:absolute;left:20px;right:20px;text-align:center;font-size:18px;color:#c4c4d6;pointer-events:none}
#back{height:56px;background:#4d86f7;font-size:19px;font-weight:600;flex:none;padding-bottom:env(safe-area-inset-bottom)}
#turn{text-align:center;font-size:15px;color:#b4b4c8;padding:12px;flex:none}
body.mirror #app{display:none}body.mirror #mirror{display:flex}
@media (orientation:landscape){
  #turn{display:none}
  #mirror{flex-direction:row}
  #back{width:calc(54px + env(safe-area-inset-left));height:auto;padding:0;order:-1;
    display:flex;align-items:center;justify-content:center}
  #back span{writing-mode:vertical-rl;transform:rotate(180deg);line-height:1;white-space:nowrap}
  #app{max-width:760px;display:grid;grid-template-columns:1fr 1fr;grid-template-rows:auto auto 1fr auto;column-gap:24px;
    padding:12px calc(20px + env(safe-area-inset-right)) 12px calc(20px + env(safe-area-inset-left))}
  header{grid-column:1/3}
  #stateCard,#pair{grid-column:1;margin-top:12px;align-self:start}
  .card{padding:8px}.value{font-size:26px}
  #middle{grid-column:2;grid-row:2/5}
  #power{width:min(48vh,190px)}
  #remote{grid-column:1;grid-row:4;height:48px}
}
</style>
</head>
<body>
<main id="app">
  <header><h1>Decendant</h1><div id="conn" role="status"><span id="connText">Connecting…</span><span id="dot"></span></div></header>
  <div class="card" id="stateCard"><div class="label">Machine</div><div class="value" id="state">–</div></div>
  <div id="pair">
    <div class="card"><div class="label">Temperature</div><div class="value" id="temp">–</div></div>
    <div class="card"><div class="label">Water</div><div class="value" id="water">–</div></div>
  </div>
  <div id="middle">
    <button id="power" disabled>
      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" aria-hidden="true"><path d="M12 3v9M6.3 6.8a8 8 0 1 0 11.4 0"/></svg>
      <span id="powerText">Turn on</span>
    </button>
    <div id="note" role="status"></div>
    <button id="install" hidden>Install as an app</button>
  </div>
  <button id="remote" disabled>Remote control</button>
</main>
<section id="mirror" aria-label="Tablet screen">
  <div id="stage"><img id="screen" alt="The tablet's screen" draggable="false"><div id="screenNote">Loading the tablet's screen…</div></div>
  <div id="turn">Turn the phone sideways for a bigger picture</div>
  <button id="back"><span>Simple view</span></button>
</section>
<script>
const $ = id => document.getElementById(id);
const FLOWING = ['Preinfusion', 'Pouring', 'Steaming', 'HotWater', 'Flushing', 'EspressoPreheating'];
const away = location.hostname.endsWith('.ts.net');
let status = null, wanted = null, wantedSince = 0, failures = 0, sawCold = false, audio = null;

function get(url, options, ms) {
  const abort = new AbortController(), timer = setTimeout(() => abort.abort(), ms);
  return fetch(url, Object.assign({cache: 'no-store', signal: abort.signal}, options)).then(r => {
    if (r.status === 401) { location.reload(); throw new Error('sign in'); }
    if (!r.ok) throw new Error('HTTP ' + r.status);
    return r;
  }).finally(() => clearTimeout(timer));
}
const post = (url, body) => get(url, {method: 'POST', headers: {'Content-Type': 'application/json'}, body: JSON.stringify(body || {})}, 6000);

function show() {
  const reach = status !== null, connected = reach && status.connected, awake = connected && status.isAwake;
  if (wanted !== null && (awake === wanted || Date.now() - wantedSince > 20000)) {
    $('note').textContent = connected && awake !== wanted ? 'The machine did not answer. Please try again.' : '';
    wanted = null;
  }
  $('dot').className = connected ? 'ok' : reach ? 'part' : failures ? 'bad' : '';
  $('connText').textContent = connected ? 'Connected' : reach ? 'Machine not connected' : failures ? 'Tablet not found' : 'Connecting…';
  $('state').textContent = !connected ? '–' : !awake ? 'Asleep' : status.isReady ? 'Ready' : status.isHeating ? 'Heating' : (status.phase || 'On').replace(/([a-z])([A-Z])/g, '$1 $2');
  $('temp').textContent = connected ? Math.round(status.temperature) + '°C' : '–';
  $('water').textContent = connected ? Math.round(status.waterLevelMl) + ' ml' : '–';
  $('power').disabled = !connected;
  $('power').className = wanted !== null ? 'busy' : awake ? 'on' : connected ? 'off' : '';
  $('powerText').textContent = wanted === true ? 'Turning on…' : wanted === false ? 'Turning off…' : awake ? 'Turn off' : 'Turn on';
  $('remote').disabled = !reach;
  if (!reach && failures) $('note').textContent = 'Check that Decendant is open on the tablet and ' + (away ? 'it has internet.' : 'both are on the same Wi-Fi.');
  else if (wanted === null && $('note').textContent.startsWith('Check')) $('note').textContent = '';
  if (connected && awake && !status.isReady) sawCold = true;
  if (connected && !awake) sawCold = false;
  if (awake && status.isReady && sawCold) { sawCold = false; chime(); }
}
function chime() {
  if (!audio) return;
  [660, 880].forEach((f, i) => {
    const o = audio.createOscillator(), g = audio.createGain(), t = audio.currentTime + i * 0.35;
    o.frequency.value = f; g.gain.setValueAtTime(0.0001, t); g.gain.exponentialRampToValueAtTime(0.4, t + 0.03);
    g.gain.exponentialRampToValueAtTime(0.0001, t + 0.7);
    o.connect(g).connect(audio.destination); o.start(t); o.stop(t + 0.75);
  });
}
async function poll() {
  if (!document.hidden) {
    try { status = await (await get('/api/phone/status', {}, 5000)).json(); failures = 0; }
    catch (e) { if (++failures > 1) status = null; }
    show();
  }
  setTimeout(poll, wanted !== null ? 700 : 2000);
}
$('power').onclick = async () => {
  if (!status || wanted !== null) return;
  // Browsers only allow the "ready" sound after a tap.
  try { audio = audio || new (window.AudioContext || window.webkitAudioContext)(); audio.resume(); } catch (e) {}
  const wake = !status.isAwake;
  wanted = wake; wantedSince = Date.now(); $('note').textContent = ''; show();
  try { await post(wake ? '/api/power/wake' : '/api/power/sleep'); }
  catch (e) { wanted = null; show(); $('note').textContent = 'That did not reach the tablet. Please try again.'; }
};

// Remote control: one picture at a time, the next asked for once this one has arrived.
let mirroring = false, pictureUrl = null;
const wait = ms => new Promise(r => setTimeout(r, ms));
async function mirror() {
  while (mirroring) {
    const began = Date.now();
    const width = Math.min(1600, Math.round(Math.max(innerWidth, innerHeight) * Math.min(devicePixelRatio || 1, 2)));
    try {
      if (!document.hidden) {
        const blob = await (await get('/api/phone/screen?width=' + width, {}, 6000)).blob();
        const next = URL.createObjectURL(blob);
        $('screen').src = next;
        try { await $('screen').decode(); } catch (e) {}
        if (pictureUrl) URL.revokeObjectURL(pictureUrl);
        pictureUrl = next;
        $('screenNote').textContent = '';
      }
    } catch (e) {
      $('screenNote').textContent = 'The tablet\'s screen is off, or Decendant is not in front.';
      await wait(1000);
    }
    // Gentle while water is flowing: the tablet has a shot to look after.
    const pause = status && FLOWING.includes(status.phase) ? 1000 : 150;
    await wait(Math.max(30, pause - (Date.now() - began)));
  }
}
$('remote').onclick = async () => {
  document.body.classList.add('mirror');
  if (!mirroring) { mirroring = true; mirror(); }
  try { await document.documentElement.requestFullscreen(); await screen.orientation.lock('landscape'); } catch (e) {}
};
function simple() {
  mirroring = false;
  document.body.classList.remove('mirror');
  try { screen.orientation.unlock(); } catch (e) {}
  if (document.fullscreenElement) document.exitFullscreen().catch(() => {});
}
$('back').onclick = simple;
document.addEventListener('fullscreenchange', () => { if (!document.fullscreenElement && mirroring) simple(); });

// Touches go one after another, so a release never overtakes its press; only the newest move waits.
let queue = [], sending = false, finger = null;
async function send() {
  if (sending) return;
  sending = true;
  while (queue.length) { try { await post('/api/phone/touch', queue.shift()); } catch (e) {} }
  sending = false;
}
function touch(type, e) {
  const r = $('screen').getBoundingClientRect(), clamp = v => Math.min(1, Math.max(0, v));
  if (!r.width || !r.height) return;
  const at = {type: type, x: clamp((e.clientX - r.left) / r.width), y: clamp((e.clientY - r.top) / r.height)};
  const last = queue[queue.length - 1];
  if (type === 1 && last && last.type === 1) queue[queue.length - 1] = at; else queue.push(at);
  send();
}
const pic = $('screen');
pic.addEventListener('pointerdown', e => { if (finger !== null) return; finger = e.pointerId; try { pic.setPointerCapture(finger); } catch (x) {} touch(0, e); e.preventDefault(); });
pic.addEventListener('pointermove', e => { if (e.pointerId === finger) touch(1, e); });
['pointerup', 'pointercancel'].forEach(n => pic.addEventListener(n, e => { if (e.pointerId === finger) { finger = null; touch(2, e); } }));
pic.addEventListener('contextmenu', e => e.preventDefault());
// Chrome offers this only where the page can really be installed; elsewhere the button stays away.
let offer = null;
addEventListener('beforeinstallprompt', e => { e.preventDefault(); offer = e; $('install').hidden = false; });
addEventListener('appinstalled', () => { $('install').hidden = true; });
$('install').onclick = async () => { $('install').hidden = true; if (offer) { offer.prompt(); offer = null; } };
document.addEventListener('visibilitychange', () => { if (!document.hidden) { failures = 0; } });
poll();
</script>
</body>
</html>
)HTML";

inline constexpr const char* WEB_PHONE_MANIFEST = R"JSON({"name":"Decendant","short_name":"Decendant","id":"/phone","start_url":"%START%",
"scope":"/","display":"standalone","background_color":"#17172a","theme_color":"#17172a",
"icons":[{"src":"/android-icon-192.png","sizes":"192x192","type":"image/png"},
{"src":"/phone-icon-512.png","sizes":"512x512","type":"image/png"},
{"src":"/phone-icon-512.png","sizes":"512x512","type":"image/png","purpose":"maskable"}]})JSON";
