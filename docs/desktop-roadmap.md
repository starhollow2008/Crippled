# Desktop roadmap

Order matters: each phase builds on the one before. Unchecked items are not implemented.

## Done

- [x] CI on Windows, Linux and macOS (`.github/workflows/build.yml`): check, test, build, launch screenshot, downloadable builds. The toolchain, wgpu-native and Blood packages are cached; Linux installs only packages the runner lacks.
- [x] Multi-selection with Ctrl-click, Shift-click, Ctrl+A, Ctrl+Space and Shift+arrows.

## 1. Selection and keyboard

- [ ] Drag a rectangle to select several items, with Ctrl to add and auto-scroll at the edges.
- [ ] Remaining Explorer shortcuts: Ctrl+Y redo, Ctrl+N new window, Ctrl+D delete, Ctrl+R refresh, Alt+P preview pane, Ctrl+Shift+1-8 view modes, Ctrl+scroll icon size, F4 address bar, F6 cycle panes, F11 full screen, type a name to jump to it.
- [ ] Scripted click and keyboard tests in the Linux CI job.

## 2. Look and layout

- [ ] One vector icon set for all toolbar and sidebar actions.
- [ ] File-type icons per format (PDF, Word, Excel, PowerPoint, ZIP, code, fonts, disk images and so on).
- [ ] App icon from `assets/branding/icon.ico` on the window, taskbar and `.exe`. How to embed it from a Blood build is not yet verified.
- [ ] Draggable dividers for sidebar and preview pane, resizable columns, saved window size and layout.

## 3. Settings

- [ ] Settings window with a saved settings file.
- [ ] Appearance: theme, accent and custom colors, custom fonts and size, icon size and icon packs, per-extension icons.
- [ ] About: version, build commit, licenses, links.
- [ ] Indexing: folders, exclusions, rebuild, progress.
- [ ] Search and AI (embedding provider, model, RAG options): needs the shell features in `roadmap.md` 0.4-0.7 first; keys go in Windows Credential Manager, not the settings file.

## 4. File operations and Windows integration

- [ ] Copy and move in the background with progress, cancel and conflict choices.
- [ ] Drag and drop, inside the app first, then to and from other apps (the UI toolkit has no OS drop support yet, so this needs a Windows adapter).
- [ ] Clipboard shared with File Explorer (`ui.desktop` offers it but currently fails Blood's native-link check).
- [ ] Native Windows right-click menu (Windows adapter).

## 5. Media

- [ ] Audio playback (check what the Blood `audio` package can decode).
- [ ] Video thumbnails, then playback (needs a Windows media adapter).
