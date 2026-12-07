import {test} from 'node:test';import assert from 'node:assert/strict';import {intelligence,simulate} from '../app/intelligence.mjs';
const now='2026-12-07';const items=[{id:'a',description:'Conta',kind:'expense',day:'2026-12-10',amount_cents:80000}];
test('margin respects minimum and reserve',()=>{assert.equal(intelligence(180000,items,now,150000,70000,20000).safe,80000);assert.equal(intelligence(0,[],now,0,0).score,null)});
test('simulation exact cents and no mutation',()=>{const s=simulate(180000,items,now,100001,3,'2026-12-31');assert.equal(s.rows.reduce((a,b)=>a+b.amount_cents,0),100001);assert.equal(s.rows[2].day,'2027-02-28');assert.equal(items.length,1);assert.equal(s.result.minimum,-1);assert.equal(s.belowReserve,true)});
test('invalid simulation rejected',()=>assert.throws(()=>simulate(0,[],now,100,0,now)));
