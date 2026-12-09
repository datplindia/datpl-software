# DA Sign Cut – CorelDRAW docker for sign boards

A docker inside CorelDRAW (X7 and newer, 64-bit Windows): colour sheets for acrylic, true-shape nesting, fill with circles/shapes, rhinestones, LED planner (modules, strip, power supply), sticker print sheets, Cut Cleaner (removes overlapping lines) and DXF / PLT export.

- **Download:** [DA-Sign-Cut-Setup.exe](https://github.com/datplindia/datpl-software/raw/main/da-sign-cut/DA-Sign-Cut-Setup.exe) (close CorelDRAW first)
- Open: CorelDRAW → Window → Dockers → DA Sign Cut
- Licence: `DSC-…` key, one PC per key (Digital Arts, WhatsApp +91 99332 11177)
- `version.json` is read by the docker to offer updates – keep `sha256` correct for every new Setup.

## Changelog
- **2.0.10** – LED planner: modules are drawn at their real size (2 inch / 3 inch / custom length × width), only where the whole module fits, in even rows, lying or standing; all text in English.
- **2.0.9** – Colours: "Box = size of the pieces" (sheet box as big as the cut area, sheet size optional); nesting no longer turns letters upside down.
- **2.0.8** – Stickers tab: quantity per sticker → print sheets (12×18 in, 13×19 in, A3, A4, custom) made as new pages, optional cut lines.
- **2.0.7** – LED planner; update check inside the docker; overlapping-line removal; PLT export; sheets shown in boxes on the page, then "Export?" (DXF / PLT).
