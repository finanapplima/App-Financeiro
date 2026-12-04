export function cents(value:string):number;
export function totals(accounts:{opening_cents:number}[],entries:{day:string;amount_cents:number;kind:string}[],month:string,today:string):{balance:number;income:number;expense:number};
