type Amount={kind:string;day:string;amount_cents:number};
type Totals={balance:number;income:number;expense:number};
type Period=Totals&{key:string;future:boolean};
export function diagnose(accounts:{opening_cents:number}[],entries:Amount[],pending:Amount[],month:string,now:string):{history:Period[];current:Totals;result:number;obligations:number;ratio:number|null;committed:number|null;previous:Period|undefined;status:string};
