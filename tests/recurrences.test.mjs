import {test} from 'node:test';import assert from 'node:assert/strict';import {occurrenceDay} from '../app/planning.mjs';
test('weekly crosses year',()=>assert.equal(occurrenceDay('2026-12-29',1,'weekly'),'2027-01-05'));
test('fortnightly',()=>assert.equal(occurrenceDay('2026-12-29',1,'fortnightly'),'2027-01-12'));
test('quarterly clamps',()=>assert.equal(occurrenceDay('2026-01-31',1,'quarterly'),'2026-04-30'));
test('semiannual',()=>assert.equal(occurrenceDay('2026-08-31',1,'semiannual'),'2027-02-28'));
test('annual leap',()=>assert.equal(occurrenceDay('2024-02-29',1,'annual'),'2025-02-28'));
