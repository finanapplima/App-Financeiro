export type ForecastItem={id:string;description:string;kind:string;day:string;amount_cents:number};
export function forecast(balance:number,items:ForecastItem[],now:string,days:number):{horizon:string;rows:(ForecastItem&{effective:string})[];points:{day:string;balance:number}[];income:number;expense:number;balance:number;minimum:number;negativeDay:string|null};
