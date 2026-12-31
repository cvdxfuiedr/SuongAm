// lam-goc.mjs <ra.json> <file góc nguồn> <tên,tên,...>: đổi góc xem thành góc chụp có nhân vật đứng trước máy quay. Tên thêm "-dem" thì chụp giờ đêm
import fs from 'node:fs'; const [ra,ng,...ds]=process.argv.slice(2); const G=JSON.parse(fs.readFileSync(ng,'utf8'));for(const e of G)e.ten=e.ten.replace(' ',''); const kq=[];
for(const t of ds.join(',').split(',')){const dem=t.endsWith('-dem');const g=G.find(e=>e.ten==(dem?t.slice(0,-4):t));if(!g){console.log('thiếu',t);continue}const y=g.dat??g.mat[1]-6;const [x,,z]=g.mat;const dx=g.nhin[0]-x,dz=g.nhin[2]-z,l=Math.hypot(dx,dz);
kq.push({ten:t,mat:[x,y+8,z],nhin:[x+dx/l*100,y+8+(g.nghieng??Math.min(26,Math.max(-3,(g.nhin[1]-g.mat[1])*100/l*0.5))),z+dz/l*100],nguoi:[x+dx/l*15,y+0.1,z+dz/l*15],gio:dem?0.6:15.2})}
fs.writeFileSync(ra,JSON.stringify(kq));
