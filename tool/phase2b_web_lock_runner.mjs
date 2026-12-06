// Local browser fixtures only. No HumRah API or authentication secrets are used.
import http from 'node:http';
import fs from 'node:fs/promises';
import path from 'node:path';
import {execFile} from 'node:child_process';
import {promisify} from 'node:util';
const directory=path.resolve('build/phase2b_probe');
const server=http.createServer(async(req,res)=>{
 const name=req.url.split('?')[0].split('#')[0];
 if(!['/harness.html','/probe.html','/lock_probe.js'].includes(name)){res.writeHead(404).end();return;}
 try{res.setHeader('Content-Type',name.endsWith('.js')?'text/javascript':'text/html');res.end(await fs.readFile(path.join(directory,name.slice(1))));}catch{res.writeHead(404).end();}
});
await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));
try{
 const url='http://127.0.0.1:'+server.address().port+'/harness.html';
 const result=await promisify(execFile)('C:/Program Files/Google/Chrome/Application/chrome.exe',[
 '--headless','--disable-gpu','--no-first-run','--no-default-browser-check',
 '--disable-popup-blocking','--disable-background-timer-throttling','--disable-renderer-backgrounding',
 '--user-data-dir='+path.join(directory,'chrome-profile'),
 '--virtual-time-budget=8000','--dump-dom',url],{timeout:45000,maxBuffer:1024*1024,windowsHide:true});
 await fs.writeFile(path.join(directory,'result.html'),result.stdout);
 const match=result.stdout.match(/\{"done":2[^<]+/);
 if(!match)throw Error('Browser probe did not finish; see result.html');
 const data=JSON.parse(match[0]);console.log(JSON.stringify(data));
 if(!data.success||data.maximum!==1||data.rotations!==1||data.active!==0)process.exitCode=1;
}catch(error){console.error(error.message);process.exitCode=1;}
finally{server.closeAllConnections();await new Promise(resolve=>server.close(resolve));}
