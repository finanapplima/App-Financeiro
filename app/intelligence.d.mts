import type {ForecastItem,forecast} from './forecast.mjs';
export function intelligence(balance:number,items:ForecastItem[],now:string,income:number,expense:number,reserve?:number,days?:number):{f:ReturnType<typeof forecast>;safe:number;saving:number|null;coverage:number|null;score:number|null};
export function simulate(balance:number,items:ForecastItem[],now:string,total:number,count:number,first:string,reserve?:number):{rows:ForecastItem[];base:ReturnType<typeof forecast>;result:ReturnType<typeof forecast>;belowReserve:boolean};
