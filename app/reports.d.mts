type Row={day:string;kind:string;amount_cents:number;category_id:string;account_id:string;description:string};type Named={id:string;name:string};
export function reportRows<T extends Row>(entries:T[],period:string,now:string):T[];
export function reportTotals(rows:Row[]):{income:number;expense:number};
export function ranking(rows:Row[],categories:Named[]):{id:string;value:number;name:string}[];
export function csv(rows:Row[],categories:Named[],accounts:Named[]):string;
