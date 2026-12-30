# Crippled branding

Crippled uses a compact folder mark with connected-node details, paired with a lowercase monospace wordmark. The supplied logo project defines the visual identity and the tagline **"files, indexed by meaning"**. The Explorer interface remains a familiar, light Windows 10 surface; brand colors are accents for product identity and focused brand moments, not a reason to recolor every window dark.

## Palette

| Name | Hex | Use |
| --- | --- | --- |
| Red | `#D7263D` | Primary brand mark and restrained accent |
| Ink | `#141113` | Dark logo/icon backgrounds and dark mark variant |
| Ivory | `#F4EFEA` | Wordmark on dark backgrounds and light mark |
| Muted rose | `#B9AEB0` | Secondary tagline text on dark backgrounds |

The primary wordmark is lowercase `crippled`, set in JetBrains Mono Bold. Its tagline is `files, indexed by meaning`.

## Asset catalog

All paths are relative to the repository root.

| Asset | Format / dimensions | Intended use |
| --- | --- | --- |
| `assets/branding/wordmark-dusk.svg` | SVG, 800 x 420 | Red mark and ivory wordmark on an ink background |
| `assets/branding/wordmark-dawn.svg` | SVG, 800 x 420 | Ivory mark and wordmark on a red background |
| `assets/branding/wordmark-noon.svg` | SVG, 800 x 420 | Ink mark and wordmark on an ivory background |
| `assets/branding/mark-dusk.svg` | SVG, 512 × 512 | Primary red folder mark |
| `assets/branding/mark-dawn.svg` | SVG, 512 � 512 | Ivory folder mark for the dawn scheme |
| `assets/branding/mark-noon.svg` | SVG, 512 � 512 | Ink folder mark for the noon scheme |
| `assets/branding/icon-dusk.svg` | SVG, 512 × 512 | Rounded application icon on ink |
| `assets/branding/icon-dawn.svg` | SVG, 512 × 512 | Rounded application icon on red |
| `assets/branding/icon-noon.svg` | SVG, 512 × 512 | Rounded application icon on ivory, using the ink mark |
| `assets/branding/icon-dusk.png` / `.ico` | PNG 1024 × 1024; ICO 16–256 px | Raster and Windows icon exports for dusk |
| `assets/branding/icon-dawn.png` / `.ico` | PNG 1024 × 1024; ICO 16–256 px | Raster and Windows icon exports for dawn |
| `assets/branding/icon-noon.png` / `.ico` | PNG 1024 × 1024; ICO 16–256 px | Raster and Windows icon exports for noon |
| `assets/branding/icon.png` | PNG, 1024 × 1024 | Raster icon for tools and platforms that need PNG |
| `assets/branding/icon.ico` | ICO, 256 × 256 | Windows icon source for a future executable resource step |

All three wordmarks have opaque, full-canvas backgrounds matching their icon variants: dusk/ink, dawn/red, and noon/ivory. The three icon variants share identical artwork geometry and differ only by the dusk/dawn/noon palette. Each variant is supplied as SVG, PNG and multi-resolution ICO. The build copies the complete `assets/branding/` directory to `dist/branding/` beside the generated executables. This makes the approved artwork available to installers, launchers, and downstream packaging without duplicating source assets.

## Windows executable icon

Blood 0.0.26's `blood build --help` exposes output kind, target, optimization, LTO, PGO, sanitizer, symbol, and runtime options, but no Windows resource or icon option. The current build script has no resource compilation/link stage. Although `windres.exe` is present in the development environment, the Blood build command provides no supported way to attach its output to the executable link. Therefore `icon.ico` is packaged as a source asset, but the generated `.exe` files do not yet receive an embedded Windows icon through the supported Blood pipeline. Revisit this when Blood exposes a resource hook or the project adopts a verified PE resource update step.

## Source and attribution

The artwork was supplied in `C:\Users\Star\Downloads\Crippled logo-project`, exported as a design project containing `Main.dc.html` and `canvas.json`. The SVG, PNG, and ICO files in `assets/branding/` are the product-ready assets derived from that supplied design. The export's `_runtime/` browser support files are not product assets and are not included.
