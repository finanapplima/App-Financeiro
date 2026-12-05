import test from 'node:test';import assert from 'node:assert/strict';import {diagnose} from '../app/diagnosis.mjs';
const accounts=[{opening_cents:10000}],now='2026-12-05';const entries=[{kind:'income',day:'2026-12-01',amount_cents:10000},{kind:'expense',day:'2026-12-02',amount_cents:4000},{kind:'expense',day:'2026-12-20',amount_cents:2000},{kind:'income',day:'2026-11-01',amount_cents:5000}];
const d=diagnose(accounts,entries,[entries[2]],'2026-12',now);
test('cash result and savings',()=>{assert.equal(d.result,6000);assert.equal(d.ratio,60)});
test('commitment includes pending once',()=>assert.equal(d.committed,60));
test('historical balance excludes later entries',()=>assert.equal(d.previous.balance,15000));
test('current balance excludes future',()=>assert.equal(d.current.balance,21000));
test('zero income has no ratio',()=>assert.equal(diagnose(accounts,[],[],'2026-12',now).ratio,null));
test('negative result',()=>assert.equal(diagnose(accounts,[entries[1]],[],'2026-12',now).result,-4000));
