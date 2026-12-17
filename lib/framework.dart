library framework;

/// Umbrella export — includes everything. Prefer targeted imports where possible:
/// - framework_core.dart     → core + all widgets
/// - framework_vendor.dart   → vendor re-exports
///
/// **Design Note:** This framework contains ZERO visual design assets (colors, fonts,
/// spacing, component styles). All visual definitions are owned by individual apps.
///
/// Historical: modern_design.dart (visual system) was removed to enforce the
/// "framework is non-visual infrastructure" principle. GBalance defines its own
/// visual layer; other apps follow the same pattern.
/// Calendar/charts are no longer re-exported here: depend on the standalone
/// framework_calendar / framework_charts packages directly where needed.
///
/// **New apps:** Import framework_core.dart + define your own theme in lib/theme/
export 'framework_core.dart';
export 'framework_vendor.dart';
