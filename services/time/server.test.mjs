import {test} from 'node:test';
import assert from 'node:assert/strict';
import {getTimes,createServer} from './server.mjs';
test('winter: four correct local times and midnight crossing', () => {
  assert.deepEqual(getTimes(new Date('2026-01-15T18:00:00Z')).cities.map(c=>c.time), ['13:00:00','18:00:00','19:00:00','03:00:00']);
  assert.match(getTimes(new Date('2026-01-15T18:00:00Z')).cities[3].date, /16 January/);
});
test('summer: DST in New York and London only', () => {
  assert.deepEqual(getTimes(new Date('2026-07-15T12:00:00Z')).cities.map(c=>c.time), ['08:00:00','13:00:00','13:00:00','21:00:00']);
});
test('API contract', async () => {
  const server=createServer(); await new Promise(r=>server.listen(0,'127.0.0.1',r));
  try { const base=`http://127.0.0.1:${server.address().port}`;
    assert.equal((await (await fetch(base+'/health')).json()).status,'ok');
    assert.equal((await (await fetch(base+'/api/time')).json()).cities.length,4);
    assert.equal((await fetch(base+'/missing')).status,404);
    assert.equal((await fetch(base+'/api/time',{method:'POST'})).status,405);
  } finally {server.close();}
});
