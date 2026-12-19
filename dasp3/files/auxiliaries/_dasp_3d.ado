*! _dasp_3d: the 3-D figures of DASP, drawn by the web browser (DASP 3.10)
*! The page is written by Stata alone and holds its own copy of plotly.js (MIT licence),
*! so it opens without Internet and can be sent to someone else. As in DAAP: a solid surface,
*! the surface with its mesh, a wire-frame grid, and a 2-D map of the levels by colours.
*! The bar at the top of the page changes the view and cuts the surfaces at a level.
*!
*! _dasp_3d x y z1 [z2 ...] [if] [in], names("a|b|c") [title() xtitle() ytitle() ztitle()
*!          tgr(1|2) wire mesh diverging cut(#) cutoff show(1 0 ...) saving(file) cmd(name) colors(black red ...)]
*! show(): which surfaces the 3-D views show first (the others are in the legend); the 2-D view shows them all.
*! tgr(2) wire mesh: the view shown first; cut(#): the level of the cut (shown first, unless cutoff).
*! The data are a full grid: every x with every y.

capture program drop _dasp_3d
program define _dasp_3d
version 15
syntax varlist(min=3 numeric) [if] [in], NAMes(string) [TItle(string) XTItle(string) YTItle(string) ///
	ZTItle(string) TGR(int 1) WIRE MESH DIVerging CUT(string) CUTOFF SHOW(string) SAVing(string) CMD(string) COLors(string) VIEW(int 1)]
marksample touse, novarlist
gettoken x rest : varlist
gettoken y zs : rest
if `"`cut'"' != "" {
	capture confirm number `cut'
	if _rc {
		di as err "cut(): a number is expected (the level where the surfaces are cut)."
		exit 198
	}
}
preserve
qui keep if `touse'
qui keep `x' `y' `zs'
qui drop if missing(`x', `y')
sort `y' `x', stable
tempvar ux
qui by `y' `x': gen byte `ux' = (_n == 1)
qui count if `ux' == 0
if r(N) > 0 {
	di as err "_dasp_3d: two points of the grid have the same coordinates."
	exit 459
}
qui levelsof `x', local(lx)
qui levelsof `y', local(ly)
local nx : word count `lx'
local ny : word count `ly'
if `nx' * `ny' != _N {
	di as err "_dasp_3d: the points are not a full grid (`nx' x `ny' values, `=_N' points)."
	exit 459
}
* where the page goes
if `"`saving'"' != "" {
	local page `"`saving'"'
	local ext = lower(substr(`"`page'"', -5, 5))
	if !inlist("`ext'", ".html", ".htm") & substr("`ext'", 2, 4) != ".htm" local page `"`page'.html"'
}
else {
	if "$DASP_3D_N" == "" global DASP_3D_N = 0
	global DASP_3D_N = $DASP_3D_N + 1
	if "`cmd'" == "" local cmd "graph"
	local tmp `"`c(tmpdir)'"'
	local last = substr(`"`tmp'"', -1, 1)
	if !inlist(`"`last'"', "/", "\") local tmp `"`tmp'/"'
	local page `"`tmp'dasp_`cmd'_$DASP_3D_N.html"'
}
* plotly.js, installed with DASP under a name that Stata installs (a .mata file that holds no Mata)
foreach f in _dasp_save3d _dasp_plotly {
	capture findfile `f'.mata
	if _rc {
		di as err "_dasp_3d: the file `f'.mata is missing; install DASP again."
		exit 601
	}
}
local js `"`r(fn)'"'
local mode = cond(`tgr' == 2, 2, cond("`wire'" != "", 3, cond("`mesh'" != "", 4, 1)))
if "`colors'" == "" local colors "black red blue green orange purple"
mata: _d3_page("`x'", "`y'", "`zs'", `"`names'"', `"`title'"', `"`xtitle'"', `"`ytitle'"', `"`ztitle'"', ///
	`mode', "`diverging'" != "", `"`page'"', `"`js'"', "`colors'", "`cut'", "`cutoff'" == "", "`show'")
restore
if "$DASP_3D_NOVIEW" != "1" & `view' == 1 {
	view browse `"`page'"'
}
di as txt cond(`view' == 1, "(the figure is in the web browser; the page: ", "(the page of the figure: ") `"{browse "`page'"})"'
end

mata:
mata set matastrict off

/* A text as a JavaScript string between double quotes. */
string scalar _d3_q(string scalar s)
{
	s = subinstr(s, "\", "\\")
	s = subinstr(s, char(34), "\" + char(34))
	s = subinstr(s, char(13), "")
	s = subinstr(s, char(10), " ")
	s = subinstr(s, "<", "\u003c")
	return(char(34) + s + char(34))
}

/* Numbers as a JavaScript list; a missing value is null (a gap in the surface). */
string scalar _d3_nums(real rowvector v)
{
	string rowvector s
	s = strtrim(strofreal(v, "%17.9g"))
	s = s :* (s :!= ".") + "null" :* (s :== ".")
	return("[" + invtokens(s, ",") + "]")
}

string scalar _d3_mat(real matrix G)
{
	real scalar i
	string scalar s
	s = ""
	for (i = 1; i <= rows(G); i++) s = s + (i > 1 ? "," + char(10) : "") + _d3_nums(G[i, .])
	return("[" + s + "]")
}

/* The page: the data of the grid, then a fixed script that draws the views and runs the bar. */
void _d3_page(string scalar xv, string scalar yv, string scalar zvs, string scalar names, string scalar ti,
	string scalar xt, string scalar yt, string scalar zt, real scalar mode, real scalar div,
	string scalar page, string scalar jsfile, string scalar colors, string scalar cut, real scalar cuton,
	string scalar show)
{
	real colvector X, Y, xs, ys
	real scalar k, n, fh, fj
	string rowvector zl, nm, wc
	string scalar s, htitle, zz, nms, wcs, shs
	string rowvector sh
	X = st_data(., xv); Y = st_data(., yv)
	xs = uniqrows(X); ys = uniqrows(Y)
	zl = tokens(zvs)
	nm = tokens(names, "|"); nm = select(nm, nm :!= "|")
	while (cols(nm) < cols(zl)) nm = nm, zl[cols(nm) + 1]
	n = cols(zl)
	zz = ""; nms = ""
	for (k = 1; k <= n; k++) {
		zz = zz + (k > 1 ? "," + char(10) : "") + _d3_mat(rowshape(st_data(., zl[k]), rows(ys)))
		nms = nms + (k > 1 ? "," : "") + _d3_q(nm[k])
	}
	sh = tokens(show); shs = ""
	for (k = 1; k <= n; k++) shs = shs + (k > 1 ? "," : "") + (k <= cols(sh) ? (sh[k] == "0" ? "false" : "true") : "true")
	wc = tokens(colors); wcs = ""
	for (k = 1; k <= cols(wc); k++) wcs = wcs + (k > 1 ? "," : "") + _d3_q(wc[k])
	htitle = (ti != "" ? ti : "DASP")
	htitle = subinstr(subinstr(subinstr(htitle, "&", "&amp;"), "<", "&lt;"), ">", "&gt;")
	if (fileexists(page)) unlink(page)
	fh = fopen(page, "w")
	fput(fh, "<!DOCTYPE html><html><head><meta charset=" + char(34) + "utf-8" + char(34) + "><title>" + htitle + "</title>")
	fput(fh, "<style>html,body{margin:0;height:100%;background:#fff;font-family:Segoe UI,Arial,sans-serif;font-size:13px}")
	fput(fh, "#bar{height:38px;display:flex;align-items:center;gap:6px;padding:0 10px;white-space:nowrap;overflow-x:auto;overflow-y:hidden;border-bottom:1px solid #e3e3e3}")
	fput(fh, "#bar button{font:inherit;padding:3px 9px;border:1px solid #c8c8c8;background:#fff;border-radius:3px;cursor:pointer}")
	fput(fh, "#bar button.on{background:#e8f0fe;border-color:#1a73e8}#bar .sep{width:18px}#bar input{width:90px;font:inherit}")
	fput(fh, "#g3,#g2{width:100%;height:calc(100% - 39px)}#g2{overflow-y:auto}.map{width:100%;height:100%}.map.many{height:78vh}</style>")
	fput(fh, "<script>")
	fj = fopen(jsfile, "r")
	while ((s = fread(fj, 1048576)) != J(0, 0, "")) fwrite(fh, s)
	fclose(fj)
	fput(fh, "")
	fput(fh, "</script></head><body><div id=" + char(34) + "bar" + char(34) + ">")
	fput(fh, "View: <button id=" + char(34) + "b1" + char(34) + " onclick=" + char(34) + "view(1)" + char(34) + ">Surface</button>")
	fput(fh, "<button id=" + char(34) + "b4" + char(34) + " onclick=" + char(34) + "view(4)" + char(34) + ">Surface + mesh</button>")
	fput(fh, "<button id=" + char(34) + "b3" + char(34) + " onclick=" + char(34) + "view(3)" + char(34) + ">Wire-frame</button>")
	fput(fh, "<button id=" + char(34) + "b2" + char(34) + " onclick=" + char(34) + "view(2)" + char(34) + ">2-D map</button>")
	fput(fh, "<span class=" + char(34) + "sep" + char(34) + "></span>Cut at the level: <input id=" + char(34) + "cut" + char(34) +
		" type=" + char(34) + "number" + char(34) + " step=" + char(34) + "any" + char(34) + ">")
	fput(fh, "<button id=" + char(34) + "cuton" + char(34) + " onclick=" + char(34) + "setcut(true)" + char(34) + ">Cut</button>")
	fput(fh, "<button id=" + char(34) + "cutoff" + char(34) + " onclick=" + char(34) + "setcut(false)" + char(34) + ">No cut</button>")
	fput(fh, "<span class=" + char(34) + "sep" + char(34) + "></span>Save as: ")
	for (k = 1; k <= 5; k++) fput(fh, "<button onclick=" + char(34) + "SV.save('" + strlower(tokens("PNG SVG PDF EPS EMF")[k]) + "')" + char(34) + " title=" +
		char(34) + ("a picture, as on the screen", "for the web, Word, Inkscape", "for LaTeX, to print", "for LaTeX and journals", "for Word and PowerPoint")[k] + char(34) + ">" + tokens("PNG SVG PDF EPS EMF")[k] + "</button>")
	fput(fh, "</div><div id=" + char(34) + "g3" + char(34) + "></div><div id=" + char(34) + "g2" + char(34) + "></div><script>")
	fput(fh, "var N=" + strofreal(n) + ",NM=[" + nms + "],WC=[" + wcs + "],SHOW=[" + shs + "];")
	fput(fh, "var X=" + _d3_nums(xs') + ";")
	fput(fh, "var Y=" + _d3_nums(ys') + ";")
	fput(fh, "var Z=[" + zz + "];")
	fput(fh, "var TT=" + _d3_q(ti != "" ? "<b>" + ti + "</b>" : "") + ",XT=" + _d3_q(xt) + ",YT=" + _d3_q(yt) + ",ZT=" + _d3_q(zt) + ";")
	fput(fh, "var DIV=" + (div ? "true" : "false") + ",MODE0=" + strofreal(mode) + ",CUTV=" + _d3_q(cut) +
		",CUTON=" + (cuton & cut != "" ? "true" : "false") + ";")
	_d3_script(fh)
	fput(fh, "</script></body></html>")
	fclose(fh)
}

/* The fixed script: the 3-D figure (surfaces, wire-frames, the plane of the cut), the 2-D map, the bar. */
void _d3_script(real scalar fh)
{
	fput(fh, "var SC=['Viridis','Plasma','Cividis','Hot','Blues','Greens','Earth','Turbo'];")
	fput(fh, "var CFG={displaylogo:false,scrollZoom:true,responsive:true,showSendToCloud:false,modeBarButtonsToRemove:['toImage']};")
	fput(fh, "function step(v){return v.length>1?(v[v.length-1]-v[0])/(v.length-1):1;}")
	fput(fh, "function wire(M){var a=[],b=[],c=[],i,j;")
	fput(fh, " for(i=0;i<X.length;i++){for(j=0;j<Y.length;j++){a.push(X[i]);b.push(Y[j]);c.push(M[j][i]);}a.push(null);b.push(null);c.push(null);}")
	fput(fh, " for(j=0;j<Y.length;j++){for(i=0;i<X.length;i++){a.push(X[i]);b.push(Y[j]);c.push(M[j][i]);}a.push(null);b.push(null);c.push(null);}")
	fput(fh, " return [a,b,c];}")
	fput(fh, "var D3=[],k,s,w;")
	fput(fh, "for(k=0;k<N;k++){s={type:'surface',name:NM[k],x:X,y:Y,z:Z[k],showlegend:N>1,")
	fput(fh, " contours:{z:{show:false,start:0,end:0,size:1,color:'black',width:5},")
	fput(fh, "  x:{show:false,start:X[0],end:X[X.length-1],size:step(X),color:'#3a3a3a',width:1},")
	fput(fh, "  y:{show:false,start:Y[0],end:Y[Y.length-1],size:step(Y),color:'#3a3a3a',width:1}}};")
	fput(fh, " if(N==1){s.colorscale='Viridis';s.colorbar={title:{text:NM[k],side:'top'},thickness:16,len:0.55,xpad:12,ypad:12};}")
	fput(fh, " else{s.colorscale=SC[k%SC.length];s.opacity=0.85;s.colorbar={title:{text:NM[k],side:'top'},x:1.02,len:Math.min(0.82/N,0.32),y:1-(k+0.5)/N,yanchor:'middle',thickness:14};}")
	fput(fh, " D3.push(s);}")
	fput(fh, "for(k=0;k<N;k++){w=wire(Z[k]);D3.push({type:'scatter3d',mode:'lines',name:NM[k],showlegend:N>1,visible:false,x:w[0],y:w[1],z:w[2],line:{color:WC[k%WC.length],width:2}});}")
	fput(fh, "D3.push({type:'surface',name:'Cut',x:[X[0],X[X.length-1]],y:[Y[0],Y[Y.length-1]],z:[[0,0],[0,0]],showscale:false,showlegend:false,")
	fput(fh, " opacity:0.35,colorscale:[[0,'#555555'],[1,'#555555']],visible:false,hoverinfo:'skip'});")
	fput(fh, "function ef(v){var m=0;v.forEach(function(a){if(a!==null)m=Math.max(m,Math.abs(a));});return m>0&&(m>=1e7||m<1e-3)?'power':'none';}")
	fput(fh, "var EZ=ef([].concat.apply([],Z.map(function(M){return [].concat.apply([],M);})));")
	fput(fh, "D3.forEach(function(t){if(t.colorbar)t.colorbar.exponentformat=EZ;});")
	fput(fh, "function ax(t,e){return {title:{text:t},exponentformat:e,gridcolor:'#DFE8F3',gridwidth:2,linecolor:'#EBF0F8',zerolinecolor:'#EBF0F8',showbackground:true,backgroundcolor:'white',ticks:''};}")
	fput(fh, "var L3={template:null,separators:'.',paper_bgcolor:'white',title:{text:TT,x:0.5,xanchor:'center'},legend:{x:0,y:1},margin:{t:60,l:10,b:10},")
	fput(fh, " scene:{xaxis:ax(XT,ef(X)),yaxis:ax(YT,ef(Y)),zaxis:ax(ZT,EZ),aspectmode:'manual',aspectratio:{x:1.5,y:1.5,z:1},camera:{eye:{x:1.75,y:1.75,z:1.35},center:{x:0,y:0,z:-0.15}}}};")
	fput(fh, "if(N==1){var P=['Viridis','Cividis','Plasma','Turbo','Portland','RdBu','Hot','Earth','Blues','Greys'];")
	fput(fh, " L3.updatemenus=[{type:'dropdown',direction:'down',showactive:true,x:0,xanchor:'left',y:1.1,yanchor:'bottom',")
	fput(fh, "  buttons:P.map(function(p){return {label:p,method:'restyle',args:[{colorscale:p},[0]]};})},")
	fput(fh, " {type:'buttons',direction:'right',showactive:false,x:1,xanchor:'right',y:1.1,yanchor:'bottom',buttons:[")
	fput(fh, "  {label:'Reverse',method:'restyle',args:[{reversescale:true},[0]]},{label:'Normal',method:'restyle',args:[{reversescale:false},[0]]},")
	fput(fh, "  {label:'Bar on',method:'restyle',args:[{showscale:true},[0]]},{label:'Bar off',method:'restyle',args:[{showscale:false},[0]]}]}];")
	fput(fh, " L3.margin={t:100,l:10,b:10};L3.title.y=1;L3.title.yanchor='bottom';L3.title.yref='paper';}")
	fput(fh, "/* colours centred on a level c: red below, light grey at c, blue above; each side has all the depth of its colour */")
	fput(fh, "var BR=[[103,0,31],[178,24,43],[214,96,77],[244,165,130],[253,219,199],[235,235,235],[209,229,240],[146,197,222],[67,147,195],[33,102,172],[5,48,97]];")
	fput(fh, "function dcol(t){t=Math.max(-1,Math.min(1,t));var p=(t+1)*5,i=Math.min(9,Math.floor(p)),f=p-i,a=BR[i],b=BR[i+1];")
	fput(fh, " return 'rgb('+[0,1,2].map(function(j){return Math.round(a[j]+f*(b[j]-a[j]));}).join(',')+')';}")
	fput(fh, "function zr(M){var l=Infinity,h=-Infinity;M.forEach(function(r){r.forEach(function(v){if(v!==null){if(v<l)l=v;if(v>h)h=v;}});});")
	fput(fh, " if(!(h>l))h=l+1;return [l,h];}")
	fput(fh, "function cscale(r,c){var lo=r[0],hi=r[1],mb=(c-lo)||1,ma=(hi-c)||1,u=[],s,i;for(i=0;i<=20;i++)u.push(i/20);")
	fput(fh, " s=(c-lo)/(hi-lo);if(s>0&&s<1&&Math.abs(s*20-Math.round(s*20))>1e-9)u.push(s);u.sort(function(a,b){return a-b;});")
	fput(fh, " return u.map(function(v){var z=lo+v*(hi-lo)-c;return [v,dcol(z<0?z/mb:z/ma)];});}")
	fput(fh, "var NZ=Z.map(function(M){return M.map(function(r){return r.map(function(v){return v===null?null:-v;});});});")
	fput(fh, "/* the line of the cut on a map: the limit of the values above c (z), and of the values below c (-z): one line where the")
	fput(fh, "   surface crosses c, the two edges of an area where it stays exactly at c; no smoothing */")
	fput(fh, "function cutline(z,c,on){return {type:'contour',x:X,y:Y,z:z,showscale:false,hoverinfo:'skip',visible:on,name:'Cut',autocontour:false,")
	fput(fh, " contours:{coloring:'lines',start:c,end:c,size:1,showlabels:false},colorscale:[[0,'black'],[1,'black']],line:{width:3,smoothing:0}};}")
	fput(fh, "/* the 2-D maps, one after the other when there are several surfaces, each with its own scale of colours;")
	fput(fh, "   with the cut, the colours follow the level of the cut */")
	fput(fh, "var G2=document.getElementById('g2');")
	fput(fh, "for(k=0;k<N;k++){var d=document.createElement('div');d.id='m'+k;d.className=N>1?'map many':'map';G2.appendChild(d);}")
	fput(fh, "/* about twelve levels, at round values */")
	fput(fh, "function lev(r){var s=(r[1]-r[0])/12,p=Math.pow(10,Math.floor(Math.log10(s))),f=s/p,a,b;s=(f<1.5?1:f<3?2:f<7?5:10)*p;")
	fput(fh, " a=Math.floor(r[0]/s+1e-9)+1;b=Math.ceil(r[1]/s-1e-9)-1;if(b<a)b=a;return [a*s,b*s,s];}")
	fput(fh, "function maps(on,c){for(var k=0;k<N;k++){var r=zr(Z[k]),h,m;")
	fput(fh, " var C={type:'contour',x:X,y:Y,z:Z[k],name:NM[k],line:{width:0.5,color:'rgba(0,0,0,0.35)',smoothing:0},")
	fput(fh, "  colorbar:{title:{text:NM[k],side:'top'},exponentformat:EZ,thickness:16,len:0.55},contours:{coloring:'fill',showlabels:true,labelfont:{size:10,color:'#222222'}}};")
	fput(fh, " if(on){m=Math.max(c-r[0],r[1]-c);h=m/6;C.contours.coloring='heatmap';C.colorscale=cscale(r,c);C.zmin=r[0];C.zmax=r[1];")
	fput(fh, "  C.autocontour=false;C.contours.start=c-6*h;C.contours.end=c+6*h;C.contours.size=h;}")
	fput(fh, " else if(DIV){m=Math.max(Math.abs(r[0]),Math.abs(r[1]));h=m/6;C.colorscale=cscale([-m,m],0);C.zmin=-m;C.zmax=m;")
	fput(fh, "  /* 13 bands, zero in the middle of the central band: a value of exactly 0 is never on a limit */")
	fput(fh, "  C.autocontour=false;C.contours.start=-5.5*h;C.contours.end=5.5*h;C.contours.size=h;}")
	fput(fh, " else{C.colorscale='Viridis';h=lev(r);C.autocontour=false;C.contours.start=h[0];C.contours.end=h[1];C.contours.size=h[2];}")
	fput(fh, " var T=N>1?(TT?TT+'<br>':'')+NM[k]:TT;")
	fput(fh, " Plotly.react('m'+k,[C,cutline(Z[k],c,on),cutline(NZ[k],-c,on)],{template:null,separators:'.',paper_bgcolor:'white',plot_bgcolor:'white',")
	fput(fh, "  title:{text:T,x:0.5,xanchor:'center'},xaxis:{title:{text:XT},exponentformat:ef(X)},yaxis:{title:{text:YT},exponentformat:ef(Y)},margin:{t:N>1?80:60}},CFG);}}")
	fj = fopen(findfile("_dasp_save3d.mata"), "r")
	while ((s = fread(fj, 1048576)) != J(0, 0, "")) fwrite(fh, s)
	fclose(fj)
	fput(fh, "")
	fput(fh, "Plotly.newPlot('g3',D3,L3,CFG);")
	fput(fh, "maps(false,0);")
	fput(fh, "function vis(id,on){document.getElementById(id).style.display=on?'block':'none';}")
	fput(fh, "function view(m){['b1','b4','b3','b2'].forEach(function(b){document.getElementById(b).className='';});")
	fput(fh, " document.getElementById('b'+m).className='on';")
	fput(fh, " if(m==2){vis('g3',false);vis('g2',true);for(k=0;k<N;k++)Plotly.Plots.resize('m'+k);return;}")
	fput(fh, " vis('g2',false);vis('g3',true);var v=[],me=[],ix=[];")
	fput(fh, " for(k=0;k<N;k++){v.push(m!=3?(SHOW[k]?true:'legendonly'):false);me.push(m==4);ix.push(k);}")
	fput(fh, " for(k=0;k<N;k++){v.push(m==3?(SHOW[k]?true:'legendonly'):false);me.push(false);ix.push(N+k);}")
	fput(fh, " Plotly.restyle('g3',{visible:v,'contours.x.show':me,'contours.y.show':me},ix);Plotly.Plots.resize('g3');}")
	fput(fh, "/* the cut: in 3-D a plane at the level, the line where each surface crosses it and the colours of the surfaces centred on it")
	fput(fh, "   (their own colours come back without the cut); on the maps, the line and the colours */")
	fput(fh, "var SAVE=null;")
	fput(fh, "function setcut(on){var c=parseFloat(document.getElementById('cut').value);if(on&&isNaN(c))return;if(!on)c=0;")
	fput(fh, " var g=document.getElementById('g3'),r;")
	fput(fh, " if(on){if(!SAVE){SAVE=[];for(k=0;k<N;k++)SAVE.push(g.data[k].colorscale);}")
	fput(fh, "  for(k=0;k<N;k++){r=zr(Z[k]);Plotly.restyle('g3',{colorscale:[cscale(r,c)],cmin:r[0],cmax:r[1],'contours.z.show':true,'contours.z.start':c,'contours.z.end':c},[k]);}}")
	fput(fh, " else{for(k=0;k<N;k++){Plotly.restyle('g3',{'contours.z.show':false},[k]);")
	fput(fh, "  if(SAVE)Plotly.restyle('g3',{colorscale:[SAVE[k]],cmin:null,cmax:null,cauto:true},[k]);}SAVE=null;}")
	fput(fh, " Plotly.restyle('g3',{visible:on,z:[[[c,c],[c,c]]]},[2*N]);")
	fput(fh, " maps(on,c);")
	fput(fh, " document.getElementById('cuton').className=on?'on':'';document.getElementById('cutoff').className=on?'':'on';}")
	fput(fh, "document.getElementById('cut').value=CUTV;view(MODE0);setcut(CUTON);")
}
end
