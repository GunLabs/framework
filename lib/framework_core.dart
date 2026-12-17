library framework_core;

// Sub-libraries (import these for targeted dependencies):
// - framework_core.dart       → services + all widgets (this file)
// - framework_calendar.dart   → calendar widgets
// - framework_charts.dart     → chart widgets (Syncfusion)
// - framework_vendor.dart     → vendor re-exports
// - framework.dart            → umbrella (all of the above)

export 'src/core/fx_result.dart';

export 'src/config/framework_app_builder.dart';
export 'src/config/framework_config.dart';

export 'src/di/fx_service_locator.dart';
export 'src/di/getx_service_locator.dart';
export 'src/router/fx_router_adapter.dart';
export 'src/router/getx_router_adapter.dart';

export 'src/widgets/picker/cupertino_picker_utils.dart';
export 'src/models/json_serializable_model.dart';

export 'src/services/route_service.dart';
export 'src/services/app_version_service.dart';
export 'src/services/storage_service.dart';
export 'src/services/sp_service.dart';
export 'src/services/secure_storage_service.dart';
export 'src/services/event_service/event_listener.dart';
export 'src/services/event_service/event_service.dart';
export 'src/services/theme_service.dart';
export 'src/services/toast_service.dart';
export 'src/services/haptic_service.dart';
export 'src/services/share_service.dart';
export 'src/services/file_service.dart';
export 'src/services/audio_service.dart';
export 'src/services/permission_service.dart';
export 'src/services/crypto_service.dart';
export 'src/services/iap_service.dart';
export 'src/services/performance_monitor_service.dart';
export 'src/services/log_service.dart';

export 'src/utils/date_util.dart';
export 'src/utils/lunar_date_util.dart';
export 'src/utils/json_util.dart';
export 'src/utils/random_util.dart';
export 'src/utils/secure_nonce_util.dart';
export 'src/utils/holiday_util.dart';
export 'src/utils/currency_formatter.dart';
export 'src/utils/platform_util.dart';
export 'src/utils/cta_foreground_color.dart';
export 'src/utils/waterfall_optimizer.dart';
export 'src/utils/biometric_guard.dart';
export 'src/utils/dev_tools.dart';

export 'src/constants/typedefs.dart';

export 'src/extensions/color.dart';
export 'src/extensions/datetime.dart';
export 'src/extensions/string.dart';
export 'src/extensions/time_of_day.dart';
export 'src/extensions/datetime_range.dart';

export 'src/animation/custom_animation.dart';

export 'src/widgets/custom_switch.dart';
export 'src/widgets/app/icp_badge.dart';
export 'src/widgets/app/app_version_label.dart';

export 'src/widgets/sheet/fx_bottom_sheet.dart';

export 'src/widgets/dialog/fx_dialog.dart';
export 'src/widgets/dialog/fx_confirm_dialog.dart';
export 'src/widgets/dialog/fx_loading_dialog.dart';
export 'src/widgets/dialog/fx_multi_choice_dialog.dart';

export 'src/i18n/combined_translations.dart';
export 'src/i18n/framework_messages.dart';

export 'src/pages/splash/studio_splash_screen.dart';
