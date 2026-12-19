# framework

Non-visual Flutter foundation: `Result`, logging, storage, bootstrap shells, routing adapters, i18n plumbing, dialog behavior, and legacy compatibility widgets.

Each app owns its theme and widgets. This package does not ship a default `ThemeData`.

## Commands

```bash
flutter pub get
flutter analyze --no-pub
flutter test
```

## Boundary

- New app pages, UI, and app workflows stay in the app.
- Import `package:framework/framework_core.dart` or `package:framework/framework_vendor.dart`. Do not import `package:framework/src/...`.
- Do not add colors, fonts, or a shared visual preset.
- Depend on the git tag. Do not point docs at a monorepo path.
