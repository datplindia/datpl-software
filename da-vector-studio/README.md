# DA Vector Studio – CorelDRAW docker

A docker inside CorelDRAW (X7 and newer, 64-bit Windows) that

- **Trace** – turns an image (for example a sign design made in ChatGPT) into clean, smooth vector curves: one layer per colour, sharp corners kept, straight lines straight, few nodes. Colours automatic or a fixed number, smoothness and detail sliders, remove background, "layers overlap" (print) or "pieces side by side" (cutting).
- **Upscale** – makes an image 2× or 4× bigger with AI (Real-ESRGAN, runs on the PC, no upload) so it stays sharp in print. Falls back to a normal sharp enlargement on PCs where the AI cannot run (for example Windows 7).

- **Download:** [DA-Vector-Studio-Setup.exe](https://github.com/datplindia/datpl-software/raw/main/da-vector-studio/DA-Vector-Studio-Setup.exe) (close CorelDRAW first)
- **Open:** CorelDRAW → Window → Dockers → DA Vector Studio
- **Licence:** `DVS-…` key, one PC per key (Digital Arts, WhatsApp +91 99332 11177)
- `version.json` is read by the docker to offer updates – keep `sha256` correct for every new Setup.

## Files installed
`<CorelDRAW>\Programs64\Addons\DAVectorStudio\`: `DAVectorStudio.dll` (docker), `DAVectorStudioHelper.exe` (internet + AI upscaling, so CorelDRAW itself can stay blocked in the firewall), `onnxruntime.dll` + Visual C++ runtime DLLs, `upscale-x4.onnx`, `AppUI.xslt`, `UserUI.xslt`, `CorelDrw.addon`, `NOTICES.txt` (third-party licences).
Settings, licence and log: `%APPDATA%\DigitalArts\VectorStudio\`.

## Changelog
- **1.0.8** – Trace: straight edges are fitted as exact lines and neighbouring lines meet in a sharp corner (rounded corners from a blurry image are rebuilt); curves between corners are smoother; an area check falls back to the plain fit if a shape would change.
- **1.0.7** – Import into CorelDRAW X7: the optional Options argument is always passed (X7 answered "type mismatch" when it was left out); several import ways tried, the one that works is logged. Trace: gentle curves (like a swoosh) are no longer turned into straight pieces.
- **1.0.6** – Trace: long straight edges (letter strokes, lines) become exact straight lines – no zig-zag from the photo's uneven edges.
- **1.0.5** – Setup: "Open CorelDRAW" button after install / update (CorelDRAW starts as the normal user, not as administrator).
- **1.0.4** – Trace: "Small image: make it 4× bigger with AI first" (on by default, images under 2500 px) – small text stays readable; size of the result stays that of the original.
- **1.0.3** – The result goes into CorelDRAW X7 (Import, SetSize, Move called through IDispatch – X7 refused them through C# dynamic: "Could not convert argument 0").
- **1.0.2** – Helper no longer sets the console encoding (it has no console window – that was the real cause of "The handle is invalid").
- **1.0.1** – Licence / update / upscale helper starts inside CorelDRAW (fix "The handle is invalid"); reads the selection like DA Sign Cut (Document.SelectionRange) and finds an image inside a group or PowerClip; reads the selected image from its linked file, ExportBitmap, Export or the clipboard (X7 refused ExportBitmap through late binding); shows the real error when the selected image cannot be read; Windows manifest for the setup (no compatibility warning).
- **1.0.0** – First version: Trace and Upscale tabs, licence (lr-api product `vectorstudio`), update check.
