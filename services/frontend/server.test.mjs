import {test} from 'node:test';
import assert from 'node:assert/strict';
import {createServer} from './server.mjs';
test('frontend serves the dashboard and health endpoint',async()=>{
  const server=createServer();await new Promise(r=>server.listen(0,'127.0.0.1',r));
  try{const base=`http://127.0.0.1:${server.address().port}`;const page=await fetch(base);assert.equal(page.status,200);assert.match(await page.text(),/World Time Studio/);assert.equal((await fetch(base+'/health')).status,200);assert.equal((await fetch(base+'/missing')).status,404);assert.equal((await fetch(base+'/style.css')).status,200);}
  finally{server.close();}
});
