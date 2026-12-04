export function budgetUsage(entries:{kind:string;category_id:string;day:string;amount_cents:number}[],category:string,month:string,now:string):number;
export function budgetStatus(used:number,limit:number):string;
