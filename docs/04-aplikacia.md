# Mobilná aplikácia

Appka je nástroj, v ktorom sú tréningové plány, odcvičia sa v nej a meria sa v nej, na telefóne aj na hodinkách. Plán sa tu nepredáva ako súbor na stiahnutie. Disciplíny sú v [02-discipliny.md](02-discipliny.md). Čo sa z tréningu ukladá, prepočet sily, LIGHT CARDIO a graf progresu sú v [03-treningovy-system.md](03-treningovy-system.md).

## Fitness Challenge v appke

- Vysvetlené cviky a štandardy úrovní Gold, Silver a Bronze.
- Tep počas výkonu.
- Záznam výkonov a progresu.
- Timer, podľa ktorého sa cvičí. Ukazuje práve bežiaci cvik aj pauzu, nie je to len stopky na plných 22 minút.

## Speed Fit v appke

Trať je v `02`.

- Pri prvej návšteve obrazovky sa otvorí mapa trate: štart na telefóne, tri stanovištia so šípkami a návrat na stop.
- Potom ju otvorí už len ikona informácie vpravo hore.
- Používateľ klepne na Štart, prejde trať a na telefóne klepne na Stop.
- Čas sa uloží.

## Timer a zápis v jednom tréningu

Platí hlavne pre simuláciu a pre silovo-vytrvalostný formát.

- Na obrazovke je timer a cvik, ktorý práve ide.
- Počas pauzy je vidno, že ide oddych.
- Po docvičení cviku si človek spočíta opakovania a hneď ich zapíše.
- Všetko ostáva v jednom tréningu. Nie je zvláštna obrazovka na dodatočný zápis.

## Úvod

Úvod je karta Domov, v angličtine Home. Ak má človek nastavený tréningový plán, hore je jeho aktuálny týždeň s dnešným tréningom. Pod ním sú všetky tréningy. Podrobnosti sú v [app/program-kalkulator.md](app/program-kalkulator.md), časť 6.

## Karta Progres

V spodnej lište je karta Progres, v angličtine Progress, hneď vedľa Domova. Názov Progress sa zmestí na jeden riadok karty. Otvorí ju len premium. Voľný telefón po klepnutí uvidí paywall, rovnako ako pri histórii. Čo grafy ukazujú a kedy sa objavia, je v [03-treningovy-system.md](03-treningovy-system.md).

## Hodinky

Appka beží aj samostatne na hodinkách: Apple Watch (watchOS) k iOS a Wear OS k Androidu. Na zápästí je aktívny tréning vedený timerom: cvik, ktorý práve ide, timer a tep. Rozhranie je stavané na hodinky, nie je to zmenšená obrazovka telefónu.

- Plány, história, onboarding a nastavenia ostávajú na telefóne.
- Speed Fit s mapou trate ostáva na telefóne.
- Záznam z hodiniek je ten istý tréning, ktorý appka ukladá.

## Srdcový tep

Pripojenie Bluetooth snímača tepu je veľmi dôležité. Bez neho sa pulz, ktorý patrí k rýchlosti a objemu, nedá sledovať. Implementácia pásu je v [app/3_bluetooth_hearh_rate_belt.md](app/3_bluetooth_hearh_rate_belt.md).

- Na hodinkách je zdrojom tepu senzor hodiniek.
- Používateľ sa zároveň môže pripojiť k hrudnému pásu. Keď je pás pripojený, tep ide z neho.
- Príklady zariadení: Garmin, Polar. Sú to príklady, nie sľub podpory.
- Podporu treba reálne vyskúšať. Kým nie je overená, appka ju nesmie sľubovať ako hotovú.
- Keď spojenie funguje, appka tep zobrazuje.

## Čo prežije preinštalovanie

Dohoda: odinštalovanie a nová inštalácia na tom istom telefóne načíta zo servera to, čo tam toto zariadenie už malo.

1. Používateľské nastavenia — svetlý alebo tmavý vzhľad, kilogramy alebo libry, jazyk, zvuk a vibrácia časovača a dĺžka odpočtu pred štartom.
2. Onboarding — vek, pohlavie, hmotnosť, pokojový tep a zvolené úrovne Bronze, Silver a Gold.
3. História tréningov.

Kým je telefón offline, ostanú posledné údaje v appke a po pripojení sa odošlú. Nová inštalácia, ktorá ešte nič neuložila, počká na server a neprepíše uložený profil ani nastavenia predvolenými hodnotami. Onboarding sa znova neukáže, keď ho server pre toto zariadenie už má. Iný telefón tieto údaje nedostane.

Text, ktorým appka vysvetľuje, prečo tento štýl existuje, je v [01-vizia-a-produkty.md](01-vizia-a-produkty.md). Zdieľanie výsledkov do prvej verzie nepatrí.
