// Storm II. The external BGRA8 texture holds linear intensities in B/G.
// Alpha of the first row is a small, point-sampled telemetry strip supplied by Blood.
float ctl(int i){return round(image_tex.Load(int3(i,0,0)).a*255.0);}
float fine(int i){return (ctl(i)+256.0*ctl(i+1))/65535.0;}
float prng(float2 p){float3 q=frac(p.xyx*float3(.1031,.1030,.0973));q+=dot(q,q.yzx+33.33);return frac((q.x+q.y)*q.z);}
float mist(float2 p){
 float2 k=floor(p),u=frac(p);u=u*u*(3.-2.*u);
 return lerp(lerp(prng(k),prng(k+float2(1,0)),u.x),lerp(prng(k+float2(0,1)),prng(k+1.),u.x),u.y);
}
float cloud(float2 p){float z=0.,a=.52;[unroll]for(int i=0;i<6;i++){z+=mist(p)*a;p=float2(1.62*p.x-1.21*p.y,1.21*p.x+1.62*p.y)+3.732;a*=.5;}return z;}
float3 suns(float2 uv,float freq,float clock,float size){
 float2 cell=floor(uv*freq);float h=prng(cell);float m=prng(cell+19.27);
 float2 f=frac(uv*freq)-.16-.68*float2(m,prng(cell+1.98));
 float rad=length(f)*1080./freq;float k=pow(h,13.0);float br=(.32+1.6*k)*size*(.84+.16*sin(clock*(.8+m*3.)+67.*h));
 float lum=exp2(-rad*rad/(.6+k*2.5))*br+0.15*k*br*exp2(-rad*.38);
 if(h>.965 && freq<32.){
    float2 sp=abs(f)*1080./freq;
    lum+=br*exp2(-rad*.22)*.65*(exp2(-sp.x*2.5)+exp2(-sp.y*2.5));
 }
 return lerp(float3(.36,.65,1.),float3(1.,.73,.5),smoothstep(.46,.79,m))*lum;
}
float3 vault(float2 p,float t,float2 look,float zoom,float3 cold,float3 warm){
 float angle=t*.0245436926;
 float2 u=p*(1.-.038*(zoom-1.))+look*.034+float2(.22*sin(angle),.064*(cos(angle*2.)-1.));
 float2 v=float2(u.x*.87-u.y*.49,u.y*.87+u.x*.49);
 float2 b=v*2.9+float2(12.4,4.87);
 float2 w=float2(cloud(b+float2(.39*sin(angle),0)),cloud(b+float2(5.24,-.29*sin(angle))))-.5;
 float2 q=b+1.46*w;
 float n=cloud(q*1.38+w*.6), fl=cloud(q*3.8+float2(.56*sin(angle),3.7)+n*2.5);
 float band=v.y+.27*w.y+.17*sin(4.*v.x+2.)+.18*(n-.5);
 float sheet=exp2(-10.*band*band)+.55*exp2(-48.*(band-.49)*(band-.49));
 float vein=1.-abs(2.*fl-1.);float f=saturate((n-.24)*1.32+0.21*fl);
 float den=sheet*f*f*(.5+vein*vein+.63*fl);
 float shadow=smoothstep(.25,.64,fl+.55*w.x);
 float3 col=lerp(float3(.001,.002,.009),cold*.023,saturate(.47+v.y));
 float3 gas=lerp(cold*.8,float3(.32,.09,.62),smoothstep(-.62,.52,v.x+.5*w.x));
 gas=lerp(gas,warm*.8,smoothstep(.45,.88,n+.31*v.x));
 col+=gas*den*(.12+.53*shadow)*(.35+.65*smoothstep(.04,.58,length(p)));
 col+=.22*den*pow(vein,8.)*f*gas;
 col*=1.-.84*exp2(-130.*abs(band+.13*w.x)*abs(band+.13*w.x))*(1.-shadow);
 float filament=cloud(q*11.5+fl*2.3);
 col*=.38+.68*smoothstep(.27,.74,filament+.24*(fl-.5));
 col+=.21*den*gas*pow(saturate(1.-abs(fl-.41)*3.4),6.)*filament;
 col*=.36+.55*smoothstep(.16,.81,length(p));
 float2 drift=float2(sin(angle),cos(angle)-1.);
 col+=suns(u+3.9,94.,t,.12)*(.3+sheet)+suns(p*(1.-.06*(zoom-1.))+look*.067+drift*float2(.33,.10),47.,t,.28);
 col+=suns(p*(1.-.11*(zoom-1.))+look*.116+drift*float2(.53,.15),17.,t,1.12);
 return col;
}
float2 energy(float2 uv){return image_tex.SampleLevel(image_samp,uv,0).bg;}
float3 cosmos(float2 uv){
 float time=fine(0)*256.;float aspect=fine(2)*5.;float zoom=fine(4)*4.;float2 look=float2(fine(6),fine(8))*8.-4.;
 float2 mouse=float2(fine(10),fine(12));float hold=ctl(14)/255.,wave=ctl(15)/255.*4.;float halo=ctl(16);float style=ctl(17);float mode=ctl(18);float sky=ctl(19);float gain=ctl(20)/255.;
 float2 ratio=float2(aspect,1.);float2 p=(uv-.5)*ratio;
 float3 cold=float3(.026,.39,1.);float3 warm=float3(1.,.19,.033);
 if(style==1.){cold=float3(.24,.08,1.);warm=float3(1.,.034,.27);}
 if(style==2.){cold=float3(.015,.92,.72);warm=float3(1.,.47,.072);}
 if(style==3.){
    float hue=dot(p,float2(.54,.24))+.5+.21*sin(time*.74+length(p)*6.);
    cold=.025+.96*pow(.5+.5*cos(6.283185*(hue+float3(.0,.33,.67))),2.2);
    warm=.025+.96*pow(.5+.5*cos(6.283185*(hue+float3(.17,.50,.84))),2.2);
 }
 float3 back=float3(.001,.001,.004);
 if(sky>.5)back=vault(p,time,look,zoom,cold,warm);
 float2 delta=(uv-mouse)*ratio;float r=length(delta);float front=r-wave*.39;
 float pulse=exp2(-abs(front)*100.)*saturate(1.-wave*.69);
 // A small lens in the heart of Galaxy, displaced by the same hand force as the disc.
 float2 axis=(mouse-.5)*ratio;
 float2 centre=hold*axis*.4/(1.+dot(axis,axis)*9.9);
 float2 v=p-centre;float rr=length(v);float core=.066*zoom;
 float lens=mode==0.?gain*(1.-.94*hold)*(1.-saturate((1.-wave)*2.)):0.;
 float2 warped=p-v*lens*(.73*core*core/max(.00001,dot(v,v)+core*core*.16));
 float2 coord=warped/float2(1.7777778,1.)+.5;
 float2 z=energy(coord);float2 blur=0;
 float edges=1.-smoothstep(.458,.498,max(abs(coord.x-.5),abs(coord.y-.5)));
 if(halo>.5){
   float2 ray=float2(.723,.691);
   [unroll]for(int i=0;i<32;i++){
      float d=(i+.5)/32.;ray=float2(-.73737*ray.x-.67549*ray.y,.67549*ray.x-.73737*ray.y);
      float2 off=ray*(.85+38.*d*d)*float2(1./1920.,1./1080.);
      blur+=(energy(coord+off)+energy(coord-off))*(1.28-.57*d);
   }
   blur*=.024;
 }
 float2 e=z*2.66+blur*1.49;
 float3 fire=cold*e.x+warm*e.y;
 fire+=float3(.87,.91,1.)*dot(e*e,e)*.096;
 fire+=.32*(cold*sqrt(z.x)+warm*sqrt(z.y));
 float3 outlight=back+fire*gain*edges;
 if(lens>.001){
    float ring=rr/core;float az=atan2(v.y,v.x);
    float3 rim=lerp(cold,warm,smoothstep(-.7,.7,cos(az+.26*sin(time*.78))));
    float caustic=exp2(-54.*abs(ring-1.))+.23*exp2(-9.*abs(ring-1.14));
    float heat=.68+.32*sin(az*3.+time*2.)+.18*cos(az*11.-time*3.);
    float streak=exp2(-abs(v.y+.09*v.x)*260.-abs(v.x)*7.);
    outlight+=lens*(rim+.27)*(caustic*(.38+heat)+.085*streak);
    outlight*=1.-lens*(1.-smoothstep(.91,1.01,ring));
 }
 float rx=r/(.057+hold*.046);float arc=atan2(delta.y,delta.x);
 float electric=exp2(-abs(rx-1.-.045*sin(arc*7.-time*4.))*29.)*(.55+.45*sin(5.*arc+time*7.));
 outlight+=hold*(.37*exp2(-rx*rx*2.)+.84*electric)*lerp(cold,1.,.45)+pulse*(warm+.24);
 outlight+=hold*.25*exp2(-abs(delta.y)*480.-abs(delta.x)*13.)*(cold+.34);
 outlight*=1.-.47*smoothstep(.35,1.13,length(p));
 return 1.-exp2(-outlight*1.39);
}
