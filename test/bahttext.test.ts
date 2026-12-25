import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import { PGlite } from '@electric-sql/pglite';
import { bahttext } from '../src/index.ts';

const vectors = readFileSync(new URL('../vectors.tsv', import.meta.url), 'utf8').trim().split('\n').map((line) => line.split('\t') as [string, string]);

test('vectors', () => {
  assert.ok(vectors.length > 1000);
  for (const [given, want] of vectors) assert.equal(bahttext(given), want, given);
});

test('numbers and bigint', () => {
  assert.equal(bahttext(121.5), 'หนึ่งร้อยยี่สิบเอ็ดบาทห้าสิบสตางค์');
  assert.equal(bahttext(1.005), bahttext('1.01'));
  assert.equal(bahttext(0.1 + 0.2), 'สามสิบสตางค์');
  assert.equal(bahttext(-1e-7), 'ศูนย์บาทถ้วน');
  assert.equal(bahttext(10n ** 12n), 'หนึ่งล้านล้านบาทถ้วน');
});

test('refuses what it cannot read exactly', () => {
  for (const bad of ['', ' ', 'abc', '1e3', '1,23', '1.', '.5', '--1', '๑๒', NaN, Infinity, 1e15, '9'.repeat(81), null, undefined, {}])
    assert.throws(() => bahttext(bad as never), RangeError, String(bad));
});

test('postgres gives the same answers', async () => {
  const db = new PGlite();
  await db.exec(readFileSync(new URL('../sql/postgres.sql', import.meta.url), 'utf8'));
  const { rows } = await db.query<{ v: string }>('select bahttext(a::numeric) v from unnest($1::text[]) with ordinality t(a, n) order by n', [vectors.map(([given]) => given.replaceAll(',', ''))]);
  assert.deepEqual(rows.map((r) => r.v), vectors.map(([, want]) => want));
  await assert.rejects(db.query("select bahttext('NaN')"), /not an amount/);
  assert.equal((await db.query<{ v: null }>('select bahttext(null) v')).rows[0]!.v, null);
  await db.close();
});
