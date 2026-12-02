import http from 'node:http';
import {readFileSync,existsSync} from 'node:fs';
import {pathToFileURL} from 'node:url';
const base=new URL('./',import.meta.url);
const profile=JSON.parse(readFileSync(new URL('profile.json',base),'utf8'));
const photo=new URL('photo.jpg',base);
export function createServer() {
  return http.createServer((req,res)=>{
    res.setHeader('Cache-Control','no-store');
    const path=req.url.split('?')[0];
    if(req.method !== 'GET'){res.writeHead(405);return res.end();}
    if(path==='/api/profile/photo'){
      const hasPhoto=existsSync(photo);
      res.setHeader('Content-Type',hasPhoto?'image/jpeg':'image/svg+xml');
      return res.end(readFileSync(hasPhoto?photo:new URL('avatar.svg',base)));
    }
    res.setHeader('Content-Type','application/json; charset=utf-8');
    if(path==='/health')return res.end(JSON.stringify({status:'ok',service:'profile'}));
    if(path==='/api/profile')return res.end(JSON.stringify({...profile,photoUrl:'/api/profile/photo',isPlaceholder:!existsSync(photo)}));
    res.writeHead(404);res.end(JSON.stringify({error:'Not found'}));
  });
}
if(process.argv[1]&&import.meta.url===pathToFileURL(process.argv[1]).href)createServer().listen(process.env.PORT||8080,'0.0.0.0',()=>console.log('Profile service listening'));
