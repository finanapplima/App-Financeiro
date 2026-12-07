import {forecast} from './forecast.mjs';
export function intelligence(balance,items,now,income,expense,reserve=0,days=90){
 const f=forecast(balance,items,now,days); const safe=Math.max(0,Math.min(balance,f.minimum)-reserve);
 const saving=income>0?(income-expense)/income:null;
 const coverage=f.expense>0?Math.max(0,balance)/f.expense:null;
 const clamp=n=>Math.max(0,Math.min(1,n));
 const score=saving===null||coverage===null?null:Math.round(40*clamp(saving/.2)+30*clamp(coverage)+30*(f.minimum>=reserve?1:0));
 return {f,safe,saving,coverage,score};
}
export function simulate(balance,items,now,total,count,first,reserve=0){
 if(!Number.isSafeInteger(total)||total<=0||!Number.isInteger(count)||count<1||count>60||first<now||!/^\d{4}-\d{2}-\d{2}$/.test(first)||!Number.isFinite(Date.parse(first))||new Date(first).toISOString().slice(0,10)!==first)throw Error('Confira valor, parcelas e data.');
 const rows=Array.from({length:count},(_,i)=>{const d=new Date(first+'T00:00:00Z');const day=d.getUTCDate();d.setUTCDate(1);d.setUTCMonth(d.getUTCMonth()+i);const last=new Date(Date.UTC(d.getUTCFullYear(),d.getUTCMonth()+1,0)).getUTCDate();d.setUTCDate(Math.min(day,last));return {id:'simulation-'+i,description:'Simulação',kind:'expense',day:d.toISOString().slice(0,10),amount_cents:Math.floor(total/count)+(i<total%count?1:0)};});
 const days=Math.max(90,Math.ceil((Date.parse(rows.at(-1).day)-Date.parse(now))/86400000));const base=forecast(balance,items,now,days),result=forecast(balance,[...items,...rows],now,days);return {rows,base,result,belowReserve:result.minimum<reserve};
}
