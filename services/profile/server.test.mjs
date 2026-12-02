import {test} from 'node:test';
import assert from 'node:assert/strict';
import {createServer} from './server.mjs';
test('profile and photo endpoints',async()=>{
  const server=createServer();await new Promise(r=>server.listen(0,'127.0.0.1',r));
  try{const base=`http://127.0.0.1:${server.address().port}`;
    const profile=await(await fetch(base+'/api/profile')).json();
    assert.ok(profile.name);assert.equal(profile.photoUrl,'/api/profile/photo');
    const photo=await fetch(base+profile.photoUrl);assert.equal(photo.status,200);assert.match(photo.headers.get('content-type'),/^image\//);assert.ok((await photo.arrayBuffer()).byteLength>0);
    assert.equal((await fetch(base+'/health')).status,200);
  }finally{server.close();}
});
