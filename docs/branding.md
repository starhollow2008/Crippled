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
| `assets/branding/wordmark.svg` | SVG, 800 x 420 | Primary horizontal wordmark and tagline on dark surfaces |
| `assets/branding/wordmark-light.svg` | SVG | Wordmark variant for light surfaces |
| `assets/branding/mark.svg` | SVG, 512 × 512 | Primary red folder mark |
| `assets/branding/mark-light.svg` | SVG | Light mark variant |
| `assets/branding/mark-dark.svg` | SVG | Ink mark variant |
| `assets/branding/icon.svg` | SVG, 512 × 512 | Rounded application icon on ink |
| `assets/branding/icon-red.svg` | SVG, 512 × 512 | Rounded red-background icon variant |
| `assets/branding/icon.png` | PNG, 1024 × 1024 | Raster icon for tools and platforms that need PNG |
| `assets/branding/icon.ico` | ICO, 256 × 256 | Windows icon source for a future executable resource step |

The build copies the complete `assets/branding/` directory to `dist/branding/` beside the generated executables. This makes the approved artwork available to installers, launchers, and downstream packaging without duplicating source assets.

## Windows executable icon

Blood 0.0.26's `blood build --help` exposes output kind, target, optimization, LTO, PGO, sanitizer, symbol, and runtime options, but no Windows resource or icon option. The current build script has no resource compilation/link stage. Although `windres.exe` is present in the development environment, the Blood build command provides no supported way to attach its output to the executable link. Therefore `icon.ico` is packaged as a source asset, but the generated `.exe` files do not yet receive an embedded Windows icon through the supported Blood pipeline. Revisit this when Blood exposes a resource hook or the project adopts a verified PE resource update step.

## Source and attribution

The artwork was supplied in `C:\Users\Star\Downloads\Crippled logo-project`, exported as a design project containing `Main.dc.html` and `canvas.json`. The SVG, PNG, and ICO files in `assets/branding/` are the product-ready assets derived from that supplied design. The export's `_runtime/` browser support files are not product assets and are not included.
