# Web a tréningové plány

Web predáva **prístup k tréningovému plánu**. Má dve oddelené časti:

- **Tréningový program** je teória na čítanie. Je v appke a po nákupe na webe aj v prehliadači cez osobný odkaz z e-mailu. PDF príde neskôr.
- **Plán na mieru** je rozpis tréningov s váhami a dátumami, ktorý appka zostaví z výsledkov testov. Je len v appke.
- **Program a plán** nie sú to isté. Program si zákazník kúpi a číta, je pre všetkých rovnaký. Plán si z neho vytvorí a cvičí podľa neho. Na webe sa preto predáva program.

Verejne je na webe iba ukážka: obsah a prvá kapitola. Predstavenie produktov je v [01-vizia-a-produkty.md](01-vizia-a-produkty.md). Technické zadanie predaja, oprávnení a ochrany obsahu je v [postup-predaj-treningovych-planov.md](postup-predaj-treningovych-planov.md).

## Nákup

- **Web (GoPay):** jednorazová platba za program alebo upgrade. Kupujúci zadá meno, priezvisko a e-mail. Po zaplatení príde e-mail s poďakovaním, osobným odkazom na program, odkazom na nastavenie hesla a odkazmi do obchodov s appkou. V appke sa program aj Plán na mieru odomknú po prihlásení rovnakým e-mailom.
- **Appka (Apple / Google):** plány, upgrady a predplatné. **Predplatné sa na webe nepredáva.**
- Plán nie je predplatné na súbor. Je to licencia na obsah v účte, viazaná na jednu osobu.

Overenie platby a pridelenie oprávnenia rieši server. Poradie stavby je v [plan.md](plan.md) a [08-accounts-and-payments.md](08-accounts-and-payments.md).

## Čo plán v appke obsahuje a čo robí appka

Plán vysvetľuje a ukazuje. Appka vedie konkrétny tréning, meria a ukladá výsledky.

**Plán v appke** má:

- vysvetliť princípy tréningu,
- ukázať príklady, ako má človek trénovať,
- zobraziť cvičenia obrázkami,
- vysvetliť pravidlá a štandardy (Gold, Silver, Bronze aj prevedenie cvikov v Speed Fit),
- povedať odporúčanú frekvenciu testu a prečo sa plné dvojminútovky nerobia stále,
- **rozpis po týždňoch a dňoch** — každý deň odkazuje na tréning z knižnice v appke (pozri kapitolu 7 v [postup-predaj-treningovych-planov.md](postup-predaj-treningovych-planov.md)).

**Appka** má:

- z aktívneho plánu ukázať dnešný tréning,
- pustiť timer a aktuálny cvik,
- zobrať zápis opakovaní,
- trackovať progres, rýchlosť, objem a srdcový tep.

Plán nie je papierová kópia appky. Priebežný zápis ani meranie tepu sa do neho nenesú — patria appke. Pravidlá tréningu sú v [03-treningovy-system.md](03-treningovy-system.md). Tabuľky s číslami na 2, 4 a 6 mesiacov sú v [07-priklady-planov.md](07-priklady-planov.md). Čo v pláne ešte chýba, je v [06-znacka-a-otvorene-otazky.md](06-znacka-a-otvorene-otazky.md).