/// Shared code for the Raad driver and parent apps.
///
/// - `theme/`: the Raad design system (tokens generated from shared/design/tokens.json).
/// - `models/`: JSON models exchanged with the API.
/// - `api/`, `socket/`, `auth/`: filled in by later tasks.
library;

export 'config/raad_endpoints.dart';
export 'debug/design_system_screen.dart';
export 'models/location_ping.dart';
export 'theme/generated/raad_icons.dart';
export 'theme/generated/raad_text.dart';
export 'theme/generated/raad_tokens.dart';
export 'theme/raad_theme.dart';
export 'theme/raad_widgets.dart';
