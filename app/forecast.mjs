export function forecast(balance,items,now,days){
 const end=new Date(now+'T00:00:00Z');end.setUTCDate(end.getUTCDate()+days);const horizon=end.toISOString().slice(0,10);
 const rows=items.filter(x=>x.day<=horizon).map(x=>({...x, effective:x.day<now?now:x.day})).sort((a,b)=>a.effective.localeCompare(b.effective)||a.day.localeCompare(b.day));
 let income=0,expense=0,current=balance,minimum=balance,negativeDay=balance<0?now:null;const points=[{day:now,balance}];
 for(let i=0;i<rows.length;){const day=rows[i].effective;while(i<rows.length&&rows[i].effective===day){const x=rows[i++],n=Number(x.amount_cents);if(x.kind==='income'){income+=n;current+=n;}else{expense+=n;current-=n;}}points.push({day,balance:current});minimum=Math.min(minimum,current);if(current<0&&!negativeDay)negativeDay=day;}
 if(points.at(-1).day!==horizon)points.push({day:horizon,balance:current});return {horizon,rows,points,income,expense,balance:current,minimum,negativeDay};
}
