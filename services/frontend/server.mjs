import http from 'node:http';
import {readFile} from 'node:fs/promises';
import {pathToFileURL} from 'node:url';
const files={'/':['index.html','text/html; charset=utf-8'],'/index.html':['index.html','text/html; charset=utf-8'],'/style.css':['style.css','text/css; charset=utf-8'],'/app.js':['app.js','text/javascript; charset=utf-8']};
export function createServer(){return http.createServer(async(req,res)=>{
  res.setHeader('X-Content-Type-Options','nosniff');
  res.setHeader('Content-Security-Policy',"default-src 'self'; img-src 'self'; script-src 'self'; style-src 'self' 'unsafe-inline'; connect-src 'self'; frame-ancestors 'none'; base-uri 'none'");
  if(req.method!=='GET'){res.writeHead(405);return res.end();}
  const path=req.url.split('?')[0];
  if(path==='/health'){res.setHeader('Content-Type','application/json');return res.end(JSON.stringify({status:'ok',service:'frontend'}));}
  // Local development only: in AWS the ALB routes these paths directly.
  const upstream=path==='/api/time'?process.env.TIME_URL:(['/api/profile','/api/profile/photo'].includes(path)?process.env.PROFILE_URL:null);
  try{
    if(upstream){const r=await fetch(upstream+path,{signal:AbortSignal.timeout(5000)});res.writeHead(r.status,{'Content-Type':r.headers.get('content-type')||'application/octet-stream','Cache-Control':'no-store'});return res.end(Buffer.from(await r.arrayBuffer()));}
    if(!files[path]){res.writeHead(404);return res.end('Not found');}
    const [name,type]=files[path];res.setHeader('Content-Type',type);res.setHeader('Cache-Control','no-cache');res.end(await readFile(new URL('./public/'+name,import.meta.url)));
  }catch(e){console.error(e.message);res.writeHead(502);res.end('Service unavailable');}
});}
if(process.argv[1]&&import.meta.url===pathToFileURL(process.argv[1]).href)createServer().listen(process.env.PORT||8080,'0.0.0.0',()=>console.log('Frontend service listening'));
