# framework

Shared Flutter foundation for GunLabs apps. It provides non-visual infrastructure such as `Result`, logging, storage, app bootstrap shells, routing adapters, i18n plumbing, dialog behavior helpers, and legacy compatibility widgets.

Each app owns its own visual system. `framework` does not ship a default or fallback `ThemeData`; define your app theme and widgets in your app. Historical widgets are kept for backward compatibility only.

## Installation

```yaml
dependencies:
  framework:
    git:
      url: https://github.com/GunLabs/framework.git
      ref: v0.1.0
```

## Entry points

```dart
import 'package:framework/framework_core.dart';
import 'package:framework/framework_vendor.dart';
```

- `framework_core.dart` — core services, utilities, dialogs, and compatibility widgets.
- `framework_vendor.dart` — re-exports of GetX, `fluttertoast`, `animations`, `timelines_plus`, and `flutter_svg`.
- `framework.dart` — umbrella export for existing callers. Prefer targeted imports in new code.

Do not import `package:framework/src/...` directly.

## Requirements

- Dart SDK `^3.10.3`
- Flutter `>=3.10.0`

## Development

```bash
flutter pub get
flutter analyze --no-pub
flutter test
```

## License

MIT. See [LICENSE](LICENSE).
