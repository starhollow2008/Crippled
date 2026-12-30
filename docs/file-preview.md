# File Preview Support

The preview pane uses the pinned Blood image decoder and bounded UTF-8 reads.
Opening a file remains separate and delegates to its registered Windows app.

## Images and animated GIF

PNG, JPEG, GIF, WebP, BMP, TGA, TIFF, QOI and PPM use the built-in decoder.
GIF previews decode composed frames and cycle them rather than remaining on the
first frame. The pinned GIF API does not expose frame delay or loop-count fields,
so the preview uses a conservative fixed 100 ms cadence. Input is capped at
40 MiB, 48 frames, 10 million pixels per frame and 48 million aggregate pixels.
Decoded frame images are released when the selection changes or preview is off.

## Audio and video

Audio and video show known filesystem metadata (name, format, size and modified
time) and an Open action for the registered Windows player. The pinned public
`ui.WindowHost` API has no audio playback, video surface, media-property, codec,
or thumbnail-provider operation. The project does not bundle FFmpeg, GStreamer,
Media Foundation bindings or other codec dependencies. Duration, codec, bitrate,
tracks, resolution and embedded tags are therefore not fabricated; the normal
file-type icon remains the thumbnail fallback.

## Text and metadata

Bounded UTF-8 snippets cover Markdown, reStructuredText, AsciiDoc, CSV/TSV,
JSON/JSONC/JSONL/NDJSON, XML/XHTML/SVG, YAML, TOML, INI/config/env/properties,
HTML, CSS, JavaScript/TypeScript, Python, Rust, Blood, C/C++, C#, Java, Go,
PowerShell, shell, batch and SQL. Valid JSON is pretty-printed. Reads are capped
at 512 KiB and previews at 24 lines. Invalid UTF-8 and binary-looking content
are rejected; source is displayed as text, never executed.

## Settings

Appearance presets (Light, Dark and True black) set Background, Foreground,
Accent and Contrast together. Those four controls can then be edited separately.
The app-icon transparency setting is persisted as a packaging preference; the
running taskbar icon cannot be changed through the current public UI host API.
