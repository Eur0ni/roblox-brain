// Aim bridge for first-person playtests: real OS mouse/keyboard input driven from a Studio playtest.
// Studio's server (HttpService, localhost allowed in Studio) POSTs plain-text command lines here; one persistent
// PowerShell process turns them into mouse_event / keybd_event (no 1 s PowerShell start per move).
//   node aim_bridge.js [port=8791] [minutes=8]
// Commands, one per line:  m <dx> <dy>   relative mouse move (sent in 4 px steps: bigger steps trip pointer accel)
//                          d / u         left button down / up        c   one left click
//                          kd <K> / ku <K>  key down / up (A-Z, 0-9, SPACE)   k <K>  a key press
// Safety: everything is released when the time runs out or the process ends.
const http = require('http');
const { spawn } = require('child_process');
const port = +(process.argv[2] || 8791);
const minutes = +(process.argv[3] || 8);

const ps = spawn('powershell', ['-NoProfile', '-NonInteractive', '-ExecutionPolicy', 'Bypass', '-File', __dirname + '/aim_input.ps1'], { stdio: ['pipe', 'inherit', 'inherit'] });
let count = 0;
const send = (line) => { ps.stdin.write(line + '\n'); };
function releaseAll() { ['u', 'ku W', 'ku A', 'ku S', 'ku D', 'ku SPACE'].forEach(send); }
const server = http.createServer((req, res) => {
  let body = '';
  req.on('data', (c) => { body += c; });
  req.on('end', () => {
    for (const line of body.split('\n')) {
      const t = line.trim();
      if (/^(m -?\d+ -?\d+|d|u|c|kd [A-Z0-9]+|ku [A-Z0-9]+|k [A-Z0-9]+)$/.test(t)) { send(t); count++; }
    }
    res.end('ok ' + count);
  });
});
server.listen(port, '127.0.0.1', () => console.log(`aim bridge on 127.0.0.1:${port} for ${minutes} min`));
const stop = () => { releaseAll(); send('q'); setTimeout(() => process.exit(0), 400); };
setTimeout(stop, minutes * 60000);
process.on('SIGINT', stop);
process.on('SIGTERM', stop);
