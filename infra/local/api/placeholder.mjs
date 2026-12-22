import { createServer } from 'node:http';
const port = Number(process.env.PORT ?? 3000);
const server = createServer((request, response) => {
  if (request.url === '/health' && request.method === 'GET') {
    response.writeHead(200, { 'content-type': 'application/json' });
    response.end(JSON.stringify({ status: 'ok', role: 'local-placeholder', productApiImplemented: false }));
    return;
  }
  response.writeHead(501, { 'content-type': 'application/json' });
  response.end(JSON.stringify({
    error: 'NOT_IMPLEMENTED',
    message: 'This is not the product API. V0-008 owns application API and authentication.'
  }));
});
server.listen(port, '0.0.0.0', () => {
  process.stdout.write('LLP_LOCAL_API_PLACEHOLDER_LISTENING:' + port + '\n');
});
