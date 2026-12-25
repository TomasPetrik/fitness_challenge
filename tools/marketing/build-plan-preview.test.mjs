import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import test from 'node:test';

import { PAGES, buildPreview } from './build-plan-preview.mjs';

const site = new URL('../../apps/marketing/', import.meta.url);

for (const [name, page] of Object.entries(PAGES)) {
  const full = readFileSync(new URL(name, site), 'utf8');
  const preview = buildPreview(full, page);

  test(`${name} shows only the first chapter`, () => {
    const paid = full.slice(full.indexOf('<section id="vstupna-diagnostika"'));
    const paragraphs = [
      ...paid.matchAll(/<(?:p|li|td)\b[^>]*>([\s\S]*?)<\/(?:p|li|td)>/g),
    ]
      .map((match) => match[1].trim())
      .filter((text) => text.length > 40);
    assert.ok(paragraphs.length > 300);
    for (const text of paragraphs) {
      assert.ok(!preview.includes(text), `paid text: ${text.slice(0, 80)}`);
    }
    assert.ok(preview.includes('id="uvod-filozofia-07"'));
  });

  test(`${name} keeps its links working`, () => {
    for (const [, id] of preview.matchAll(/href="#([^"]+)"/g)) {
      assert.ok(preview.includes(`id="${id}"`), id);
    }
    assert.ok(preview.includes(page.checkout));
    assert.ok(!/class="[^"]*ai-change/.test(preview));
  });
}

test('the deploy leaves the full program and notes out of the web root', () => {
  const deploy = readFileSync(
    new URL('../../infrastructure/deploy/marketing.sh', import.meta.url),
    'utf8',
  );
  for (const name of [...Object.keys(PAGES).map((page) => `/${page}`), '*.md']) {
    assert.ok(deploy.includes(`--exclude '${name}'`), name);
  }
});
