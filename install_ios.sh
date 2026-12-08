#!/bin/sh
# Hearby: run once in iSH.
APP="$HOME/listener"
command -v python3 >/dev/null || apk add python3 || exit 1
mkdir -p "$APP" || exit 1
cat > "$APP/index.html" <<'FILE_END'
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Hearby</title>
<style>
  *{box-sizing:border-box}
  body{margin:0;min-height:100vh;font-family:-apple-system,system-ui,sans-serif;color:#fff;text-align:center;
       background:linear-gradient(160deg,#1b1f3b,#0b0c14) fixed;padding:24px 16px}
  main{max-width:380px;margin:0 auto}
  #status{color:#b8bdda;min-height:44px;font-size:17px}
  #btn{width:200px;height:200px;border-radius:50%;border:0;font-size:32px;font-weight:700;color:#fff;margin:12px 0;
       background:linear-gradient(145deg,#4f8cff,#7b4dff);box-shadow:0 0 0 12px #ffffff0d,0 18px 45px #4f6bff66}
  #btn.on{background:linear-gradient(145deg,#3d4670,#2a3052);box-shadow:0 0 0 12px #ffffff0d}
  #btn.on::after{content:"● Mic on";display:block;font-size:15px;font-weight:500;color:#34d399;margin-top:6px}
  .card{background:#ffffff12;border-radius:18px;padding:16px;margin:16px 0;text-align:left}
  .bar{height:12px;border-radius:6px;background:#ffffff1a;overflow:hidden;margin-top:10px}
  #level{height:100%;width:0;background:linear-gradient(90deg,#34d399,#facc15)}
  input,select{width:100%;margin-top:12px;font-size:16px}
  input{height:32px;accent-color:#7b8cff}
  select{padding:10px;border-radius:10px}
  summary{color:#b8bdda}
  #off{width:100%;padding:16px;border-radius:14px;border:1px solid #ffffff40;background:none;color:#fff;font-size:17px}
</style>
</head>
<body>
<main>
  <p id="status">Put on your headphones, then press Start.</p>
  <button id="btn">Start</button>
  <div class="card">Sound level<div class="bar"><div id="level"></div></div></div>
  <div class="card">🔊 Volume<input id="vol" type="range" min="0" max="4" step="0.1" value="1" aria-label="Volume"></div>
  <details class="card"><summary>Change microphone</summary><select id="mic" aria-label="Microphone"></select></details>
  <button id="off">⏻ Turn off app</button>
</main>
<script>
const $ = id => document.getElementById(id);
let ctx, stream, gain, timer, startedAt;

function stop(message) {
  clearInterval(timer);
  if (stream) stream.getTracks().forEach(t => t.stop());
  if (ctx) ctx.close();
  stream = ctx = gain = null;
  $('btn').textContent = 'Start';
  $('btn').classList.remove('on');
  $('level').style.width = '0';
  $('status').textContent = message || 'Stopped. Press Start to listen again.';
}

const open = id => navigator.mediaDevices.getUserMedia({ audio: {
  echoCancellation: false, noiseSuppression: false, autoGainControl: false,
  ...(id && { deviceId: { exact: id } })
}});

async function start(chosen) {
  stop('Starting…');
  try {
    ctx = new AudioContext({ latencyHint: 'interactive' });
    ctx.resume();
    stream = await open(chosen);
    const mics = (await navigator.mediaDevices.enumerateDevices()).filter(d => d.kind === 'audioinput');
    const phone = mics.find(m => /iphone/i.test(m.label));
    if (!chosen && phone && phone.deviceId !== stream.getAudioTracks()[0].getSettings().deviceId) {
      stream.getTracks().forEach(t => t.stop());
      stream = await open(phone.deviceId);
    }
    const track = stream.getAudioTracks()[0];
    $('mic').replaceChildren(...mics.map(m =>
      new Option(m.label || 'Microphone', m.deviceId, false, m.deviceId === track.getSettings().deviceId)));

    gain = ctx.createGain();
    gain.gain.value = Number($('vol').value);
    const meter = ctx.createAnalyser();
    const source = ctx.createMediaStreamSource(stream);
    source.connect(meter);
    source.connect(gain).connect(ctx.destination);

    const data = new Uint8Array(meter.fftSize);
    timer = setInterval(() => {
      meter.getByteTimeDomainData(data);
      const peak = Math.max(...data.map(v => Math.abs(v - 128)));
      $('level').style.width = Math.min(100, peak * 2) + '%';
    }, 100);

    startedAt = Date.now();
    $('btn').textContent = 'Stop';
    $('btn').classList.add('on');
    $('status').textContent = 'Listening with: ' + (track.label || 'microphone');
    navigator.wakeLock?.request('screen').catch(() => {});
  } catch (e) {
    stop(e.name === 'NotAllowedError' ? 'Please allow the microphone, then press Start.' : 'Problem: ' + e.message);
  }
}

$('btn').onclick = () => stream ? stop() : start();
$('mic').onchange = () => { if (stream) start($('mic').value); };
$('vol').oninput = () => { if (gain) gain.gain.value = Number($('vol').value); };

// Stop if headphones change, to avoid loud whistling.
navigator.mediaDevices?.addEventListener('devicechange', () => {
  if (stream && Date.now() - startedAt > 2000) stop('Headphones changed. Check them, then press Start.');
});

$('off').onclick = async () => {
  stop();
  try {
    const r = await fetch('/stop', { method: 'POST', headers: { 'X-Listener': '1' } });
    if (!r.ok) throw new Error();
    $('status').textContent = 'App is off. To use it again, close iSH fully and open Hearby.';
    $('btn').disabled = $('off').disabled = true;
    $('btn').style.opacity = $('off').style.opacity = 0.35;
  } catch {
    $('status').textContent = 'Could not turn off. Close iSH instead.';
  }
};
</script>
</body>
</html>
FILE_END
cat > "$APP/server.py" <<'FILE_END'
import http.server, os, signal, threading

APP = os.path.dirname(os.path.abspath(__file__))

class Handler(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        with open(os.path.join(APP, "index.html"), "rb") as f:
            page = f.read()
        self.send_response(200)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(page)

    def do_POST(self):
        # The custom header stops other websites from turning the app off.
        if self.path != "/stop" or self.headers.get("X-Listener") != "1":
            self.send_error(403)
            return
        self.send_response(200)
        self.end_headers()
        try:
            with open(os.path.join(APP, "keep.pid")) as f:
                os.kill(int(f.read()), signal.SIGTERM)
        except (OSError, ValueError):
            pass
        threading.Thread(target=self.server.shutdown).start()

    def log_message(self, *args):
        pass

http.server.ThreadingHTTPServer(("127.0.0.1", 8080), Handler).serve_forever()
FILE_END
cat > "$APP/start.sh" <<'FILE_END'
APP="$HOME/listener"
if grep -q server.py "/proc/$(cat "$APP/server.pid" 2>/dev/null)/cmdline" 2>/dev/null; then
    exit 0
fi
cat /dev/location >/dev/null 2>&1 &
echo $! > "$APP/keep.pid"
nohup python3 "$APP/server.py" >/dev/null 2>&1 &
echo $! > "$APP/server.pid"
echo "Hearby is ready: http://localhost:8080"
FILE_END
LINE='sh "$HOME/listener/start.sh"'
grep -qxF "$LINE" "$HOME/.profile" 2>/dev/null || printf '\n%s\n' "$LINE" >> "$HOME/.profile"
# Replace an older version if it is running.
[ -f "$APP/server.pid" ] && kill "$(cat "$APP/server.pid")" 2>/dev/null
[ -f "$APP/keep.pid" ] && kill "$(cat "$APP/keep.pid")" 2>/dev/null
rm -f "$APP/server.pid" "$APP/keep.pid"
sleep 1
sh "$APP/start.sh"
