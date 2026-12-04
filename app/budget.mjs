export function budgetUsage(entries,category,month,now){return entries.filter(e=>e.kind==='expense'&&e.category_id===category&&e.day.startsWith(month)&&e.day<=now).reduce((s,e)=>s+Number(e.amount_cents),0);}
export function budgetStatus(used,limit){return used>limit?'Excedido':used===limit?'Limite atingido':used>=limit*.8?'Atenção':'Dentro do limite';}
