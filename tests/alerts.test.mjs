import test from 'node:test';import assert from 'node:assert/strict';import {buildAlerts} from '../app/alerts.mjs';
const base={now:'2026-12-05',upcoming:[],invoices:[],cards:[],budgets:[],projected:0};
test('empty and negative projection',()=>{assert.equal(buildAlerts(base).length,0);assert.equal(buildAlerts({...base,projected:-1})[0].level,'critical')});
test('due window and priorities',()=>{const upcoming=['2026-12-04','2026-12-05','2026-12-12','2026-12-13'].map((day,i)=>({id:String(i),day,description:'Conta'}));const a=buildAlerts({...base,upcoming});assert.equal(a.length,3);assert.deepEqual(a.map(x=>x.level),['critical','critical','warning'])});
test('thresholds',()=>{const cards=[79,80,100].map((used,i)=>({id:String(i),name:'Cartão',used,limit:100}));assert.equal(buildAlerts({...base,cards}).length,2);assert.equal(buildAlerts({...base,budgets:cards})[0].level,'critical')});
