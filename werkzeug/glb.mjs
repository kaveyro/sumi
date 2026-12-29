import fs from 'fs';
export const qm=(a,b)=>[a[3]*b[0]+a[0]*b[3]+a[1]*b[2]-a[2]*b[1],a[3]*b[1]-a[0]*b[2]+a[1]*b[3]+a[2]*b[0],a[3]*b[2]+a[0]*b[1]-a[1]*b[0]+a[2]*b[3],a[3]*b[3]-a[0]*b[0]-a[1]*b[1]-a[2]*b[2]];
export const qi=a=>[-a[0],-a[1],-a[2],a[3]];
export const cross=(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]]; export const add=(a,b,s=1)=>a.map((x,i)=>x+b[i]*s); export const sub=(a,b)=>a.map((x,i)=>x-b[i]); export const dot=(a,b)=>a[0]*b[0]+a[1]*b[1]+a[2]*b[2]; export const len=a=>Math.sqrt(dot(a,a)); export const mul=(a,s)=>a.map(x=>x*s); export const norm=a=>mul(a,1/(len(a)||1));
export const qv=(q,v)=>{const u=[q[0],q[1],q[2]],t=mul(cross(u,v),2);return add(add(v,t,q[3]),cross(u,t))};
const slerp=(a,b,t)=>{let d=a.reduce((s,x,i)=>s+x*b[i],0);if(d<0){b=b.map(x=>-x);d=-d}const r=a.map((x,i)=>x+(b[i]-x)*t);const l=Math.hypot(...r);return r.map(x=>x/l)};
export function lade(f){const b=fs.readFileSync(f),n=b.readUInt32LE(12),g=JSON.parse(b.subarray(20,20+n).toString()),bin=b.subarray(28+n);
 const acc=i=>{const a=g.accessors[i],v=g.bufferViews[a.bufferView],c={SCALAR:1,VEC3:3,VEC4:4}[a.type],o=(v.byteOffset||0)+(a.byteOffset||0);const r=[];for(let k=0;k<a.count;k++){const e=[];for(let j=0;j<c;j++)e.push(bin.readFloatLE(o+(k*c+j)*4));r.push(e)}return r};
 const N=g.nodes,par={};N.forEach((x,i)=>(x.children||[]).forEach(c=>par[c]=i));const reihe=[];const geh=i=>{reihe.push(i);(N[i].children||[]).forEach(geh)};g.scenes[0].nodes.forEach(geh);const clips={};
 const clip=name=>{if(clips[name])return clips[name];const a=g.animations.find(x=>x.name===name);const sp={};let D=0;for(const c of a.channels){const s=a.samplers[c.sampler];const t=acc(s.input).map(x=>x[0]);D=Math.max(D,t.at(-1));(sp[c.target.node]??={})[c.target.path]=[t,acc(s.output)]}return clips[name]={sp,D}};
 const wert=([t,w],x,q)=>{if(x<=t[0])return w[0];if(x>=t.at(-1))return w.at(-1);let i=1;while(t[i]<x)i++;const u=(x-t[i-1])/(t[i]-t[i-1]);return q?slerp(w[i-1],w[i],u):w[i-1].map((y,k)=>y+(w[i][k]-y)*u)};
 // Gelenke in Weltlage, gedreht auf Blick nach -Z
 const lage=(name,t)=>{const c=clip(name),P={},Q={},o={};for(const i of reihe){const s=c.sp[i]||{},tr=s.translation?wert(s.translation,t):N[i].translation||[0,0,0],r=s.rotation?wert(s.rotation,t,true):N[i].rotation||[0,0,0,1],p=par[i];if(p===undefined){P[i]=tr;Q[i]=r}else{P[i]=add(P[p],qv(Q[p],tr));Q[i]=qm(Q[p],r)}const w=P[i];o[N[i].name]={p:[-w[0],w[1],-w[2]],q:qm([0,1,0,0],Q[i])}}return o};
 return {lage,dauer:n=>clip(n).D,namen:g.animations.map(a=>a.name)}}
export function klinge(L){const h=L.hand_r.p,z=norm(sub(L.index_01_r.p,L.pinky_01_r.p));const vor=norm(sub(L.middle_01_r.p,h));return{h,z,vor}}
