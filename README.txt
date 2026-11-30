# Ostrava MHD Simulator – prototyp

Tento balíček obsahuje zdrojový projekt pro Godot 4.3+ (renderer Compatibility).

## Otevření
1. Nainstaluj Godot 4.3 nebo novější.
2. Otevři `project.godot`.
3. Spusť projekt klávesou F6/F7 (hlavní scéna je nastavena).

## Android APK
1. V Godotu otevři Editor > Manage Export Templates a nainstaluj exportní šablony.
2. Nainstaluj Android SDK/JDK podle dokumentace Godotu.
3. V Project > Export přidej Android preset, nastav package name `cz.ostravamhd.simulator`.
4. Nastav orientaci na Landscape a exportuj APK.

## Ovládání prototypu
- PLYN / BRZDA: rychlost.
- Šipky: zatáčení.
- Dole: výběr tramvaje, autobusu a trolejbusu.

## Stav
Jde o první hratelný 3D prototyp s procedurálním městským prostředím a třemi typy vozidel.
Není to hotová realistická hra ani hotové APK. Modely, skutečné ostravské tratě,
zastávky, jízdní řády, zvuky, cestující, kolize a optimalizace pro konkrétní telefon
jsou další vývojové kroky.

## Automatické sestavení APK přes GitHub Actions
1. Nahraj celý obsah této složky do nového GitHub repozitáře (včetně skryté složky `.github`).
2. Otevři kartu Actions.
3. Vyber workflow „Sestavení APK – Ostrava MHD Simulator“ a klikni na Run workflow.
4. Po dokončení otevři běh workflow a v části Artifacts stáhni `Ostrava-MHD-Simulator-APK`.
5. ZIP rozbal a nainstaluj APK v telefonu.

Workflow používá kontejner Godot CI s Android SDK a debug exportem. První běh může trvat několik minut.
Pokud export narazí na chybu projektu nebo nastavení, je potřeba opravit log a spustit workflow znovu.
