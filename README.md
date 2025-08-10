# Centered JSON Value (info-beamer package)

Display a single value centered on screen. The value is read from a JSON asset you update remotely.

## How it works

- Watches the asset `data.json` for changes and reads a key (default `value`).
- Renders the value centered using `font.ttf`.
- Colors and font size configurable in package.json UI fields.

## Files

- `node.lua` – main renderer logic
- `package.json` – package metadata and configuration schema
- `data.json` – JSON data source (example included below)
- `font.ttf` – upload any TTF/OTF font

## Expected JSON shape

```json
{ "value": "123" }
```

Change the key via the package setting "JSON key" if needed.

## Setup (info-beamer hosted)

1. Create a new package, upload these files.
2. Upload a font as `font.ttf`.
3. Upload an initial `data.json` or leave empty (it will render nothing until set).
4. Assign the package to a screen.
5. Update `data.json` using the Hosted API (or a feed) – the node reloads automatically.

### Updating data.json via API

- Upload a new asset file and attach it to your setup as `data.json`.
- Or use a URL asset that points to a hosted JSON endpoint.

Refer to https://info-beamer.com/doc/api for exact endpoints.

## Local test (info-beamer pi)

- Place these files on the device in a node directory.
- Ensure `font.ttf` exists and create `data.json` like above.
- Start info-beamer and select the node.

## Notes

- If `font.ttf` can't be loaded, nothing will be drawn to avoid crashes.
- Non-string/number values are stringified.
