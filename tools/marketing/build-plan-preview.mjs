#!/usr/bin/env node
// Builds the public preview of the PROFESIONÁL program: its first chapter, the
// list of the others and a link to the checkout. The full text in
// apps/marketing/plan-profesional-2.html is paid content and never goes to the
// web root; buyers read it in the app and through their personal link.
//
//   node tools/marketing/build-plan-preview.mjs OUTPUT_DIR

import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const site = fileURLToPath(new URL('../../apps/marketing/', import.meta.url));
const PRODUCT = '01a2f3c0-7c11-7a11-9c01-000000000049';
const FREE_CHAPTER = 'uvod-filozofia';

export const PAGES = {
  'plan-profesional-2.html': {
    title: 'Program PROFESIONÁL – ukážka',
    description:
      'Prvá kapitola a obsah tréningového programu PROFESIONÁL na Fitness Challenge.',
    back: 'Späť',
    home: '/',
    other: { label: 'RU', lang: 'ru', url: '/ru/plan-profesional-2.html' },
    note: 'Toto je ukážka: prvá kapitola a obsah celého programu. Celý program dostaneš po zaplatení. Číta sa v appke aj v prehliadači cez osobný odkaz z e-mailu.',
    builder:
      'V cene je aj Plán na mieru v appke. Z výsledkov tvojich testov ti rozpíše tréningy s váhami a dátumami.',
    contents: 'Čo je v celom programe',
    buy: 'Kúpiť program',
    checkout: `/checkout.html?product=${PRODUCT}`,
  },
  'ru/plan-profesional-2.html': {
    title: 'Программа PROFESIONÁL – ознакомительная часть',
    description:
      'Первая глава и содержание тренировочной программы PROFESIONÁL для Fitness Challenge.',
    back: 'Назад',
    home: '/ru/',
    other: { label: 'SK', lang: 'sk', url: '/plan-profesional-2.html' },
    note: 'Это ознакомительная часть: первая глава и содержание всей программы. Полную программу ты получишь после оплаты. Её можно читать в приложении и в браузере по личной ссылке из письма.',
    builder:
      'В цену входит и «Персональный план» в приложении. По результатам твоих тестов он распишет тренировки с весами и датами.',
    contents: 'Что есть в полной программе',
    buy: 'Купить программу',
    checkout: `/ru/checkout.html?product=${PRODUCT}`,
  },
};

function part(text, pattern, what) {
  const match = text.match(pattern);
  if (!match) throw new Error(`The program changed shape: ${what}`);
  return match;
}
const plain = (markup) =>
  markup.replace(/<[^>]+>/g, '').replace(/\s+/g, ' ').trim();

export function buildPreview(html, page) {
  const main = part(html, /<main\b[^>]*>([\s\S]*)<\/main>/, 'main');
  const sections = [
    ...main[1].matchAll(/<section id="([^"]+)"[^>]*>([\s\S]*?)<\/section>/g),
  ];
  const free = sections.find(([, id]) => id === FREE_CHAPTER);
  if (!free || sections.length !== 15) {
    throw new Error(`The program changed shape: ${sections.length} chapters`);
  }
  const heading = part(html, /<h1\b[\s\S]*?<\/h1>/, 'h1')[0];
  const contents = sections
    .map(([, id, body]) => {
      const title = plain(part(body, /<h2\b[^>]*>([\s\S]*?)<\/h2>/, id)[1]);
      const parts = [...body.matchAll(/<h3 [^>]*>([\s\S]*?)<\/h3>/g)]
        .map((match) => plain(match[1]))
        .filter((text) => /^(\d|[A-F])\.\d+ /.test(text));
      // The free chapter links here by the ids of the paid ones.
      const anchor = id === FREE_CHAPTER ? '' : ` id="${id}"`;
      return `<li${anchor}><strong>${title}</strong><ul class="list-disc pl-space-lg text-on-surface-variant">${parts
        .map((text) => `<li>${text}</li>`)
        .join('')}</ul></li>`;
    })
    .join('\n');
  const buy = `<p><a class="inline-flex items-center justify-center bg-primary-container text-on-primary font-label-caps text-label-caps uppercase px-space-lg py-space-sm rounded hover:bg-primary transition-all" href="${page.checkout}">${page.buy}</a></p>`;
  const link =
    'class="font-label-caps text-label-caps uppercase tracking-widest text-primary"';
  const preview = `<main class="w-full bg-surface min-h-screen">
<div class="w-full max-w-7xl mx-auto px-space-lg lg:px-margin py-space-xl flex flex-col gap-space-xl">
<header class="flex flex-col gap-space-md max-w-4xl">
<div class="flex items-center gap-space-lg"><a ${link} href="${page.home}">${page.back}</a><a ${link} href="${page.other.url}" hreflang="${page.other.lang}">${page.other.label}</a></div>
${heading}
<p class="font-body-lg text-body-lg text-on-surface-variant">${page.note}</p>
<p class="font-body-lg text-body-lg text-on-surface-variant">${page.builder}</p>
${buy}
</header>
${free[0]}
<section id="obsah" class="scroll-mt-24 flex flex-col gap-space-md max-w-4xl">
<h2 class="font-headline-sm text-headline-sm uppercase text-on-surface">${page.contents}</h2>
<ul class="flex flex-col gap-space-md">
${contents}
</ul>
${buy}
</section>
</div>
</main>`;
  const sources = [...html.matchAll(/<script>[\s\S]*?<\/script>/g)]
    .map(([script]) => script)
    .filter((script) => script.includes('.source-label'));
  const head = html
    .slice(0, html.indexOf('</head>'))
    .replace(
      /<title>[\s\S]*?<\/title>/,
      `<title>${page.title}</title>\n  <meta name="description" content="${page.description}">`,
    );
  const body = part(html, /<body\b[^>]*>/, 'body')[0];
  // Marks of the latest edit are for the author.
  const text = preview.replace(/ ai-change(?=")|(?<=class=")ai-change(?=")/g, '');
  return `${head}</head>\n\n${body}\n${text}\n${sources.join('\n')}\n</body>\n\n</html>\n`;
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const output = process.argv[2];
  if (!output) {
    console.error('Usage: build-plan-preview.mjs OUTPUT_DIR');
    process.exit(1);
  }
  for (const [name, page] of Object.entries(PAGES)) {
    const target = join(output, name);
    mkdirSync(dirname(target), { recursive: true });
    writeFileSync(
      target,
      buildPreview(readFileSync(join(site, name), 'utf8'), page),
    );
    console.log(target);
  }
}
