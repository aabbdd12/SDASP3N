/* DASP 3.10: the button "Save as" of the 3-D figures (PNG, SVG, PDF, EPS, EMF). The command _dasp_3d copies this
   script into the page. This file holds no Mata code; its extension is .mata because net install installs only
   the types of files of Stata.
   The figure is drawn again from its data, as it is turned on the screen, in a list of shapes (polygons, lines,
   texts; in points); each format is a way to write that list. No Internet, no other program. */
var SV=(function(){
"use strict";
var INK='#222222',FAM='Arial,Helvetica,sans-serif',cx=document.createElement('canvas').getContext('2d');

/* ---- texts: superscripts and Greek letters are separate runs */
var SUP={'\u2070':'0','\u00b9':'1','\u00b2':'2','\u00b3':'3','\u2074':'4','\u2075':'5','\u2076':'6','\u2077':'7','\u2078':'8','\u2079':'9','\u207b':'\u2212'};
var GR='\u03b1\u03b2\u03b3\u03b4\u03b5\u03b6\u03b7\u03b8\u03b9\u03ba\u03bb\u03bc\u03bd\u03be\u03bf\u03c0\u03c1\u03c3\u03c4\u03c5\u03c6\u03c7\u03c8\u03c9\u0393\u0394\u0398\u039b\u039e\u03a0\u03a3\u03a6\u03a8\u03a9\u2264\u2265';
var GS='abgdezhqiklmnxoprstufcywGDQLXPSFYW\u00a3\u00b3';
function runs(t){var r=[],i,c,k,u;for(i=0;i<t.length;i++){c=t[i];k=0;if(SUP[c]){c=SUP[c];k=1;}u=GR.indexOf(c)>=0;
 if(r.length&&r[r.length-1].up==k&&r[r.length-1].gr==u)r[r.length-1].t+=c;else r.push({t:c,up:k,gr:u});}return r;}
function w1(t,z,b){cx.font=(b?'bold ':'')+'100px '+FAM;return cx.measureText(t).width*z/100;}
function width(t,z,b){return runs(t).reduce(function(a,r){return a+w1(r.t,r.up?z*0.7:z,b);},0);}
function plain(t){return String(t||'').replace(/<br\s*\/?>/gi,'\n').replace(/<[^>]*>/g,'').replace(/&lt;/g,'<').replace(/&gt;/g,'>').replace(/&amp;/g,'&');}

/* ---- numbers */
function nice(lo,hi,n){var s=(hi-lo)/n,p=Math.pow(10,Math.floor(Math.log10(s))),f=s/p;f=f<1.5?1:f<3?2:f<7?5:10;return f*p;}
function ticks(lo,hi,n){if(!(hi>lo))return [lo];var s=nice(lo,hi,n),a=[],i,i0=Math.ceil(lo/s-1e-9);for(i=i0;i*s<=hi+1e-9*s;i++)a.push(i*s);return a;}
function labels(v){var m=Math.max.apply(null,v.map(Math.abs)),s=v.length>1?Math.abs(v[1]-v[0]):m,e=0,d;
 if(m>0&&(m>=1e7||m<1e-3)){e=Math.floor(Math.log10(m)+1e-9);s=s/Math.pow(10,e);}
 for(d=0;d<8;d++){var q=s*Math.pow(10,d);if(Math.abs(q-Math.round(q))<1e-6)break;}
 return v.map(function(x){var y=e?x/Math.pow(10,e):x;if(Math.abs(y)<1e-9*Math.max(1,s))return '0';
  var t=(y<0?'\u2212':'')+Math.abs(y).toFixed(d);
  if(e)t+='\u00d710'+String(e).split('').map(function(c){return c=='-'?'\u207b':['\u2070','\u00b9','\u00b2','\u00b3','\u2074','\u2075','\u2076','\u2077','\u2078','\u2079'][+c];}).join('');
  return t;});}

/* ---- colours */
function rgb(c){var m;if(Array.isArray(c))return c;if(c[0]=='#'){if(c.length==4)c='#'+c[1]+c[1]+c[2]+c[2]+c[3]+c[3];return [1,3,5].map(function(i){return parseInt(c.substr(i,2),16);});}
 if((m=c.match(/rgba?\(([^)]*)\)/)))return m[1].split(',').slice(0,3).map(Number);
 cx.fillStyle=c;return rgb(cx.fillStyle);}
function hex(a){return '#'+a.map(function(v){v=Math.max(0,Math.min(255,Math.round(v)));return (v<16?'0':'')+v.toString(16);}).join('');}
function scale(cs,rev){var s=cs.map(function(p){return [+p[0],rgb(p[1])];});
 return function(t){t=Math.max(0,Math.min(1,t));if(rev)t=1-t;for(var i=1;i<s.length-1&&t>s[i][0];i++);
  var a=s[i-1],b=s[i],f=b[0]>a[0]?(t-a[0])/(b[0]-a[0]):0;return a[1].map(function(v,j){return v+f*(b[1][j]-v);});};}

/* ---- the list of shapes: p (polygon, filled), l (line), t (text: x, y = the middle of its height) */
function List(){this.a=[];}
List.prototype.p=function(p,f,side){/* a little larger than the shape (0.3 point): no white thread between two neighbours. side: the
 edges to move (all of them without it); in 3-D, those on the side of the cells that are drawn after */
 var n=p.length,A=0,i,q=[],e=[],D=0.3;for(i=0;i<n;i++)A+=p[i][0]*p[(i+1)%n][1]-p[(i+1)%n][0]*p[i][1];
 for(i=0;i<n;i++){var a=p[i],b=p[(i+1)%n],x=b[1]-a[1],y=a[0]-b[0],r=Math.sqrt(x*x+y*y),g=A<0?-1:1;e.push(r<1e-6?null:{x:g*x/r,y:g*y/r,d:side&&!side[i]?0:D});}
 for(i=0;i<n;i++){var u=e[(i+n-1)%n],v=e[i],t;if(!u)u=v;if(!v)v=u;if(!u){q.push(p[i]);continue;}
  t=u.x*v.y-u.y*v.x;if(Math.abs(t)>0.35)q.push([p[i][0]+(u.d*v.y-v.d*u.y)/t,p[i][1]+(v.d*u.x-u.d*v.x)/t]);
  else{t=Math.max(u.d,v.d)/2;q.push([p[i][0]+t*(u.x+v.x),p[i][1]+t*(u.y+v.y)]);}}
 this.a.push({k:'p',p:q,f:f});};
List.prototype.l=function(p,s,w){this.a.push({k:'l',p:p,s:s,w:w});};
List.prototype.t=function(x,y,t,z,o){o=o||{};if(t==='')return;this.a.push({k:'t',x:x,y:y,t:t,z:z,b:!!o.b,a:o.a||'m',r:o.r||0,w:width(t,z,o.b)});};
List.prototype.box=function(){var b=[1e9,1e9,-1e9,-1e9];function q(x,y){b[0]=Math.min(b[0],x);b[1]=Math.min(b[1],y);b[2]=Math.max(b[2],x);b[3]=Math.max(b[3],y);}
 this.a.forEach(function(s){if(s.k!='t'){s.p.forEach(function(v){q(v[0],v[1]);});return;}
  var r=s.r*Math.PI/180,c=Math.cos(r),n=-Math.sin(r),x0=s.a=='m'?-s.w/2:s.a=='e'?-s.w:0;
  [[x0,-0.5*s.z],[x0+s.w,-0.5*s.z],[x0,0.5*s.z],[x0+s.w,0.5*s.z]].forEach(function(v){q(s.x+c*v[0]-n*v[1],s.y+n*v[0]+c*v[1]);});});
 return b;};
List.prototype.close=function(m){var b=this.box(),dx=m-b[0],dy=m-b[1];
 this.a.forEach(function(s){if(s.k=='t'){s.x+=dx;s.y+=dy;}else s.p=s.p.map(function(v){return [v[0]+dx,v[1]+dy];});});
 this.W=b[2]-b[0]+2*m;this.H=b[3]-b[1]+2*m;return this;};
function title(L,t,x,y,wmax){/* several lines when it is long; y = the bottom of the block */
 var z=12,out=[];plain(t).split('\n').forEach(function(s){var c='';s.split(/\s+/).forEach(function(w){var n=c?c+' '+w:w;if(c&&width(n,z,true)>wmax){out.push(c);c=w;}else c=n;});if(c)out.push(c);});
 out.forEach(function(s,i){L.t(x,y-(out.length-1-i)*z*1.25-z/2,s,z,{b:true});});}
function bar(L,x,y,h,lo,hi,f,name){/* the scale of colours */
 var n=64,i,w=11,v=ticks(lo,hi,h>120?5:3),s=labels(v);
 for(i=n-1;i>=0;i--)L.a.push({k:'p',p:[[x,y+h],[x+w,y+h],[x+w,y+h*(1-(i+1)/n)],[x,y+h*(1-(i+1)/n)]],f:hex(f(lo+(hi-lo)*(i+0.5)/n))});/* each one covers the one above it: no thread */
 L.l([[x,y],[x+w,y],[x+w,y+h],[x,y+h],[x,y]],'#444444',0.5);
 v.forEach(function(u,i){var q=y+h*(1-(u-lo)/((hi-lo)||1));L.l([[x+w,q],[x+w+3,q]],'#444444',0.5);L.t(x+w+5,q,s[i],8.5,{a:'s'});});
 L.t(x,y-10,name,9,{a:'s'});}

/* ---- the part of a polygon [[x,y,z]...] where z is on one side of a level */
function clip(p,c,up){var o=[],i,a,b,ia,ib,f;for(i=0;i<p.length;i++){a=p[i];b=p[(i+1)%p.length];ia=up?a[2]>=c:a[2]<=c;ib=up?b[2]>=c:b[2]<=c;
 if(ia)o.push(a);if(ia!=ib&&a[2]!=b[2]){f=(c-a[2])/(b[2]-a[2]);o.push([a[0]+f*(b[0]-a[0]),a[1]+f*(b[1]-a[1]),c]);}}return o;}
/* the line of a level in a triangle; side: the limit of z<c (-1) or of z>c (1) */
function seg(t,c,side){var o=[],i,a,b,ia,ib,f;for(i=0;i<3;i++){a=t[i];b=t[(i+1)%3];ia=side<0?a[2]<c:a[2]>c;ib=side<0?b[2]<c:b[2]>c;
 if(ia!=ib){f=(c-a[2])/(b[2]-a[2]);o.push([a[0]+f*(b[0]-a[0]),a[1]+f*(b[1]-a[1]),c]);}}return o.length==2?o:null;}

/* ---- the 3-D view */
function fig3(){
 var g=document.getElementById('g3'),S=g._fullLayout.scene._scene,G=S.glplot,C=G.cameraParams,V=C.view,P=C.projection,M=C.model,ds=S.dataScale,B=G.bounds;
 var fd=g._fullData,wire=fd.slice(N,2*N).some(function(t){return t.visible===true;}),on=[],k;
 for(k=0;k<N;k++)if(fd[wire?N+k:k].visible===true)on.push(k);
 function wd(a){return [M[0]*a[0]+M[12],M[5]*a[1]+M[13],M[10]*a[2]+M[14]];}
 function pr(a){var w=wd(a),v=[0,1,2,3].map(function(i){return V[i]*w[0]+V[4+i]*w[1]+V[8+i]*w[2]+V[12+i];}),
  q=[0,1,2,3].map(function(i){return P[i]*v[0]+P[4+i]*v[1]+P[8+i]*v[2]+P[12+i]*v[3];});return [q[0]/q[3]*P[5]/P[0],-q[1]/q[3]];}
 var E=[0,1,2].map(function(i){return -(V[4*i]*V[12]+V[4*i+1]*V[13]+V[4*i+2]*V[14]);});
 var cor=[],i,j;for(i=0;i<8;i++)cor.push(pr([B[i&1][0],B[(i>>1)&1][1],B[(i>>2)&1][2]]));
 var xs=cor.map(function(v){return v[0];}),ys=cor.map(function(v){return v[1];}),
  K=Math.min(345/(Math.max.apply(null,xs)-Math.min.apply(null,xs)),320/(Math.max.apply(null,ys)-Math.min.apply(null,ys)));
 function q2(a){var v=pr(a);return [K*v[0],K*v[1]];}
 var L=new List(),lo=wd(B[0]),hi=wd(B[1]),cen=q2([0,1,2].map(function(i){return (B[0][i]+B[1][i])/2;}));
 /* the three walls behind the surface, with their grid */
 var tk=[0,1,2].map(function(i){return G.axes.ticks[i].map(function(t){return t.x;}).filter(function(x){return x>=B[0][i]-1e-9&&x<=B[1][i]+1e-9;});});
 var front={};
 [0,1,2].forEach(function(a){[0,1].forEach(function(s){var at=s?hi[a]:lo[a],fr=s?E[a]>at:E[a]<at;front[a+'_'+s]=fr;if(fr)return;
  var u=(a+1)%3,w=(a+2)%3;[[u,w],[w,u]].forEach(function(o){tk[o[0]].forEach(function(t){var p=[0,0,0],r;p[a]=B[s][a];p[o[0]]=t;p[o[1]]=B[0][o[1]];r=p.slice();r[o[1]]=B[1][o[1]];L.l([q2(p),q2(r)],'#D3DCE6',0.5);});});
  var f=[[0,0],[1,0],[1,1],[0,1],[0,0]].map(function(c){var p=[0,0,0];p[a]=B[s][a];p[u]=B[c[0]][u];p[w]=B[c[1]][w];return q2(p);});L.l(f,'#B9C4D0',0.6);});});
 /* the axes: each on an edge of the outline of the box */
 [0,1,2].forEach(function(a){var u=(a+1)%3,w=(a+2)%3,best=null;
  [[0,0],[0,1],[1,0],[1,1]].forEach(function(c){if(front[u+'_'+c[0]]==front[w+'_'+c[1]])return;
   var p=[0,0,0],r;p[u]=B[c[0]][u];p[w]=B[c[1]][w];p[a]=B[0][a];r=p.slice();r[a]=B[1][a];var A=q2(p),Z2=q2(r),sc=a<2?(A[1]+Z2[1])/2:-(A[0]+Z2[0])/2;
   if(!best||sc>best.s)best={s:sc,p:p,A:A,Z:Z2};});
  if(!best)return;var d=[best.Z[0]-best.A[0],best.Z[1]-best.A[1]],len=Math.sqrt(d[0]*d[0]+d[1]*d[1]);if(len<25)return;
  var mid=[(best.A[0]+best.Z[0])/2,(best.A[1]+best.Z[1])/2],n=[-d[1]/len,d[0]/len];if(n[0]*(mid[0]-cen[0])+n[1]*(mid[1]-cen[1])<0)n=[-n[0],-n[1]];
  L.l([best.A,best.Z],'#7A8794',0.7);
  var tx=labels(tk[a].map(function(t){return t/ds[a];})),ext=0;
  tk[a].forEach(function(t,i){var p=best.p.slice();p[a]=t;var v=q2(p),wt=width(tx[i],8.5),e=Math.abs(n[0])*wt/2+Math.abs(n[1])*4.25;ext=Math.max(ext,2*e);
   L.l([v,[v[0]+3*n[0],v[1]+3*n[1]]],'#7A8794',0.6);L.t(v[0]+n[0]*(5+e),v[1]+n[1]*(5+e),tx[i],8.5);});
  var r=-Math.atan2(d[1],d[0])*180/Math.PI;if(a<2){while(r>90)r-=180;while(r<=-90)r+=180;}else{while(r<0)r+=180;while(r>=180)r-=180;}
  var D=5+ext+10;L.t(mid[0]+n[0]*D,mid[1]+n[1]*D,plain([XT,YT,ZT][a]),9.5,{r:r});});
 /* the surfaces, from the farthest cell to the nearest */
 var ct=g._fullData[2*N].visible===true&&!wire,cv=ct?+g._fullData[2*N].z[0][0]:0;
 function far(w){return Math.round(1e6*(Math.abs(w[0]-E[0])+Math.abs(w[1]-E[1])));}/* whole numbers: two cells at the same distance are equal */
 function at(x,y,z){return q2([x*ds[0],y*ds[1],z*ds[2]]);}
 if(wire)on.forEach(function(k){var T=Z[k],c=hex(rgb(WC[k%WC.length]));function run(a){var p=[];a.concat([null]).forEach(function(v){if(v)p.push(v);else{if(p.length>1)L.l(p,c,0.6);p=[];}});}
  for(i=0;i<X.length;i++)run(Y.map(function(y,j){return T[j][i]===null?null:at(X[i],y,T[j][i]);}));
  for(j=0;j<Y.length;j++)run(X.map(function(x,i){return T[j][i]===null?null:at(x,Y[j],T[j][i]);}));});
 else{
  var nx=X.length-1,ny=Y.length-1,Q=[],m;
  on.forEach(function(k){var t=fd[k],f=scale(t.colorscale,t.reversescale),c0=t.cmin,c1=t.cmax,mesh=t.contours.x.show,T=Z[k];m=Math.max(1,Math.round((mesh?50:90/Math.sqrt(on.length))/Math.max(nx,ny)));
   for(i=0;i<nx;i++)for(j=0;j<ny;j++){var z=[T[j][i],T[j][i+1],T[j+1][i+1],T[j+1][i]];if(z.some(function(v){return v===null;}))continue;
    for(var a=0;a<m;a++)for(var b=0;b<m;b++){
     var q=[[a,b],[a+1,b],[a+1,b+1],[a,b+1]].map(function(o){var s=o[0]/m,r=o[1]/m;
      return [X[i]+s*(X[i+1]-X[i]),Y[j]+r*(Y[j+1]-Y[j]),z[0]*(1-s)*(1-r)+z[1]*s*(1-r)+z[2]*s*r+z[3]*(1-s)*r];});
     var zm=(q[0][2]+q[1][2]+q[2][2]+q[3][2])/4,w=wd([(q[0][0]+q[2][0])/2*ds[0],(q[0][1]+q[2][1])/2*ds[1],zm*ds[2]]);
     Q.push({d:far(w),e:Math.round(1e5*Math.abs(w[2]-E[2])),k:k,s:[E[1]<w[1],E[0]>w[0],E[1]>w[1],E[0]<w[0]],q:q,f:hex(f(c1>c0?(zm-c0)/(c1-c0):0.5)),
      n:mesh?[b==0,a==m-1,b==m-1,a==0]:null});}}});
  if(ct)for(i=0;i<nx;i++)for(j=0;j<ny;j++){if(i&&j&&i<nx-1&&j<ny-1)continue;
   var o=[[X[i],Y[j]],[X[i+1],Y[j]],[X[i+1],Y[j+1]],[X[i],Y[j+1]]],w=wd([(X[i]+X[i+1])/2*ds[0],(Y[j]+Y[j+1])/2*ds[1],cv*ds[2]]);
   Q.push({d:far(w)-1,e:Math.round(1e5*Math.abs(w[2]-E[2])),k:N,o:[j==0&&[o[0],o[1]],i==nx-1&&[o[1],o[2]],j==ny-1&&[o[2],o[3]],i==0&&[o[3],o[0]]]});}
  Q.sort(function(a,b){return b.d-a.d||b.e-a.e||a.k-b.k;});
  /* two surfaces less than a point apart in a cell, as seen: only the one nearest to the eye is drawn */
  Q.forEach(function(s){if(s.q)s.p=s.q.map(function(v){return at(v[0],v[1],v[2]);});});
  Q=Q.filter(function(s,i){if(s.o)return true;for(var h=i+1;h<Q.length&&Q[h].d==s.d;h++){var r=Q[h];
   if(r.q&&r.q[0][0]==s.q[0][0]&&r.q[0][1]==s.q[0][1]&&r.p.every(function(v,c){return Math.abs(v[0]-s.p[c][0])+Math.abs(v[1]-s.p[c][1])<0.8;}))return false;}return true;});
  Q.forEach(function(s){
   if(s.o){s.o.forEach(function(e){if(e)L.l(e.map(function(v){return at(v[0],v[1],cv);}),'#6B6B6B',0.8);});return;}
   var p=s.p;L.p(p,s.f,s.s);
   if(s.n)s.n.forEach(function(y,i){if(y)L.l([p[i],p[(i+1)%4]],'#3A3A3A',0.3);});
   if(ct)[[0,1,2],[0,2,3]].forEach(function(h){var t=h.map(function(i){return s.q[i];}),eq=t.some(function(v){return v[2]==cv;});
    (eq?[-1,1]:[-1]).forEach(function(sd){var r=seg(t,cv,sd);if(r)L.l(r.map(function(v){return at(v[0],v[1],v[2]);}),'#000000',1.2);});});});}
 /* the scales of colours, or the names of the wire-frames */
 var b=L.box(),x=b[2]+20,y=b[1],h=b[3]-b[1];
 if(wire){if(N>1)on.forEach(function(k,i){var v=y+h/2+(i-(on.length-1)/2)*15;L.l([[x,v],[x+18,v]],hex(rgb(WC[k%WC.length])),1.2);L.t(x+23,v,plain(NM[k]),9,{a:'s'});});}
 else{var sh=on.filter(function(k){return fd[k].showscale;}),one=h/Math.max(1,sh.length),bh=Math.min(170,one-34);
  sh.forEach(function(k,i){var t=fd[k],f=scale(t.colorscale,t.reversescale);bar(L,x,y+i*one+(one-bh)/2+8,bh,t.cmin,t.cmax,function(v){return f(t.cmax>t.cmin?(v-t.cmin)/(t.cmax-t.cmin):0.5);},plain(NM[k]));});}
 b=L.box();title(L,TT,(b[0]+b[2])/2,b[1]-8,Math.max(300,b[2]-b[0]));
 return L.close(5);}

/* ---- the 2-D maps */
function fig2(){
 var L=new List(),n=N,cols=n>1?2:1,w=n>1?180:330,h=n>1?150:250,x0=0,y0=0,rowh=0;
 for(var k=0;k<n;k++){
  var el=document.getElementById('m'+k),t=el._fullData[0],src=el.data[0].contours,T=Z[k],r=zr(T),lev=[],i,j,cut=el.data[1].visible===true,c=cut?+el.data[1].contours.start:0,A=new List();
  if(src&&src.start!==undefined)for(i=0;i<=Math.round((src.end-src.start)/src.size);i++)lev.push(src.start+i*src.size);
  else lev=ticks(r[0],r[1],12).filter(function(v){return v>r[0]&&v<r[1];});
  var heat=src&&src.coloring=='heatmap',f=scale(t.colorscale,t.reversescale),st=lev.length>1?lev[1]-lev[0]:(r[1]-r[0])||1,cs,col,lo,hi;
  if(heat){cs=[];for(i=0;i<lev.length-1;i++)for(j=0;j<4;j++)cs.push(lev[i]+j*st/4);cs.push(lev[lev.length-1]);lo=r[0];hi=r[1];col=function(v){return f((v-t.zmin)/((t.zmax-t.zmin)||1));};}
  else{cs=lev;lo=lev[0]-st/2;hi=lev[lev.length-1]+st/2;col=function(v){var b=0;while(b<lev.length&&v>lev[b])b++;return f(b/lev.length);};}
  var ed=[-Infinity].concat(cs,[Infinity]),nx=X.length-1,ny=Y.length-1;
  var mx=function(x){return w*(x-X[0])/(X[nx]-X[0]);},my=function(y){return h*(1-(y-Y[0])/(Y[ny]-Y[0]));};
  var fill=function(b){var a=ed[b],e=ed[b+1],v=b==0?e-st/8:b==ed.length-2?a+st/8:(a+e)/2;return hex(col(Math.max(heat?r[0]:-Infinity,Math.min(heat?r[1]:Infinity,v))));};
  var band=function(v){var b=0;while(b<cs.length&&v>cs[b])b++;return b;},lines=[],cl=[];
  for(j=0;j<ny;j++){var i0=-1,b0=-1;
   var flush=function(i1){if(i0>=0)A.p([[mx(X[i0]),my(Y[j])],[mx(X[i1]),my(Y[j])],[mx(X[i1]),my(Y[j+1])],[mx(X[i0]),my(Y[j+1])]],fill(b0));i0=-1;};
   for(i=0;i<nx;i++){var z=[T[j][i],T[j][i+1],T[j+1][i+1],T[j+1][i]];if(z.some(function(v){return v===null;})){flush(i);continue;}
    var p=[[X[i],Y[j],z[0]],[X[i+1],Y[j],z[1]],[X[i+1],Y[j+1],z[2]],[X[i],Y[j+1],z[3]]],z0=Math.min.apply(null,z),z1=Math.max.apply(null,z),ba=band(z0),bb=band(z1);
    if(ba==bb){if(i0>=0&&b0!=ba)flush(i);if(i0<0){i0=i;b0=ba;}}
    else{flush(i);[[0,1,2],[0,2,3]].forEach(function(o){var q=o.map(function(u){return p[u];}),zz=q.map(function(v){return v[2];}),ka=band(Math.min.apply(null,zz)),kb=band(Math.max.apply(null,zz));
      for(var b=ka;b<=kb;b++){var s=q;if(b>0)s=clip(s,cs[b-1],true);if(b<cs.length)s=clip(s,cs[b],false);if(s.length>2)A.p(s.map(function(v){return [mx(v[0]),my(v[1])];}),fill(b));}
      lev.forEach(function(u){var s=seg(q,u,-1);if(s)lines.push([s,hex(col(u).map(function(v){return v*0.65;}))]);});});}
    if(cut)[[0,1,2],[0,2,3]].forEach(function(o){var q=o.map(function(u){return p[u];});(q.some(function(v){return v[2]==c;})?[-1,1]:[-1]).forEach(function(sd){var s=seg(q,c,sd);if(s)cl.push(s);});});}
   flush(nx);}
  lines.forEach(function(s){A.l(s[0].map(function(v){return [mx(v[0]),my(v[1])];}),s[1],0.4);});
  cl.forEach(function(s){A.l(s.map(function(v){return [mx(v[0]),my(v[1])];}),'#000000',1.4);});
  A.l([[0,0],[w,0],[w,h],[0,h],[0,0]],'#444444',0.7);
  var vx=ticks(X[0],X[nx],n>1?4:6),vy=ticks(Y[0],Y[ny],n>1?4:6),sx=labels(vx),sy=labels(vy),wy=0;
  vx.forEach(function(v,i){A.l([[mx(v),h],[mx(v),h+3]],'#444444',0.6);A.t(mx(v),h+10,sx[i],8.5);});
  vy.forEach(function(v,i){A.l([[0,my(v)],[-3,my(v)]],'#444444',0.6);A.t(-5,my(v),sy[i],8.5,{a:'e'});wy=Math.max(wy,width(sy[i],8.5));});
  A.t(w/2,h+24,plain(XT),9.5);A.t(-13-wy,h/2,plain(YT),9.5,{r:90});
  bar(A,w+14,h*0.15+6,h*0.75,lo,hi,col,n>1?'':plain(NM[k]));
  if(n>1)title(A,NM[k],w/2,-6,w+40);
  A.close(0);if(k%cols==0&&k){x0=0;y0+=rowh+18;rowh=0;}
  A.a.forEach(function(s){if(s.k=='t'){s.x+=x0;s.y+=y0;}else s.p=s.p.map(function(v){return [v[0]+x0,v[1]+y0];});L.a.push(s);});
  x0+=A.W+20;rowh=Math.max(rowh,A.H);}
 var b=L.box();title(L,TT,(b[0]+b[2])/2,b[1]-8,Math.max(300,b[2]-b[0]));
 return L.close(5);}

/* ---- the formats: text */
function n2(v){return String(Math.round(v*100)/100);}
function esc(t){return t.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;');}
function svg(L){var o=['<?xml version="1.0" encoding="UTF-8"?>','<svg xmlns="http://www.w3.org/2000/svg" width="'+n2(L.W)+'pt" height="'+n2(L.H)+'pt" viewBox="0 0 '+n2(L.W)+' '+n2(L.H)+'">',
  '<title>'+esc(plain(TT)||'DASP')+'</title>','<g fill="none" stroke-linejoin="round" stroke-linecap="round" font-family="'+FAM+'">'];
 L.a.forEach(function(s){
  if(s.k=='p')o.push('<path d="M'+s.p.map(function(v){return n2(v[0])+' '+n2(v[1]);}).join('L')+'Z" fill="'+s.f+'"/>');
  else if(s.k=='l')o.push('<path d="M'+s.p.map(function(v){return n2(v[0])+' '+n2(v[1]);}).join('L')+'" stroke="'+s.s+'" stroke-width="'+s.w+'"/>');
  else{var d=0;o.push('<text transform="translate('+n2(s.x)+' '+n2(s.y)+')'+(s.r?' rotate('+n2(-s.r)+')':'')+'" y="'+n2(0.35*s.z)+'" font-size="'+s.z+'"'+(s.b?' font-weight="bold"':'')+' fill="'+INK+'" text-anchor="'+(s.a=='m'?'middle':s.a=='e'?'end':'start')+'">'+
   runs(s.t).map(function(r){var y=r.up?-0.38*s.z:0,e='<tspan'+(y!=d?' dy="'+n2(y-d)+'"':'')+(r.up?' font-size="'+n2(0.7*s.z)+'"':'')+'>'+esc(r.t)+'</tspan>';d=y;return e;}).join('')+'</text>');}});
 o.push('</g></svg>');return o.join('\n');}
/* a text placed by its runs: where each one starts, on its base line */
function place(s){var r=s.r*Math.PI/180,c=Math.cos(r),n=Math.sin(r),x=s.a=='m'?-s.w/2:s.a=='e'?-s.w:0;
 return runs(s.t).map(function(u){var z=u.up?0.7*s.z:s.z,y=0.35*s.z-(u.up?0.38*s.z:0),o={t:u.t,gr:u.gr,z:z,x:s.x+c*x+n*y,y:s.y-n*x+c*y};x+=w1(u.t,z,s.b);return o;});}
function code(u,ps){/* the bytes of a run in Latin letters or in the font Symbol */
 return u.t.split('').map(function(c){var i,v;if(u.gr){i=GR.indexOf(c);v=GS.charCodeAt(i);}
  else{v=c.charCodeAt(0);if(c=='\u2212')v=ps?45:150;else if(c=='-'&&ps)v=173;else if(c=='\u2019'||c=='\u2018')v=39;else if(c=='\u2013'||c=='\u2014')v=ps?173:150;else if(v>255)v=63;}
  return v==40||v==41||v==92?'\\'+String.fromCharCode(v):v<32||v>126?'\\'+('00'+v.toString(8)).slice(-3):String.fromCharCode(v);}).join('');}
function col3(c){return rgb(c).map(function(v){return String(Math.round(v/2.55)/100);}).join(' ');}
function ops(L,ps){/* the drawing in the operators of PDF, or in their short names defined in the EPS file */
 var o=[],H=L.H,f='',s='',w='';
 function path(p){return p.map(function(v,i){return n2(v[0])+' '+n2(H-v[1])+(i?' l':' m');}).join(' ');}
 L.a.forEach(function(a){var c;
  if(a.k=='p'){c=col3(a.f);o.push((c!=f?c+' rg ':'')+path(a.p)+' f');f=c;}
  else if(a.k=='l'){c=col3(a.s);o.push((c!=s?c+' RG ':'')+(a.w!=w?a.w+' w ':'')+path(a.p)+' S');s=c;w=a.w;}
  else{c=col3(INK);if(c!=f)o.push(c+' rg');f=c;place(a).forEach(function(u){var r=a.r*Math.PI/180,k=n2(Math.cos(r)),n=n2(Math.sin(r)),F=u.gr?'F3':a.b?'F2':'F1';
   o.push(ps?'('+code(u,1)+') /'+F+' '+n2(u.z)+' '+n2(a.r)+' '+n2(u.x)+' '+n2(H-u.y)+' T':'BT /'+F+' '+n2(u.z)+' Tf '+k+' '+n+' '+n2(-Math.sin(r))+' '+k+' '+n2(u.x)+' '+n2(H-u.y)+' Tm ('+code(u,0)+') Tj ET');});}});
 return o.join('\n');}
function eps(L){return ['%!PS-Adobe-3.0 EPSF-3.0','%%Creator: DASP','%%Title: '+plain(TT).replace(/[^ -~]/g,'?'),'%%BoundingBox: 0 0 '+Math.ceil(L.W)+' '+Math.ceil(L.H),'%%HiResBoundingBox: 0 0 '+n2(L.W)+' '+n2(L.H),
 '%%LanguageLevel: 2','%%EndComments','%%BeginProlog','40 dict begin','/m {moveto} bind def /l {lineto} bind def /f {closepath fill} bind def','/rg {3 copy /fb exch def /fg exch def /fr exch def setrgbcolor} bind def',
 '/RG {/sb exch def /sg exch def /sr exch def} bind def','/w {setlinewidth} bind def','/S {sr sg sb setrgbcolor stroke fr fg fb setrgbcolor} bind def',
 '/T {gsave translate rotate /z exch def findfont z scalefont setfont 0 0 moveto show grestore} bind def',
 '/R {findfont dup length dict begin {1 index /FID ne {def} {pop pop} ifelse} forall /Encoding ISOLatin1Encoding def currentdict end definefont pop} bind def',
 '/F1 /Helvetica R /F2 /Helvetica-Bold R','/F3 /Symbol findfont dup length dict begin {1 index /FID ne {def} {pop pop} ifelse} forall currentdict end definefont pop',
 '%%EndProlog','1 setlinejoin 1 setlinecap 0 0 0 rg 0 0 0 RG',ops(L,1),'end','showpage','%%EOF',''].join('\n');}
function pdf(L){var b=ops(L,0),o=['<</Type/Catalog/Pages 2 0 R>>','<</Type/Pages/Kids[3 0 R]/Count 1>>',
  '<</Type/Page/Parent 2 0 R/MediaBox[0 0 '+n2(L.W)+' '+n2(L.H)+']/Contents 4 0 R/Resources<</Font<</F1 5 0 R/F2 6 0 R/F3 7 0 R>>>>>>',
  '<</Length '+(b.length+8)+'>>\nstream\n1 j 1 J\n'+b+'\nendstream',
  '<</Type/Font/Subtype/Type1/BaseFont/Helvetica/Encoding/WinAnsiEncoding>>','<</Type/Font/Subtype/Type1/BaseFont/Helvetica-Bold/Encoding/WinAnsiEncoding>>','<</Type/Font/Subtype/Type1/BaseFont/Symbol>>'],
  s='%PDF-1.4\n',at=[],x;
 o.forEach(function(t,i){at.push(s.length);s+=(i+1)+' 0 obj\n'+t+'\nendobj\n';});x=s.length;
 s+='xref\n0 '+(o.length+1)+'\n0000000000 65535 f \n'+at.map(function(v){return ('000000000'+v).slice(-10)+' 00000 n \n';}).join('')+'trailer\n<</Size '+(o.length+1)+'/Root 1 0 R>>\nstartxref\n'+x+'\n%%EOF\n';return s;}

/* ---- the formats: EMF, with the smooth drawing of Office (EMF+) and the plain one for the other programs */
function Bin(){this.v=new DataView(new ArrayBuffer(1<<18));this.n=0;}
Bin.prototype.need=function(k){if(this.n+k>this.v.byteLength){var b=new Uint8Array(2*this.v.byteLength+k);b.set(new Uint8Array(this.v.buffer));this.v=new DataView(b.buffer);}};
[['u16','setUint16',2],['i16','setInt16',2],['u32','setUint32',4],['i32','setInt32',4],['f32','setFloat32',4]].forEach(function(t){Bin.prototype[t[0]]=function(){for(var i=0;i<arguments.length;i++){this.need(t[2]);this.v[t[1]](this.n,arguments[i],true);this.n+=t[2];}return this;};});
Bin.prototype.bytes=function(){return new Uint8Array(this.v.buffer,0,this.n);};
Bin.prototype.add=function(a){this.need(a.length);new Uint8Array(this.v.buffer).set(a,this.n);this.n+=a.length;};
function emf(L){
 var U=20,DV=14400,W=Math.round(L.W*U),H=Math.round(L.H*U),B=new Bin(),cnt=0,nh=1,ID=0x2B464D45,VER=0xDBC01002;
 function rec(t,f){var s=B.n;B.u32(t,0);f();while(B.n%4)B.need(1),B.v.setUint8(B.n++,0);B.v.setUint32(s+4,B.n-s,true);cnt++;}
 function u(v){return Math.max(-32000,Math.min(32000,Math.round(v*U)));}
 function cref(c){var a=rgb(c);return a[0]|a[1]<<8|a[2]<<16;}
 function argb(c){var a=rgb(c);return (0xFF000000|a[0]<<16|a[1]<<8|a[2])>>>0;}
 var E=new Bin();
 function plus(t,fl,f){var s=E.n;E.u16(t,fl).u32(0,0);if(f)f();while(E.n%4)E.need(1),E.v.setUint8(E.n++,0);E.v.setUint32(s+4,E.n-s,true);E.v.setUint32(s+8,E.n-s-12,true);}
 function send(){if(!E.n)return;var d=E.bytes().slice();E=new Bin();rec(70,function(){B.u32(d.length+4,ID);B.add(d);});}
 rec(1,function(){B.i32(0,0,W,H,0,0,Math.round(L.W/72*2540),Math.round(L.H/72*2540)).u32(0x464D4520,0x10000,0,0).u16(0,0).u32(0,0,0).i32(DV,DV,254,254).u32(0,0,0).i32(254000,254000);});
 plus(0x4001,1,function(){E.u32(VER,0,1440,1440);});plus(0x4030,2,function(){E.f32(1);});plus(0x401E,9);plus(0x4022,4);send();
 rec(18,function(){B.u32(1);});rec(19,function(){B.u32(2);});rec(22,function(){B.u32(24);});
 /* the smooth drawing */
 var pens={},np=0;
 L.a.forEach(function(s){if(s.k=='t')return;if(E.n>50000)send();
  if(s.k=='p')plus(0x400C,0xC000,function(){E.u32(argb(s.f),s.p.length);s.p.forEach(function(v){E.i16(u(v[0]),u(v[1]));});});
  else{var key=s.s+s.w,id=pens[key];if(id===undefined){id=np++%60;Object.keys(pens).forEach(function(k){if(pens[k]==id)delete pens[k];});pens[key]=id;
    plus(0x4008,0x200|id,function(){E.u32(VER,0,14,0).f32(s.w*U).i32(2,2,2).u32(VER,0,argb(s.s));});}
   plus(0x400D,0x4000|id,function(){E.u32(s.p.length);s.p.forEach(function(v){E.i16(u(v[0]),u(v[1]));});});}});
 send();
 /* the same shapes for the programs that do not read EMF+ */
 function pts(p){var q=p.map(function(v){return [u(v[0]),u(v[1])];}),x=q.map(function(v){return v[0];}),y=q.map(function(v){return v[1];});
  B.i32(Math.min.apply(null,x),Math.min.apply(null,y),Math.max.apply(null,x),Math.max.apply(null,y)).u32(q.length);q.forEach(function(v){B.i16(v[0],v[1]);});}
 var cur=[0,0],key=['',''];
 function obj(i,k,t,f){if(key[i]==k)return;var h=i+1;if(cur[i]){rec(37,function(){B.u32(i?0x80000008:0x80000005);});rec(40,function(){B.u32(h);});}rec(t,function(){B.u32(h);f();});rec(37,function(){B.u32(h);});cur[i]=1;key[i]=k;}
 var pen=true;
 L.a.forEach(function(s){if(s.k=='p'){obj(0,s.f,39,function(){B.u32(0,cref(s.f),0);});if(pen){rec(37,function(){B.u32(0x80000008);});pen=false;}rec(86,function(){pts(s.p);});}
  else if(s.k=='l'){if(key[1]==s.s+s.w){if(!pen)rec(37,function(){B.u32(2);});}else obj(1,s.s+s.w,38,function(){B.u32(0).i32(Math.max(1,Math.round(s.w*U)),0).u32(cref(s.s));});pen=true;rec(87,function(){pts(s.p);});}});
 /* the texts: once, read by all the programs */
 plus(0x4004,0);send();
 rec(18,function(){B.u32(1);});rec(22,function(){B.u32(24);});rec(24,function(){B.u32(cref(INK));});nh=3;/* again: EMF+ does not read the records before this point */
 var fk='';
 L.a.forEach(function(s){if(s.k!='t')return;place(s).forEach(function(r){var k=r.z+'|'+s.r+'|'+s.b;
  if(k!=fk){if(fk){rec(37,function(){B.u32(0x8000000D);});rec(40,function(){B.u32(3);});}fk=k;
   rec(82,function(){B.u32(3);var n0=B.n,a=Math.round(s.r*10);B.i32(-Math.round(r.z*U),0,a,a,s.b?700:400).u32(0x01000000,0x00040000);'Arial'.split('').forEach(function(c){B.u16(c.charCodeAt(0));});while(B.n<n0+320)B.u16(0);});
   rec(37,function(){B.u32(3);});}
  rec(84,function(){var x=u(r.x),y=u(r.y),m=r.t.length,of=76,pad=(m%2?2:0);B.i32(0,0,-1,-1).u32(1).f32(25400/DV,25400/DV).i32(x,y).u32(m,of,0).i32(0,0,-1,-1).u32(of+2*m+pad);
   r.t.split('').forEach(function(c){B.u16(c.charCodeAt(0));});if(pad)B.u16(0);
   var a=0;r.t.split('').forEach(function(c,i){var b=Math.round(w1(r.t.slice(0,i+1),r.z,s.b)*U);B.u32(b-a);a=b;});});});});
 if(fk){rec(37,function(){B.u32(0x8000000D);});rec(40,function(){B.u32(3);});}
 [0,1].forEach(function(i){if(cur[i]){rec(37,function(){B.u32(i?0x80000007:0x80000000);});rec(40,function(){B.u32(i+1);});}});
 plus(0x4002,0);send();
 rec(14,function(){B.u32(0,16,20);});
 B.v.setUint32(48,B.n,true);B.v.setUint32(52,cnt,true);B.v.setUint16(56,nh+1,true);return B.bytes();}

/* ---- PNG: the 3-D view as on the screen, the maps from the list of shapes; no button, no empty margin */
function draw(L,k){var c=document.createElement('canvas'),x;c.width=Math.round(L.W*k);c.height=Math.round(L.H*k);x=c.getContext('2d');x.fillStyle='#fff';x.fillRect(0,0,c.width,c.height);x.scale(k,k);x.lineJoin=x.lineCap='round';
 L.a.forEach(function(s){if(s.k=='t'){x.fillStyle=INK;place(s).forEach(function(u){x.save();x.translate(u.x,u.y);x.rotate(-s.r*Math.PI/180);x.font=(s.b?'bold ':'')+u.z+'px '+FAM;x.fillText(u.t,0,0);x.restore();});return;}
  x.beginPath();s.p.forEach(function(v,i){if(i)x.lineTo(v[0],v[1]);else x.moveTo(v[0],v[1]);});if(s.k=='p'){x.closePath();x.fillStyle=s.f;x.fill();}else{x.strokeStyle=s.s;x.lineWidth=s.w;x.stroke();}});return c;}
function crop(im){var c=document.createElement('canvas'),x,w=c.width=im.naturalWidth,h=c.height=im.naturalHeight,d,i,j,o,a=w,b=h,e=0,f=0,m=Math.round(w*0.012),r;
 x=c.getContext('2d');x.fillStyle='#fff';x.fillRect(0,0,w,h);x.drawImage(im,0,0);d=x.getImageData(0,0,w,h).data;
 for(j=0;j<h;j++)for(i=0;i<w;i++){o=4*(j*w+i);if(d[o]<250||d[o+1]<250||d[o+2]<250){if(i<a)a=i;if(i>e)e=i;if(j<b)b=j;if(j>f)f=j;}}
 if(e<a)return c;a=Math.max(0,a-m);b=Math.max(0,b-m);e=Math.min(w,e+m);f=Math.min(h,f+m);
 r=document.createElement('canvas');r.width=e-a;r.height=f-b;r.getContext('2d').drawImage(c,a,b,e-a,f-b,0,0,e-a,f-b);return r;}
function png3(done){var g=document.getElementById('g3'),l=JSON.parse(JSON.stringify(g.layout));delete l.updatemenus;delete l.width;delete l.height;delete l.title;
 l.scene.camera=g._fullLayout.scene._scene.getCamera();l.margin={t:10,l:0,r:60,b:0};
 var D=g.data.filter(function(t,i){return g._fullData[i].visible===true;});l.showlegend=D.filter(function(t){return t.name!='Cut';}).length>1;
 Plotly.toImage({data:D,layout:l,config:{plotGlPixelRatio:3}},{format:'png',width:1180,height:800,scale:3}).then(function(u){var im=new Image();im.onload=function(){
  var c=crop(im),L=new List(),k=5,d,b,x;title(L,TT,0,0,c.width/k-20);if(!L.a.length){done(c);return;}
  b=L.box();L.close(6);d=draw(L,k);x=document.createElement('canvas');x.width=Math.max(c.width,d.width);x.height=c.height+d.height;b=x.getContext('2d');b.fillStyle='#fff';b.fillRect(0,0,x.width,x.height);
  b.drawImage(d,(x.width-d.width)/2,0);b.drawImage(c,(x.width-c.width)/2,d.height);done(x);};im.src=u;});}

/* ---- the buttons */
function name(){var f=decodeURIComponent(location.pathname.split('/').pop()||'').replace(/\.html?$/i,'');return f||'dasp_graph';}
function down(b,ext){var a=document.createElement('a');a.href=URL.createObjectURL(b);a.download=name()+'.'+ext;document.body.appendChild(a);a.click();a.remove();setTimeout(function(){URL.revokeObjectURL(a.href);},60000);}
function map2(){return document.getElementById('g2').style.display!='none';}
function list(){return map2()?fig2():fig3();}
function blob(ext){var L;return new Promise(function(ok){
 if(ext=='png'){var out=function(c){c.toBlob(ok,'image/png');};if(map2())out(draw(fig2(),300/72));else png3(out);return;}
 L=list();ok(new Blob([ext=='svg'?svg(L):ext=='pdf'?pdf(L):ext=='eps'?eps(L):emf(L)],{type:{svg:'image/svg+xml',pdf:'application/pdf',eps:'application/postscript',emf:'image/emf'}[ext]}));});}
function save(ext){return blob(ext).then(function(b){down(b,ext);});}
return {save:save,blob:blob,list:list};
})();
