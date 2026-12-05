export function buildAlerts({now,upcoming,invoices,cards,budgets,projected}) {
 const alerts=[]; const add=(id,title,detail,level,target)=>alerts.push({id,title,detail,level,target});
 const end=new Date(now+'T00:00:00Z');end.setUTCDate(end.getUTCDate()+7);const cutoff=end.toISOString().slice(0,10);
 for(const p of [...upcoming,...invoices]) {if(p.day>cutoff)continue;const late=p.day<now;add(p.id,p.description,`${late?'Em atraso':p.day===now?'Vence hoje':'Próximo vencimento'} · ${p.day.split('-').reverse().join('/')}`,late||p.day===now?'critical':'warning',p.card_id?'cards':'planning');}
 for(const c of cards)if(c.limit>0&&c.used>=c.limit*.8)add('card:'+c.id,c.name,`${Math.round(c.used/c.limit*100)}% do limite utilizado`,c.used>=c.limit?'critical':'warning','cards');
 for(const b of budgets)if(b.limit>0&&b.used>=b.limit*.8)add('budget:'+b.id,b.name,`${Math.round(b.used/b.limit*100)}% do orçamento utilizado`,b.used>=b.limit?'critical':'warning','budget');
 if(projected<0)add('projection','Saldo projetado negativo','Revise os compromissos até o fim do mês','critical','planning');
 return alerts.sort((a,b)=>Number(b.level==='critical')-Number(a.level==='critical')||a.id.localeCompare(b.id));
}
