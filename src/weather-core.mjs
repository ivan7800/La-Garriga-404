// Fictional, deterministic in-game weather. All times are simulation seconds.
export const WEATHER=Object.freeze({clear:{cloud:.10,rain:0,fog:0},cloudy:{cloud:.78,rain:0,fog:.10},rain:{cloud:.88,rain:.65,fog:.27},storm:{cloud:1,rain:1,fog:.47},fog:{cloud:.67,rain:0,fog:1}});
export const LABELS={clear:'Soleado',cloudy:'Nublado',rain:'Lluvia',storm:'Tormenta',fog:'Niebla'};
const names=Object.keys(WEATHER), clamp=(x,a=0,b=1)=>Math.min(b,Math.max(a,x)), mod=(x,n)=>(x%n+n)%n;
const smooth=(a,b,x)=>{const t=clamp((x-a)/(b-a));return t*t*(3-2*t)};
export function daylight(hour){const h=mod(hour,24);const day=smooth(5.5,7.5,h)*(1-smooth(18,20.5,h));return {night:1-day,warm:Math.max(1-smooth(0,1.8,Math.abs(h-7)),1-smooth(0,2,Math.abs(h-19)))};}
export function clockText(hour){const m=Math.floor(mod(hour,24)*60+1e-8)%1440;return `${String(Math.floor(m/60)).padStart(2,'0')}:${String(m%60).padStart(2,'0')}`;}
export class Weather {
 constructor({hour=16,seed=404,daySeconds=1440}={}){if(!Number.isFinite(hour)||!Number.isFinite(daySeconds)||daySeconds<=0)throw Error('Reloj inválido');this.hour=mod(hour,24);this.seed=seed>>>0;this.daySeconds=daySeconds;this.clockAuto=true;this.weatherAuto=true;this.mode='clear';this.cloud=WEATHER.clear.cloud;this.rain=0;this.fog=0;this.wet=0;this.flash=0;this.until=100;this.flashIn=12;}
 random(){this.seed=(Math.imul(this.seed,1664525)+1013904223)>>>0;return this.seed/4294967296;}
 setHour(h,hold=true){if(!Number.isFinite(h))throw Error('Hora inválida');this.hour=mod(h,24);if(hold)this.clockAuto=false;}
 toggleNight(){this.setHour(daylight(this.hour).night>.5?12:0);}
 setMode(mode,manual=true){if(!Object.hasOwn(WEATHER,mode))throw Error('Clima inválido');this.mode=mode;if(manual)this.weatherAuto=false;this.until=90+120*this.random();this.flashIn=10+18*this.random();}
 cycle(){this.setMode(names[(names.indexOf(this.mode)+1)%names.length]);}
 toggleAuto(){const auto=!(this.clockAuto&&this.weatherAuto);this.clockAuto=this.weatherAuto=auto;}
 step(dt){if(!Number.isFinite(dt)||dt<0)throw Error('Delta inválido');if(this.clockAuto)this.hour=mod(this.hour+dt*24/this.daySeconds,24);if(this.weatherAuto){this.until-=dt;if(this.until<=0){const choices={clear:['clear','cloudy'],cloudy:['clear','rain','fog'],rain:['cloudy','storm'],storm:['rain','cloudy'],fog:['clear','cloudy']}[this.mode];this.setMode(choices[Math.floor(this.random()*choices.length)],false);}}
 const target=WEATHER[this.mode];const k=1-Math.exp(-dt/6);for(const prop of ['cloud','rain','fog'])this[prop]+=(target[prop]-this[prop])*k;
 this.wet+=(this.rain-this.wet)*(1-Math.exp(-dt/(this.rain>this.wet?12:100)));
 this.flash*=Math.exp(-dt/1.1);if(this.mode==='storm'){this.flashIn-=dt;if(this.flashIn<=0){this.flash=.18;this.flashIn=14+25*this.random();}}return this;
 }
}
