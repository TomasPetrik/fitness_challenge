# Web plan — training programs site

Plan for the website where people find a training plan, pay once, and download it. The site explains and sells. The mobile app is where a session is timed, logged, and measured.

This plan is extracted from the product notes and from the web-related parts of the technical plans. It does not add exercises, prices, FAQ answers, or program packaging that those documents leave open.

Sources:

| Source | What it contributes |
| --- | --- |
| [01-vizia-a-produkty.md](../01-vizia-a-produkty.md) | What the website is, who it is for, how it should speak |
| [02-discipliny.md](../02-discipliny.md) | The two disciplines a plan is built around |
| [03-treningovy-system.md](../03-treningovy-system.md) | Test frequency and the four training types inside a plan |
| [05-web-a-pdf-plany.md](../05-web-a-pdf-plany.md) | Purchase, download, and what belongs in the PDF |
| [06-znacka-a-otvorene-otazky.md](../06-znacka-a-otvorene-otazky.md) | Name risk and facts that are still open |
| [1_development_plan.md](../1_development_plan.md) | Website, admin, Stripe, PDF engine, launch |
| [2_mobile_app_specific_plan.md](../2_mobile_app_specific_plan.md) | Shared backend and where the Next.js app sits next to Flutter |

Where the technical plan and the product notes disagree, section 9 keeps the product notes as the decision and lists the technical-plan items as unconfirmed.

---

## 1. Role of the website

Two products, one system:

1. **Website.** A person arrives, pays once, downloads a training plan, and trains from it.
2. **Mobile app.** The downloaded plan is carried out there: exercises on screen, timer, rep log, progress, heart-rate sensor.

The plan is a one-time purchase. It is not a subscription and it is not a series of drops tied to an account. An account still exists, because the buyer has to be able to pay, get a receipt, and download the file again. The account holds the purchase. It does not drip new training weeks.

The PDF gives understanding and concrete examples. The app leads the session and records it. The website does not become a workout logger, a timer, or a heart-rate display.

---

## 2. What the first site sells

Everything on sale is individual. Pairs and teams stay in the author’s introduction only.

Two disciplines:

### Fitness Challenge Individual

A strength-endurance test. Six exercises. Each exercise is a work interval followed by a rest. Rest is counted between exercises only, so the full test is **22 minutes**: 6 × 2 minutes of work and 5 × 2 minutes of rest.

| Level | What is known |
| --- | --- |
| Gold | The six hardest exercises. The author has won this level three times. |
| Silver | Six exercises, easier than Gold. |
| Bronze | Six exercises, easier than Silver. |

Exercise names, loads, and movement standards are not in the source notes. The site and the PDF must explain them once the author supplies them. Until then, level pages describe the format and say the standards are part of the plan, without inventing the movements.

Full two-minute intervals are the target, not the starting point. The plan teaches this ladder:

| Step | Work | Rest | Whole simulation |
| --- | --- | --- | --- |
| 1 | 1:00 | 1:00 | 11 minutes |
| 2 | 1:15 | 1:15 | — |
| 3 | 1:30 | 1:30 | — |
| 4 | 1:40 | 1:40 | — |
| 5 | 1:50 | 1:50 | — |
| 6 | 2:00 | 2:00 | 22 minutes |

Shorter simulations are complete sessions. The recommended test frequency is **once a week or twice a month**, with the reason that full two-minute rounds are too hard to be the only mode. That recommendation belongs in the plan.

### Individual Speed Fit

A speed test. Three stations, 10 repetitions each, as fast as possible. The result is the time from start to stop. The phone is both the start and the finish.

Course the app draws:

1. Start at the burpees, 2 m from the phone. Do 10 burpees with dumbbells in every position.
2. Run 2 m to the bar and do 10 pull-ups with the whole body.
3. Run 15 m to the lunges. Do 10 lunges with the barbell on the back. The map shows the same 15 m back toward the bar.
4. Run 2 m back to the phone and press stop. That time is the result.

The author’s 2026 world record, Santa Susanna, Spain: **1:01.98**. Use it as the author’s result, not as a target printed as if it were a standard.

| Station | Movement | Load |
| --- | --- | --- |
| A | Burpees, 2 m from the phone. Dumbbells stay in the hands in every position. One rep from the transcript: down, stand, press the dumbbells overhead, and repeat. | Men 15 kg dumbbells, women 10 kg. 10 reps. |
| B | Pull-ups, 2 m from A, with the whole body. Strict standard from the transcript: jump to the bar, arms fully straight at the bottom, chin above the bar at the top, then drop and sprint on. | 10 reps. |
| C | Lunges, 15 m from B. Lift the bar from the floor onto the back, lunge, then run the last 2 m to the phone and stop. | Men 50 kg, women 30 kg. 10 reps. |

### What sits inside a plan, around the test

Four training types. Exact sets, loads, and sample weeks are not written yet. The site may describe the structure. It must not publish invented numbers.

| Type | What the plan can already say | Still missing from the author |
| --- | --- | --- |
| Strength | One strength session per week. Recommended exercises, each with alternatives. | The exercise list and the alternatives. |
| EMOM | Usually all six exercises of the chosen level. The last set uses a higher rep count, or goes to max. | The exact session, including that last set. Do not print a finished number. |
| Competition simulation | The ladder above, as the third training type. | The ladder written as a concrete plan, not only a list of times. |
| Cardio, intervals, mobility | A lighter block beside the heavy strength work: cardio, stretching, mobility, and intervals when the strength pieces outrun the breathing. Tools named: bike and rowing. Intervals are meant to be tracked. | The protocol: interval length, intensity, progression, and what stretching and mobility to do, and when. Do not invent this protocol. |

---

## 3. PDF: the file the customer downloads

The open question in the source was whether the PDF holds everything or the base and the principles. The lean is the second. The PDF explains and shows. The app then runs the session.

The PDF includes:

- the principles of the method,
- examples of how a person should train,
- the exercises in pictures,
- the rules and standards for Gold, Silver, and Bronze,
- the standards of the three Speed Fit stations,
- the recommended test frequency and why full two-minute rounds are not done every session.

The PDF does not include a paper replacement for the session log or for heart rate. Progress sheets that ask the buyer to track reps, pace, volume, and pulse in the file work against that split. Leave logging to the app.

A finished PDF also needs a cover, the program name and version, a weekly outline once the author has written one, exercise order, rest, and short training notes. Sets and loads appear only where the author has specified them.

Every published program has a version (`1.0`, `1.1`, `2.0`). A purchase points at one version. Editing the live program later does not rewrite the file a customer already bought. A new version is generated and published on purpose. Customers who bought an older version keep that file. An update policy, if the author wants buyers to receive later versions, has to be written down before it is implemented.

Page format is A4. Typography, page breaks, and images stay consistent across programs. Pictures are used only with a known right to use them.

The technical plan also lists separate PDF templates for a generic running program, a generic strength program, and a generic conditioning program. Those templates are out of the first site. The first site has one plan template for this method.

---

## 4. How the site speaks

Copy on the site should carry this, in the author’s voice once it is actually written:

- This way of training is different from what a person has usually done. It is complex, very hard, and built on exercises that grind.
- The result to aim at is exceptional performance and an exceptional physique.
- Someone who wants to compete can contact the author, who will say where to register. The site does not publish its own competition calendar.

FAQ questions are not written. The direction of the answer is the same three points. Build the FAQ section so copy can be dropped in. Do not draft fake questions and treat them as the author’s.

Until the name is checked, public text must not say that the product is the official competition, the official method, or the author’s own championship. See section 6.

Equipment and supplement sales are not part of the site. A later page may recommend equipment that fits the training. That recommendation is not decided, and it is not a shop.

---

## 5. Pages

### Public

| Page | Job | Content that already exists |
| --- | --- | --- |
| Home | Explain the offer and lead to the plans | Author, two disciplines, one-time download, app as the place to train, contact for competitions |
| Method | Explain the system without pretending the sample week exists | Test versus training, frequency, four training types, the time ladder, the three measurements the app will keep (speed, volume, pulse) |
| Plans | List what can be bought | Only programs the author has published. Empty state until the first program exists |
| Plan detail | Sell one program | Description, who it is for (individual), level or discipline, what the PDF contains, what the app will do with it, equipment that is actually known, price, preview of principles rather than the full file |
| About | Who built it | Slovak author. Three world titles and three world records in Fitness Challenge. Two individual titles. One mixed-pair title with Elena Masaryková, as biography only. Speed Fit record 1:01.98, Santa Susanna, 2026 |
| Contact | Competition advice and ordinary contact | A form or a published address. The promise is advice on where to register, not a coaching inbox with a response-time guarantee |
| FAQ | Hold the author’s answers | Structure only, until the author writes them |
| Privacy, terms, refunds | Required to take payment | Legal text has to be written or reviewed before launch. It is not in the product notes |

Home sections from the technical plan that match this product: hero, what the buyer gets, how purchase and download work, the programs, a short method block, pricing once a price exists, FAQ, contact, footer.

Testimonials are listed in the technical plan and nowhere in the product notes. Leave them out until real ones exist.

### Account

- Register, log in, log out
- Password recovery and email verification
- Profile
- Purchased programs and the version that was bought
- Download the PDF again
- Purchase history and receipt
- Export and delete the account (the author sells from Slovakia; a paid account needs this)

There is no premium-status screen in the first site. See section 9.

### Admin

The owner publishes a program without a code change.

- Create, edit, duplicate, archive, publish, and unpublish a program
- Set the price
- Keep program versions
- Build weeks, sessions, exercise order, rest, and instructions
- Attach a picture, and a video reference when a clip exists
- Reuse an exercise across programs
- Generate, preview, publish, regenerate, and download a PDF for a version
- Find a customer, see purchases and entitlements
- Grant or revoke access, with an audit record of who did it and why

Sets, reps, loads, and intensities are fields in the admin. They stay empty until the author fills them. The admin must not ship with sample numbers presented as the method.

---

## 6. Name, domain, and claims

The author wants the site to be about Fitness Challenge, and also wants to avoid looking like he took over someone else’s business or method.

His working view is that Fitness Challenge is a type of training rather than a brand in the CrossFit sense, and that an app challengers use should be allowed to say the name. He also says this has to be checked, because it may be a protected brand.

Before the name is used on a domain, in the logo, or in ads, check:

- whether „Fitness Challenge“ is a protected mark, and in which countries,
- whether the name, the format, or the standards have terms of use,
- how the site’s own training plans stay distinct from the competition organizer,
- whether Speed Fit carries the same naming risk.

The public site uses **vorkaut.com**, which the author already owns at Websupport. That name does not say Fitness Challenge, so the trademark check does not block this domain. It still blocks ads and sentences that present the product as the official competition or the official method.

Until that check is done, the public wording stays descriptive: a training plan and an app for this individual strength-endurance format and for Individual Speed Fit, written by someone who competes in it.

---

## 7. Outside the website

These stay out of the first site. Some are reserved for the app, some are undecided, some are refused.

| Topic | Where it belongs |
| --- | --- |
| Timer, work/rest display, rep entry during a session | App |
| Progress, speed, volume, pulse, interval log | App |
| Bluetooth heart rate, Garmin, Polar | App, and only after a real device test. The site must not promise support |
| Sharing results | Undecided. Not in the first release of either product |
| Pairs and teams | Not a product. Biography only |
| Calisthenics or a general workout library | Later, if ever. The site stays on this method |
| Selling supplements or belts | Not for sale. A recommendation is undecided |
| Monthly or annual membership | In the technical plan only. The product notes say one-time payment. See section 9 |
| A second copy of the workout logger on the web | Not part of this plan |

The website purchase still writes an entitlement the app can read later: this user owns this program version. The site does not implement the session.

---

## 8. Payments and access

First release: one-time payment for one program.

- Stripe Checkout on the website
- Stripe webhooks
- The server confirms the payment. The success page alone never unlocks the file
- A payment record and an entitlement are separate rows
- The entitlement grants the purchased program and its PDF
- The same entitlement is what the app will later treat as ownership
- A refund or a cancellation revokes that entitlement
- A repeated webhook does not create a second entitlement
- The buyer can return and download the file they still own

Receipts follow what Stripe and local rules require. The refund page matches the real policy before the first charge.

Prices are not in the source notes. The admin can store a price. No public price is invented here.

---

## 9. Items in the technical plan that are not product decisions

[1_development_plan.md](../1_development_plan.md) describes a broader SaaS than the voice report. These items stay out of the first website until the author explicitly accepts them:

| Technical-plan item | Why it waits |
| --- | --- |
| Premium subscription, monthly and annual | The product notes say the plan is a one-time purchase, not a subscription and not a series tied to an account |
| Premium catalogue, exclusive programs, advanced stats as a membership | Same decision |
| Subscription renewal mail, failed-renewal handling, grace period | Depends on the subscription decision |
| Testimonials on the home page | No testimonials were given |
| Progress-tracking sheets inside the PDF | The PDF is for principles, examples, pictures, and standards. Logging belongs to the app |
| PDF templates for running, generic strength, and generic conditioning | The product is this method only |
| „Premium status“ in the customer account | Nothing to show until a subscription exists |

If a subscription is added later, it uses the same entitlement table. Expiry removes subscription access and leaves one-time purchases in place under their own terms. That rule is recorded so a later decision does not fork the data model. It is not a feature of the first site.

---

## 10. Technology

From the technical plan, web slice only:

| Layer | Choice |
| --- | --- |
| Site | Next.js, React, TypeScript |
| UI | Tailwind CSS, shadcn/ui |
| Backend | Supabase: Postgres, Auth, Storage, Row Level Security. Edge Functions where a webhook or PDF job needs them |
| Payments | Stripe Checkout and webhooks, verified on the server |
| PDF | HTML/CSS template, rendered on the server, stored, served through a short-lived download link |
| Hosting | The Next.js site runs on the owner's Hostinger VPS `72.61.158.103` (`srv1261775.hstgr.cloud`). Supabase stays the database and file store. The domain stays at Websupport; only the web A records move. |
| Video | Optional on the exercise record. Playback of a session is an app concern. The site only needs pictures for the PDF and for the plan preview |

The mobile plan places this app at `apps/web` beside the Flutter app, with shared types and one Supabase project. The repository today is the Flutter project at the root. The first web milestone is a Next.js app wired to that same backend shape. Moving the Flutter code into `apps/mobile` can happen when the repo is split. It is not required to design the pages.

Environments: local, staging, production. Secrets stay in the host’s environment, never in the client bundle and never in a committed `.env`.

### Domain and VPS

Checked on 28 Nov 2026, after the DNS change:

- `vorkaut.com` and `www.vorkaut.com` resolve to `72.61.158.103`. Their Websupport `AAAA` records are gone. Nameservers stay at Websupport.
- Mail stays on Websupport. `MX` still points at `mailin1.vorkaut.com` and `mailin2.vorkaut.com`.
- The VPS also serves RadarCut. `vorkaut.com` has its own Apache vhost and its own certificate, so the two sites do not share a name.
- The first public page is a static file at `web/index.html`, served from `/var/www/vorkaut` on the VPS. It is the introduction, not the shop. The Next.js app replaces it later.

A later name such as `app.vorkaut.com` needs its own A record to this VPS. The wildcard `*.vorkaut.com` does not have to be deleted for that. `NS`, `MX`, `TXT`, and the mail host records stay as they are.

---

## 11. Data the website needs

Shared with the rest of the platform. UUID primary keys, foreign keys, indexes, Row Level Security.

| Entity | Website use |
| --- | --- |
| users, profiles | Account |
| products | The thing with a price |
| training_programs, training_program_versions | What is published, and the frozen version a purchase refers to |
| training_weeks, training_sessions, exercises, program_exercises | The structure the PDF is rendered from |
| exercise images | PDF and plan preview |
| purchases | Payment facts |
| entitlements | What the user may download, and what the app may open later |
| generated_pdfs | File, version, storage path |
| admin audit log | Grants, revokes, publishes |

A customer can read their own profile, purchases, entitlements, and PDF links. An administrator can manage programs and customers. Storage rules follow the same split: a PDF is not a public URL.

`subscriptions` exists in the technical plan’s entity list. Add the table only when section 9 is decided. Do not build the first checkout on it.

Workout history, heart-rate records, and connected devices belong to the app. The website does not write them.

---

## 12. Build order

Each phase is a set of small tasks. A phase is done when its checks pass. Content the author has not written is not filled in to make a page look finished.

### Phase 0 — Foundation

- Next.js app, TypeScript, Tailwind, shadcn/ui
- Supabase project, migration path, Auth, Storage, RLS baseline
- Local / staging / production env split
- Error logging
- A place for architecture notes under `docs/web` as decisions are made

Checks: the app runs locally, a migration applies, a user can sign in, secrets are not in the client.

### Phase 1 — Public site without checkout

- Home, method, about, contact, FAQ shell, privacy / terms / refunds shells
- Plans list and plan detail, reading published programs
- Responsive layout
- Metadata, sitemap, robots.txt, Open Graph, basic structured data
- Served later from the VPS in section 10. DNS for `vorkaut.com` stays on Websupport until that vhost and certificate exist.

Checks: every page above renders, unpublished programs stay hidden, copy does not claim an official championship or a working heart-rate integration.

### Phase 2 — Account

- Register, verify email, log in, log out, reset password
- Profile edit
- Export and delete account

Checks: a user sees only their own row. Delete removes their access to stored files.

### Phase 3 — Admin and program structure

- Role: administrator
- Program CRUD, publish state, versions
- Weeks, sessions, exercises, order, rest, instructions, pictures
- Exercise reuse

Checks: the owner can build a program and publish it with no code change. A new version does not alter the previous version’s stored content.

### Phase 4 — One-time payment

- Stripe Checkout for a published program
- Webhook creates the purchase and the entitlement
- Failed payment leaves the program locked
- Refund revokes the entitlement
- Duplicate events are ignored
- Account shows purchase history

Checks: paying in Stripe test mode unlocks that program version only. The success URL without a webhook does not unlock it. A second delivery of the same event does not create a second grant.

### Phase 5 — PDF

- One template for this method: cover, principles, examples, pictured exercises, standards, test frequency, version
- Generate, preview, publish, regenerate on purpose
- Customer downloads through a short-lived link
- The purchase record stores the version it bought

Checks: the same version renders the same file. An edit to the draft does not change a PDF already sold. A user without the entitlement receives no file.

### Phase 6 — Real programs

Blocked on the author, not on engineering. Publish only after section 13 is filled for that program.

- Fitness Challenge plan content for the levels he wants to sell
- Speed Fit standards for the course: burpees 2 m from the phone, 2 m to pull-ups, 15 m to lunges, then 2 m back to the phone
- Simulation written as a plan
- Strength, EMOM, and the lighter block, each only as far as he has specified

Checks: a stranger can read the public page, pay in test mode, and download a PDF that matches the admin record of that version. No field contains a number the author did not supply.

### Phase 7 — Launch

- Point `vorkaut.com` and `www` at the VPS with the A records in section 10, after the vhost exists. Remove the Websupport `AAAA` records in the same edit. Leave mail records as they are.
- TLS certificate for `vorkaut.com` and `www.vorkaut.com` on the VPS. The existing certificate is for `radarcut.com` and does not cover this domain.
- Analytics and cookie consent
- Privacy policy, terms, refund policy, ready for a real charge
- Production database backups, error tracking, logs
- A way for a buyer to get help

Checks: a real card can buy a program, the webhook is verified, the PDF downloads, and the live pages still avoid the claims in section 6.

The app can ship later. The launch copy sells the PDF that exists. It mentions the app as the place where the session will be timed and logged, and it names app features only when those features are actually available.

---

## 13. Content the author still has to supply

Engineering can build the shell without these. A real plan cannot be published without them.

- Exercise standards written for the PDF (the app already names the Gold, Silver, and Bronze movements)
- Exact EMOM, including the last set
- Stretching and mobility: which movements, and in what order

Strength, the simulation ladders, the interval protocol, and the 2-, 4-, and 6-month example grids are drafted in `docs/03-treningovy-system.md` and `docs/07-priklady-planov.md`. Use those numbers. Do not replace them with a smoother ladder.
- Official name of the first Speed Fit station
- Which programs are separate products (one combined plan, one plan per discipline, or one plan per level) and what each costs
- FAQ
- Whether buyers of a version later receive updates
- Trademark result before the final domain and ads
- Legal text for privacy, terms, and refunds

---

## 14. Rules while building the site

1. Keep the product notes ahead of the generic SaaS plan when they conflict. Section 9 is the list.
2. Do not invent exercises, loads, reps, intervals, prices, testimonials, or FAQ answers.
3. Do not mark heart rate, Garmin, or Polar as available.
4. Do not unlock a PDF from the browser’s success page.
5. Do not store payment state only in the client.
6. Do not overwrite a published program version.
7. Do not put secrets in the Next.js client bundle.
8. Do not bypass Row Level Security.
9. Keep the web entitlement meaning the same as the one the app will read.
10. A page is finished when its phase checks pass, not when the layout looks complete.
