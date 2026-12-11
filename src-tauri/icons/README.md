# EMP Space desktop icons

Tauri bundle targets require platform icon files: icon.png, icon.ico and icon.icns.
The master brand mark is public/emp-icon.svg. Generate platform files from it:

```bash
npx tauri icon public/emp-icon.svg
```

Do not ship missing or placeholder icons. Windows/macOS signing and macOS notarization are separate release requirements.
