// goc-mon.mjs <ra.json> <tên:x:y:z:xa:cao[:gócđộ][:dem]> ...: góc chụp quanh một món lớn, có nhân vật
import fs from 'node:fs'; const [ra,...ds]=process.argv.slice(2); const cu=fs.existsSync(ra)?JSON.parse(fs.readFileSync(ra,'utf8')):[];
for(const d of ds){const [ten,x,y,z,xa,cao,g,dem]=d.split(':');const a=(+g||0)*Math.PI/180,X=+x+Math.cos(a)*xa,Z=+z+Math.sin(a)*xa,Y=+y;const dx=(x-X)/xa,dz=(z-Z)/xa;cu.push({ten,mat:[X,Y+8,Z],nhin:[+x,Y+ +cao,+z],nguoi:[X+dx*15,Y+0.1,Z+dz*15],gio:dem?0.6:15.2})}
fs.writeFileSync(ra,JSON.stringify(cu));
