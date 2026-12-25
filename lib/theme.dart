import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The app's colours. Idea: ink and paper, with a yellow highlighter for what
/// matters now. Read them with context.rx.
class Rx extends ThemeExtension<Rx> {
  final Color page, surface, raised, line, ink, soft, violet, onViolet, marker, onMarker, good, goodFill, bad, badFill;
  const Rx({
    required this.page,
    required this.surface,
    required this.raised,
    required this.line,
    required this.ink,
    required this.soft,
    required this.violet,
    required this.onViolet,
    required this.marker,
    required this.onMarker,
    required this.good,
    required this.goodFill,
    required this.bad,
    required this.badFill,
  });

  static const dark = Rx(
    page: Color(0xFF1C1629),
    surface: Color(0xFF292040),
    raised: Color(0xFF382C56),
    line: Color(0xFF54467A),
    ink: Color(0xFFF6F2FF),
    soft: Color(0xFFBDB3D6),
    violet: Color(0xFF7059F5),
    onViolet: Colors.white,
    marker: Color(0xFFFFD84D),
    onMarker: Color(0xFF221A36),
    good: Color(0xFF6FDBA6),
    goodFill: Color(0xFF1F5A44),
    bad: Color(0xFFFF9A94),
    badFill: Color(0xFF5E2B35),
  );

  static const light = Rx(
    page: Color(0xFFF6F4FB),
    surface: Colors.white,
    raised: Color(0xFFEBE6F8),
    line: Color(0xFFCFC5E8),
    ink: Color(0xFF221A36),
    soft: Color(0xFF62587B),
    violet: Color(0xFF5A45E6),
    onViolet: Colors.white,
    marker: Color(0xFFFFE066),
    onMarker: Color(0xFF221A36),
    good: Color(0xFF17714D),
    goodFill: Color(0xFFBDEBD3),
    bad: Color(0xFFB3322F),
    badFill: Color(0xFFFBD5D2),
  );

  @override
  Rx copyWith() => this;
  @override
  Rx lerp(Rx? other, double t) => t < 0.5 || other == null ? this : other;
}

extension RxContext on BuildContext {
  Rx get rx => Theme.of(this).extension<Rx>()!;
  TextTheme get type => Theme.of(this).textTheme;
}

/// Numbers that change in place, such as timers and counts.
const mono = TextStyle(fontFamily: 'AnonymousPro', fontWeight: FontWeight.w700);

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final c = dark ? Rx.dark : Rx.light;
  TextStyle t(double size, FontWeight w, {double height = 1.4, Color? color, double spacing = 0}) =>
      TextStyle(fontFamily: 'DMSans', fontFamilyFallback: const ['AnonymousPro'], fontSize: size, fontWeight: w, height: height, color: color ?? c.ink, letterSpacing: spacing);
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
  const pad = EdgeInsets.symmetric(horizontal: 22, vertical: 14);
  final label = TextStyle(fontFamily: 'DMSans', fontFamilyFallback: const ['AnonymousPro'], fontSize: 16, fontWeight: FontWeight.w700, height: 1.25);
  return ThemeData(
    brightness: brightness,
    useMaterial3: true,
    fontFamily: 'DMSans',
    // Has the Greek letters and symbols that DM Sans lacks.
    fontFamilyFallback: const ['AnonymousPro'],
    scaffoldBackgroundColor: c.page,
    colorScheme: ColorScheme.fromSeed(seedColor: c.violet, brightness: brightness).copyWith(
      primary: c.violet,
      onPrimary: c.onViolet,
      surface: c.page,
      onSurface: c.ink,
      onSurfaceVariant: c.soft,
      outline: c.line,
      error: c.bad,
    ),
    extensions: [c],
    textTheme: TextTheme(
      displayLarge: t(44, FontWeight.w900, height: 1.05, spacing: -1.2),
      headlineMedium: t(28, FontWeight.w900, height: 1.15, spacing: -0.6),
      titleLarge: t(21, FontWeight.w700, height: 1.35, spacing: -0.2),
      titleMedium: t(17, FontWeight.w700, height: 1.3),
      bodyLarge: t(17, FontWeight.w400, height: 1.45),
      bodyMedium: t(15, FontWeight.w400, height: 1.45),
      bodySmall: t(13.5, FontWeight.w500, height: 1.4, color: c.soft),
      labelLarge: t(16, FontWeight.w700, height: 1.25),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: c.page,
      surfaceTintColor: Colors.transparent,
      foregroundColor: c.ink,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: label.copyWith(fontSize: 19, color: c.ink),
      systemOverlayStyle: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(statusBarColor: Colors.transparent, systemNavigationBarColor: c.surface, systemNavigationBarIconBrightness: dark ? Brightness.light : Brightness.dark),
    ),
    filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(backgroundColor: c.violet, foregroundColor: c.onViolet, disabledBackgroundColor: c.raised, disabledForegroundColor: c.soft, minimumSize: const Size(48, 54), padding: pad, shape: shape, textStyle: label)),
    outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(foregroundColor: c.ink, side: BorderSide(color: c.line, width: 1.5), minimumSize: const Size(48, 54), padding: pad, shape: shape, textStyle: label)),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: c.ink, minimumSize: const Size(48, 48), textStyle: label)),
    iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(foregroundColor: c.ink, minimumSize: const Size(48, 48))),
    chipTheme: ChipThemeData(
      backgroundColor: c.surface,
      selectedColor: c.marker,
      disabledColor: c.surface,
      side: BorderSide(color: c.line, width: 1.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      labelStyle: label.copyWith(fontSize: 14.5, color: WidgetStateColor.resolveWith((s) => s.contains(WidgetState.selected) ? c.onMarker : c.ink)),
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.onViolet : c.soft),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.violet : c.raised),
      trackOutlineColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.violet : c.line),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: c.marker,
      height: 72,
      labelTextStyle: WidgetStateProperty.resolveWith((s) => label.copyWith(fontSize: 12.5, color: s.contains(WidgetState.selected) ? c.ink : c.soft)),
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(color: s.contains(WidgetState.selected) ? c.onMarker : c.soft)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.surface,
      hintStyle: t(15, FontWeight.w400, color: c.soft),
      labelStyle: t(15, FontWeight.w500, color: c.soft),
      contentPadding: const EdgeInsets.all(16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: c.line, width: 1.5)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: c.line, width: 1.5)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: c.violet, width: 2)),
    ),
    bottomSheetTheme: BottomSheetThemeData(backgroundColor: c.surface, surfaceTintColor: Colors.transparent, showDragHandle: true, dragHandleColor: c.line),
    dialogTheme: DialogThemeData(backgroundColor: c.surface, surfaceTintColor: Colors.transparent, titleTextStyle: t(20, FontWeight.w700), contentTextStyle: t(15.5, FontWeight.w400)),
    snackBarTheme: SnackBarThemeData(backgroundColor: c.ink, contentTextStyle: t(15, FontWeight.w500, color: c.page), behavior: SnackBarBehavior.floating, shape: shape),
    dividerTheme: DividerThemeData(color: c.line, thickness: 1, space: 1),
    listTileTheme: ListTileThemeData(iconColor: c.soft, titleTextStyle: t(16, FontWeight.w500), subtitleTextStyle: t(13.5, FontWeight.w400, color: c.soft)),
  );
}
