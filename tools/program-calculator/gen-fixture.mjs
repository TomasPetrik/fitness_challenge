#!/usr/bin/env node
// Runs the calculator script from plan-profesional-2.html against a set of
// inputs and stores its tables as numbers. The Dart test compares
// calculateProgram with this file. Run again after a formula changes in HTML.
//
//   node tools/program-calculator/gen-fixture.mjs           write the fixture
//   node tools/program-calculator/gen-fixture.mjs --check   fail when stale

import { readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import vm from 'node:vm';

const root = new URL('../../', import.meta.url);
const htmlPath = new URL('apps/marketing/plan-profesional-2.html', root);
const fixturePath = new URL(
  'apps/mobile/test/fixtures/program_calculator.json',
  root,
);

const html = readFileSync(htmlPath, 'utf8');
const script = [...html.matchAll(/<script>([\s\S]*?)<\/script>/g)]
  .map((match) => match[1])
  .find((source) => source.includes('#plan-months button'));
if (!script) throw new Error('Calculator script not found in the HTML.');

const EXERCISES = {
  Zhyby: 'pullUp',
  'Drep s príťahom': 'squat',
  Dipy: 'dip',
  Výpady: 'lunge',
  'Zdvihy nôh k hrazde': 'legRaise',
  'Angličáky s jednoručkami': 'burpee',
  'Kettlebell Snatches': 'burpee',
  'Kettlebell Swings': 'burpee',
};
const CHANGES = {
  Štart: 'start',
  'Dlhší blok o 1 min, opakovania držíš': 'longerBlock',
  'Viac opakovaní, blok rovnaký': 'moreReps',
};

function required(value, what) {
  if (value === undefined || value === null || Number.isNaN(value)) {
    throw new Error(`The HTML output changed shape: ${what}`);
  }
  return value;
}
const exercise = (name) => required(EXERCISES[name], `exercise "${name}"`);
function seconds(clock) {
  const [minutes, rest] = clock.split(':').map(Number);
  return required(minutes * 60 + rest, `clock "${clock}"`);
}
const leading = (text) => required(Number.parseFloat(text), `number "${text}"`);

/** Default, min and max of every form control, read from the markup. */
function readControls() {
  const controls = {};
  for (const [tag, id] of html.matchAll(/<input id="(plan-[\w-]+)"[^>]*>/g)) {
    const attribute = (name) => tag.match(new RegExp(` ${name}="([^"]*)"`))?.[1];
    controls[id] = {
      value: attribute('value'),
      min: attribute('min'),
      max: attribute('max'),
    };
  }
  for (const [, id, body] of html.matchAll(
    /<select id="(plan-[\w-]+)">([\s\S]*?)<\/select>/g,
  )) {
    const options = [...body.matchAll(/<option value="([^"]+)"( selected)?/g)];
    const chosen = options.find((option) => option[2]) ?? options[0];
    controls[id] = { value: chosen[1] };
  }
  return controls;
}
const controls = readControls();
const defaultMonths = Number(
  required(
    html.match(/data-months="(\d)" aria-pressed="true"/)?.[1],
    'default length',
  ),
);
const defaults = Object.fromEntries(
  Object.entries(controls).map(([id, control]) => [id, control.value]),
);

/** Runs the untouched page script with just enough DOM around it. */
function runPage(months, values) {
  const elements = new Map();
  const element = (id) => {
    if (!elements.has(id)) {
      elements.set(id, {
        value: values[id] ?? '',
        textContent: '',
        innerHTML: '',
        hidden: false,
        addEventListener() {},
      });
    }
    return elements.get(id);
  };
  // The page offers whole months. Its formulas take any number of weeks, so
  // 1.25 stands for a button with five weeks.
  const lengths = [1, 2, 3, 4];
  if (!lengths.includes(months)) lengths.push(months);
  const buttons = lengths.map((value) => ({
    getAttribute: () => String(value),
    setAttribute() {},
    addEventListener(_, listener) {
      this.click = listener;
    },
  }));
  const document = {
    getElementById: element,
    querySelectorAll: (selector) =>
      selector === '#plan-months button' ? buttons : [],
  };
  vm.runInNewContext(script, { document });
  buttons[lengths.indexOf(months)].click();
  return elements;
}

function tables(markup) {
  return [...markup.matchAll(/<table[\s\S]*?<\/table>/g)].map(([table]) => ({
    head: [...table.matchAll(/<th>(.*?)<\/th>/g)].map((cell) => cell[1]),
    rows: [...table.matchAll(/<tr>(<td[\s\S]*?)<\/tr>/g)].map((row) =>
      [...row[1].matchAll(/<td[^>]*>(.*?)<\/td>/g)].map((cell) => cell[1]),
    ),
  }));
}

function readSchedule(elements) {
  const table = (id, index = 0) => tables(elements.get(id).innerHTML)[index];
  const strength = table('plan-strength');
  const hasPhase = strength.head[1] === 'Fáza';
  const firstLoad = hasPhase ? 2 : 1;
  const oneRepMax = ['pull', 'dip', 'dl', 'squat'].map((lift) => {
    const text = elements.get(`plan-out-${lift}`)?.textContent ?? '';
    return text ? leading(text.replace('→ 1RM ≈ ', '')) : null;
  });
  const emomStart = ['pu', 'dip', 'dp', 'sq', 'ttb', 'lun'].map((key) => {
    const text = elements.get(`plan-start-${key}`).textContent;
    if (text.includes('podľa výkonu')) return null;
    return Number(required(text.match(/: (\d+) za minútu$/)?.[1], text));
  });
  const emomWeeks = table('plan-emom').rows;
  const sim = table('plan-sim').rows;
  const speed = table('plan-speed').rows;
  const sprint = table('plan-sprint').rows;
  const tempo = table('plan-tempo').rows;
  const loads = table('plan-emom', 1).rows.map((row) => row[1]);
  const isGold = loads[0] === 'vlastná váha';
  return {
    oneRepMax,
    // pull-up, dip, burpee, squat, leg raise, lunge
    emomStart,
    // week, strength phase, deload, loads in kg
    strength: strength.rows.map((row) => [
      Number(row[0]),
      hasPhase && row[1] === 'Silová',
      row.at(-1).includes('odľahčenie'),
      row.slice(firstLoad, -1).map(leading),
    ]),
    // plate, dumbbell, kettlebell, bar
    goldLoads: isGold
      ? [loads[3], loads[1], loads[4], loads[5]].map((text) =>
          leading(text.replace(/^\D+/, '')),
        )
      : null,
    complex: sim.map((row, index) => {
      const emom = emomWeeks[index];
      return {
        week: Number(row[0]),
        exercises: row[2].split(' → ').map(exercise),
        exerciseCount: Number(row[1]),
        workSeconds: seconds(row[3]),
        emom: emom[1].split(' · ').map((entry) => {
          const [, name, reps] = entry.match(/^(.*) (\d+|\(podľa výkonu\))$/);
          return [exercise(name), reps.startsWith('(') ? null : Number(reps)];
        }),
        blockMinutes: leading(emom[2]),
        totalMinutes: leading(emom[3]),
        change: required(CHANGES[emom[4].split(';')[0]], 'EMOM change'),
        addedExercise: emom[4].includes('pribudol cvik'),
        speedFit: speed[index].slice(1).map(Number),
        // window, work, rest in seconds, count
        sprint: [
          seconds(sprint[index][1]),
          leading(sprint[index][2]),
          seconds(sprint[index][3]),
          Number(sprint[index][4]),
        ],
        tempo: [
          seconds(tempo[index][2]),
          leading(tempo[index][1]),
          seconds(tempo[index][3]),
          Number(tempo[index][4]),
        ],
      };
    }),
  };
}

const MAXES = ['plan-max-pull', 'plan-max-dip', 'plan-max-dl', 'plan-max-squat'];
const TEST_REPS = [
  'plan-reps-pull',
  'plan-reps-dip',
  'plan-reps-dl',
  'plan-reps-squat',
];
const EMOM = [
  'plan-pull-reps',
  'plan-dip-reps',
  'plan-dp',
  'plan-sq',
  'plan-ttb',
  'plan-lunge',
];
const VERIFIED = [
  'plan-ver-pu',
  'plan-ver-dip',
  'plan-ver-dp',
  'plan-ver-sq',
  'plan-ver-ttb',
  'plan-ver-lun',
];
const fill = (ids, values) =>
  Object.fromEntries(ids.map((id, index) => [id, values[index]]));

function buildCases() {
  const cases = [];
  const add = (totalMonths, overrides) => {
    const values = { ...defaults, ...overrides };
    if (totalMonths >= 4) values['plan-extra'] = totalMonths;
    cases.push({ totalMonths, values });
  };
  const everyLength = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12];
  for (const totalMonths of everyLength) {
    for (const disc of ['g', 's', 'b']) {
      for (const mode of ['1rm', 'rm']) {
        add(totalMonths, {
          'plan-disc': disc,
          'plan-mode': mode,
          'plan-sex': disc === 's' ? 'f' : 'm',
        });
      }
    }
  }
  const edges = [
    { 'plan-sex': 'f' },
    { ...fill(MAXES, [0, 0, 0, 0]), 'plan-bw': 30 },
    { ...fill(MAXES, [0, 0, 0, 0]), 'plan-mode': 'rm' },
    { ...fill(MAXES, [300, 300, 500, 500]), 'plan-bw': 250 },
    fill(EMOM, [1, 1, 1, 1, 1, 1]),
    fill(EMOM, [99, 99, 99, 99, 99, 99]),
    // Results that do not divide evenly, then 30 pull-ups.
    fill(EMOM, [2, 14, 3, 29, 23, 26]),
    fill(EMOM, [30, 45, 24, 60, 40, 51]),
    // Verified counts: lower, higher than calculated, and left out.
    {
      ...fill(EMOM, [30, 45, 24, 60, 40, 51]),
      ...fill(VERIFIED, [7, 99, 3, '', 1, 0]),
    },
    // Outside the form limits: the script clamps these itself.
    fill(EMOM, [0, 200, 150, 0, 200, 100]),
    { 'plan-mode': 'rm', ...fill(TEST_REPS, [1, 10, 1, 10]) },
    { 'plan-mode': 'rm', ...fill(TEST_REPS, [0, 99, 0, 99]) },
    // Loads that land exactly between two plates.
    { 'plan-bw': 81.25, ...fill(MAXES, [43.75, 62.5, 126.5625, 101.5625]) },
    { 'plan-bw': 72.3, ...fill(MAXES, [17.7, 33.3, 141.1, 99.9]) },
  ];
  for (const totalMonths of [1, 2, 3, 4, 12]) {
    for (const edge of edges) add(totalMonths, edge);
  }
  // Lengths between the months, for an end date chosen in the app.
  for (const weeks of [5, 6, 7, 9, 10, 11]) {
    for (const disc of ['g', 's', 'b']) add(weeks / 4, { 'plan-disc': disc });
  }
  // Fixed seed, so the same HTML always gives the same file.
  let state = 20261224;
  const random = (low, high) => {
    state = (state * 1103515245 + 12345) % 2147483648;
    return low + Math.floor((state / 2147483648) * (high - low + 1));
  };
  for (let index = 0; index < 60; index++) {
    add(random(1, 12), {
      'plan-disc': 'gsb'[random(0, 2)],
      'plan-sex': 'mf'[random(0, 1)],
      'plan-mode': random(0, 1) ? 'rm' : '1rm',
      'plan-bw': random(80, 280) / 2,
      ...fill(MAXES, [
        random(0, 200) / 2,
        random(0, 300) / 2,
        random(0, 600) / 2,
        random(0, 600) / 2,
      ]),
      ...fill(TEST_REPS, [
        random(1, 10),
        random(1, 10),
        random(1, 10),
        random(1, 10),
      ]),
      ...fill(EMOM, [
        random(1, 40),
        random(1, 60),
        random(1, 30),
        random(1, 60),
        random(1, 50),
        random(1, 60),
      ]),
      ...fill(
        VERIFIED,
        VERIFIED.map(() => (random(0, 1) ? random(1, 15) : '')),
      ),
    });
  }
  return cases;
}

function namedInputs({ totalMonths, values }) {
  const numbers = (ids) => ids.map((id) => Number(values[id]));
  return {
    totalMonths,
    level: { g: 'gold', s: 'silver', b: 'bronze' }[values['plan-disc']],
    sex: { m: 'male', f: 'female' }[values['plan-sex']],
    bodyWeightKg: Number(values['plan-bw']),
    fromTest: values['plan-mode'] === 'rm',
    // pull-up, dip, deadlift, squat
    maxKg: numbers(MAXES),
    testReps: numbers(TEST_REPS),
    // pull-up, dip, burpee, squat, leg raise, lunge
    enduranceTests: numbers(EMOM),
    // Same order, null when left empty.
    verifiedStarts: VERIFIED.map((id) =>
      values[id] ? Number(values[id]) : null,
    ),
  };
}

const limits = (id) => [Number(controls[id].min), Number(controls[id].max)];
const lines = buildCases().map((item) =>
  JSON.stringify({
    inputs: namedInputs(item),
    expected: readSchedule(
      runPage(Math.min(item.totalMonths, 4), item.values),
    ),
  }),
);
const output = `{
"source": "apps/marketing/plan-profesional-2.html",
"generator": "tools/program-calculator/gen-fixture.mjs",
"defaults": ${JSON.stringify(namedInputs({ totalMonths: defaultMonths, values: defaults }))},
"enduranceTestLimits": ${JSON.stringify(EMOM.map(limits))},
"testRepsLimits": ${JSON.stringify(TEST_REPS.map(limits))},
"totalMonthsLimits": ${JSON.stringify(limits('plan-extra'))},
"minimumBodyWeightKg": ${Number(controls['plan-bw'].min)},
"cases": [
${lines.join(',\n')}
]
}
`;

if (process.argv.includes('--check')) {
  let current = '';
  try {
    current = readFileSync(fixturePath, 'utf8');
  } catch {
    // Missing counts as stale.
  }
  if (current !== output) {
    console.error('Fixture is stale. Run gen-fixture.mjs without --check.');
    process.exit(1);
  }
  console.log(`Fixture matches the HTML (${lines.length} cases).`);
} else {
  writeFileSync(fixturePath, output);
  console.log(`${lines.length} cases → ${fileURLToPath(fixturePath)}`);
}
