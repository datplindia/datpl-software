# DA Sign Cut – CorelDRAW docker for sign boards

CorelDRAW (X7 और नया, 64-bit Windows) के अंदर एक docker: रंग के हिसाब से acrylic शीट, असली shape वाली nesting, गोले/आकृतियों से भरना, rhinestones, LED प्लानर (मॉड्यूल, स्ट्रिप, SMPS), स्टिकर प्रिंट शीट, Cut Cleaner (एक के ऊपर एक लाइन हटाना) और DXF / PLT एक्सपोर्ट।

A docker inside CorelDRAW (X7 and newer, 64-bit Windows): colour sheets for acrylic, true-shape nesting, fill with circles/shapes, rhinestones, LED planner (modules, strip, power supply), sticker print sheets, Cut Cleaner (removes overlapping lines) and DXF / PLT export.

- **Download:** [DA-Sign-Cut-Setup.exe](https://github.com/datplindia/datpl-software/raw/main/da-sign-cut/DA-Sign-Cut-Setup.exe) (CorelDRAW बंद करके चलाइए / close CorelDRAW first)
- खोलें / Open: CorelDRAW → Window → Dockers → DA Sign Cut
- लाइसेंस / Licence: `DSC-…` key, one PC per key (Digital Arts, WhatsApp +91 99332 11177)
- `version.json` is read by the docker to offer updates – keep `sha256` correct for every new Setup.

## Changelog
Release step: set `url` in version.json to `…/DA-Sign-Cut-Setup.exe?v=<version>` so the download cache never serves an older setup (checksum error, 12 Dec).

- **2.0.23** – `ContoursOf`: the temporary curve copy of text / shapes is always removed – shapes on the layer are listed (`FindShapes`, `StaticID`) before the copy and every new one is deleted afterwards (in X7 the converted copy can be a new object the old reference no longer deletes; copies of DRONACHARYA COMPLEX piled up on the original after nesting, 12 Dec 02:08).
- **2.0.22** – "Lines in one letter" (`StripMaxLines`, setting `l.maxl`, 0 = auto): N rings spread over the stroke (spacing = (half stroke − w/2 − 1 − edge)/(N−1), half stroke ≈ 2 × median depth), rows mode: N rows over the height. Auto strip tries rows, rings, rings×1…5 and takes the shortest whose `StripCoverage` ≤ max(4, ¼ line distance), else the most even. `DistField.Roomy` drops a ring where < 75 % of it has room for the strip width.
- **2.0.21** – Strip width (`LedOptions.StripWidth`, setting `l.swid`, default 8 mm): `FitStrip` keeps the centre line ≥ width/2 + 1 mm from the edge and lines ≥ width + 2 mm apart; rows keep the whole strip width inside; drawn with outline = strip width. Auto: edge = width/2 + 3, lines max(25.4, 3·width).
- **2.0.20** – "Automatic spacing" (`LedOptions.AutoSpacing`, setting `l.auto`, default on; `Led.Auto`: gap L/3, rows max(1.8·W, 0.6·(L+gap)), square modules gap 0.6·L rows 1.6·L, edge 3 mm; strip edge 5 mm, lines 25.4 mm; report states the values). Follow-the-stroke direction = longest chord within 1.5·L each way (ties → straight); follow layout wins when its coverage ≤ 1.02 × grid. Module size 1 x 0.5 in (setting `l.type4`). LED strip "Auto (best fill)" (new default, setting key `l.how2`: 0 auto, 1 rows, 2 edge, 3 edge + lines): per letter rows at 0°, rows at 90° and edge rings, picked by `StripCoverage`. One-piece rows keep runs ≥ max(8, min(cut, 3·spacing)); links longer than max(2.5·spacing, 15 mm) only to closed rings. Fixes the user's A where only the cross-bar got strip.
- **2.0.19** – LED strip "One piece per letter" (default on): rows joined into a snake, edge rings into a spiral (`Led.Chain`: nearest link that stays inside the letter, grows from either end; rings opened one row-distance before their start, all rings CCW). Report and CSV show strip pieces = power joints; a green dot marks each start.
- **2.0.18** – LED: each letter gets three layouts (straight rows across, straight rows up and down, modules that follow the stroke) and the one that lights it most evenly is used, straight rows first; gap and row distance are the most allowed and are spread evenly (10 x 4 in box, 3 in modules: 6 at 2 in rows, 9 at 1.5 in rows). LED strip "Edge + lines inside": distance field + marching squares (`DistField`), first line at the edge gap, then every row distance; background panel left out (`LedPanels.DropPanels`). Tab names stay on one line (smaller text when narrow); docker width 580; footer and the Licence tab's "Buy a licence" open apps.datpl.com/da-sign-cut/ (#pricing), not WhatsApp.
- **2.0.17** – One object (text / combined curve) with separate letters is split into one piece per island (outer outline + its holes, `Grouping.Islands`); the copy on the sheet keeps only that letter's sub-paths (`KeepParts`, matched by start node).
- **2.0.16** – Nesting: "Show only the used height (keep the sheet width)" (on by default) – `Layout.TrimHeight`; label shows W x used H mm and sq ft; status lists each sheet's size and total sq ft.
- **2.0.15** – Plans: the licence token's tab list (`f`) decides which tabs show (Licence tab always); licences without a list show every tab; plan name in the header.
- **2.0.14** – Cost tab: channel in metres (outside + holes); SMPS price list per size (24…1000 W, 12 V) instead of price per watt, smallest fitting SMPS (several of the biggest when needed); LED tab uses the same list.
- **2.0.13** – Cost tab (3D letter job): saved prices for acrylic, WPC 8/10/12 mm, LED module/strip, power supply, aluminium channel per ft, labour, profit; report + CSV per letter.
- **2.0.12** – LED modules: presets 2 in, 3 in, 2×2 in, 2.5×2.5 in, custom; modules drawn at real size and turned to follow the stroke (centre line first, any angle).
- **2.0.11** – Colours: sheet size optional; empty size = smallest box per colour (true-shape nesting at several widths, 0°/90° turns, smallest area wins; design kept as it is when that is as small).
- **2.0.9** – Colours: "Box = size of the pieces" (sheet box as big as the cut area, sheet size optional); nesting no longer turns letters upside down.
- **2.0.8** – Stickers tab: quantity per sticker → print sheets (12×18 in, 13×19 in, A3, A4, custom) made as new pages, optional cut lines.
- **2.0.7** – LED planner; update check inside the docker; overlapping-line removal; PLT export; sheets shown in boxes on the page, then "Export?" (DXF / PLT).
