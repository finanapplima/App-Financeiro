export type Alert={id:string;title:string;detail:string;level:string;target:string};
type Due={id:string;description:string;day:string;card_id?:string};
type Usage={id:string;name:string;used:number;limit:number};
export function buildAlerts(input:{now:string;upcoming:Due[];invoices:Due[];cards:Usage[];budgets:Usage[];projected:number}):Alert[];
