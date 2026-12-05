import {totals} from './finance.mjs';
export function diagnose(accounts,entries,pending,month,now){
 const history=Array.from({length:6},(_,i)=>{const d=new Date(Date.UTC(Number(month.slice(0,4)),Number(month.slice(5,7))-6+i,1));const key=d.toISOString().slice(0,7);const end=new Date(Date.UTC(d.getUTCFullYear(),d.getUTCMonth()+1,0)).toISOString().slice(0,10);return {key,...totals(accounts,entries,key,end<now?end:now),future:key>now.slice(0,7)};}).filter(x=>!x.future);
 const current=totals(accounts,entries,month,now);const result=current.income-current.expense;
 const obligations=pending.filter(x=>x.kind==='expense'&&x.day.startsWith(month)).reduce((s,x)=>s+Number(x.amount_cents),0);
 const ratio=current.income>0?result/current.income*100:null;
 const committed=current.income>0?(current.expense+obligations)/current.income*100:null;
 const previous=history.find(x=>x.key===new Date(Date.UTC(Number(month.slice(0,4)),Number(month.slice(5,7))-2,1)).toISOString().slice(0,7));
 return {history,current,result,obligations,ratio,committed,previous,status:month>now.slice(0,7)||(!current.income&&!current.expense)?'Sem movimentações realizadas':result<0?'Despesas superiores às receitas':result===0?'Receitas e despesas equilibradas':'Resultado positivo'};
}
