// Rode com:  node radio.js   e abra  http://localhost:8080/radio
const http = require('http'), net = require('net'), fs = require('fs'), path = require('path');
const HOST = 'websdr.ewi.utwente.nl', PORTA = 8901, LOCAL = 8090;

// este trecho roda dentro da página do WebSDR: deixa só espectrograma e chat
function limpar() {
  const manter = ['#audiostartbutton', 'form[name="usernameform"]', '#wfccontainer', '#chatboxspan']
    .map(s => document.querySelector(s)).filter(Boolean);
  if (!document.querySelector('#wfccontainer')) return;
  const podar = pai => [...pai.childNodes].forEach(no => {
    if (no.nodeType === 3) { no.textContent = ''; return; }
    if (no.nodeType !== 1 || manter.includes(no) || ['SCRIPT', 'STYLE'].includes(no.tagName)) return;
    if (manter.some(m => no.contains(m))) podar(no);
    else no.style.display = 'none';
  });
  podar(document.body);
  document.getElementById('tab-2')?.click();
  document.getElementById('wf-size-200')?.click();
}

const servidor = http.createServer((req, res) => {
  const rota = req.url.split('?')[0];
  if (rota === '/radio') {
    res.writeHead(200, {'content-type': 'text/html; charset=utf-8'});
    return fs.createReadStream(path.join(__dirname, 'radio.html')).pipe(res);
  }
  const headers = {...req.headers, host: `${HOST}:${PORTA}`, connection: 'close'};
  delete headers.referer;
  delete headers['accept-encoding'];
  const pedido = http.request({host: HOST, port: PORTA, path: req.url, method: req.method, headers,
    agent: false, insecureHTTPParser: true}, r => {
    if (rota !== '/') { res.writeHead(r.statusCode, r.headers); return r.pipe(res); }
    const partes = [];
    r.on('data', p => partes.push(p));
    r.on('end', () => {
      const html = Buffer.concat(partes).toString('latin1')
        .replace(/<script>\s*if \(top!=self\)[^<]*<\/script>/, '')
        .replace('</body>', () => `<script>addEventListener('load', ${limpar})</script></body>`);
      const h = {...r.headers};
      delete h['content-length'];
      delete h['transfer-encoding'];
      res.writeHead(r.statusCode, h);
      res.end(html, 'latin1');
    });
  });
  pedido.on('error', e => {
    console.log('Falha em', req.url, '->', e.code || '', e.message);
    if (res.headersSent) return res.destroy();
    res.writeHead(502, {'content-type': 'text/plain; charset=utf-8'});
    res.end('Não consegui falar com o WebSDR: ' + (e.code || e.message));
  });
  req.pipe(pedido);
});

// áudio e espectro chegam por WebSocket: repassa a conexão sem alterar
servidor.on('upgrade', (req, cliente, inicio) => {
  const remoto = net.connect(PORTA, HOST, () => {
    let topo = `${req.method} ${req.url} HTTP/1.1\r\n`;
    for (let i = 0; i < req.rawHeaders.length; i += 2) {
      const nome = req.rawHeaders[i], n = nome.toLowerCase();
      let valor = req.rawHeaders[i + 1];
      if (n === 'host') valor = `${HOST}:${PORTA}`;
      if (n === 'origin') valor = `http://${HOST}:${PORTA}`;
      topo += `${nome}: ${valor}\r\n`;
    }
    remoto.write(topo + '\r\n');
    remoto.write(inicio);
    remoto.pipe(cliente).pipe(remoto);
  });
  remoto.on('error', () => cliente.destroy());
  cliente.on('error', () => remoto.destroy());
});

servidor.listen(LOCAL, '127.0.0.1', () => console.log(`Rádio em http://localhost:${LOCAL}/radio`));
