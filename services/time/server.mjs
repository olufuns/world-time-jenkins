import http from 'node:http';
import { pathToFileURL } from 'node:url';
export const cities = [
  { city: 'New York', country: 'United States', zone: 'America/New_York', code: 'NYC', flag: '🇺🇸' },
  { city: 'London', country: 'United Kingdom', zone: 'Europe/London', code: 'LON', flag: '🇬🇧' },
  { city: 'Lagos', country: 'Nigeria', zone: 'Africa/Lagos', code: 'LOS', flag: '🇳🇬' },
  { city: 'Tokyo', country: 'Japan', zone: 'Asia/Tokyo', code: 'TYO', flag: '🇯🇵' }
];
export function getTimes(now = new Date()) {
  return { generatedAt: now.toISOString(), cities: cities.map(c => ({ ...c,
    time: new Intl.DateTimeFormat('en-GB', { timeZone: c.zone, hour: '2-digit', minute: '2-digit', second: '2-digit', hourCycle: 'h23' }).format(now),
    date: new Intl.DateTimeFormat('en-GB', { timeZone: c.zone, dateStyle: 'full' }).format(now),
    offset: new Intl.DateTimeFormat('en-GB', { timeZone: c.zone, timeZoneName: 'shortOffset' }).formatToParts(now).find(p => p.type === 'timeZoneName').value
  })) };
}
export function createServer() {
  return http.createServer((req,res) => {
    res.setHeader('Content-Type','application/json; charset=utf-8');
    res.setHeader('Cache-Control','no-store');
    if (req.method !== 'GET') { res.writeHead(405); return res.end(JSON.stringify({error:'Method not allowed'})); }
    const path = req.url.split('?')[0];
    if (path === '/health') return res.end(JSON.stringify({status:'ok', service:'time'}));
    if (path === '/api/time') return res.end(JSON.stringify(getTimes()));
    res.writeHead(404); res.end(JSON.stringify({error:'Not found'}));
  });
}
if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) createServer().listen(process.env.PORT || 8080, '0.0.0.0', () => console.log('Time service listening'));
