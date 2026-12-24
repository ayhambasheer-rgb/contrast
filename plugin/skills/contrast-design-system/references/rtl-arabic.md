# Arabic and RTL products

Contrast is RTL-ready by construction; these are the extra steps an Arabic product needs. The `/contrast:rtl` command applies them to existing code. Rule of thumb: start/end never left/right, isolate Latin runs, test every screen with `locale: Locale('ar')` at text scale 2.0.

<!-- snippet: arabic -->
```dart
class ArabicApp extends StatelessWidget {
  const ArabicApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Declare the font under `flutter: fonts:` in pubspec.yaml first.
    final type = ContrastTypography.withFamily(
      'IBM Plex Sans Arabic',
      fallback: const ['Noto Sans Arabic'], // glyphs the first font lacks
    );
    return MaterialApp(
      locale: const Locale('ar'), // RTL layout + Arabic Material strings
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ContrastTheme.material(ContrastTheme.light.copyWith(typography: type)),
      darkTheme: ContrastTheme.material(ContrastTheme.dark.copyWith(typography: type)),
      home: const OrderSummaryAr(),
    );
  }
}
```

- **Locale:** `locale: Locale('ar')` (or follow the device with `supportedLocales`) gives RTL layout and Arabic Material strings. Supply your own translated copy; Contrast components take strings as parameters.
- **Font:** pick an Arabic-capable family (IBM Plex Sans Arabic, Noto Sans Arabic, Cairo, Tajawal…) through `ContrastTypography.withFamily(family, fallback: [...])`; declare it under `flutter: fonts:` (or load it with your font package). Use one family for both scripts when possible.
- **Line height:** Contrast styles are ≥ 1.4 (body 1.5) with even leading so Arabic ascenders and diacritics never clip. Don’t override `height` lower, don’t set fixed heights, and don’t use all caps or italics (Arabic has neither).
- **Bidi:** wrap codes, phone numbers, emails, URLs and Latin names inside Arabic text in `ContrastFormat.isolate`; `ContrastFormat.currency` is already isolated; ticket codes render LTR by themselves.

<!-- snippet: bidi -->
```dart
class OrderSummaryAr extends StatelessWidget {
  const OrderSummaryAr({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: ContrastTopBar(
      title: 'تفاصيل الطلب',
      onBack: () {}, // the back arrow mirrors by itself
    ),
    body: ListView(
      padding: const EdgeInsets.all(ContrastSpace.lg),
      children: [
        // Codes, phone numbers, emails and Latin names: isolate them.
        Text('رقم الطلب ${ContrastFormat.isolate('CX-1042')}'),
        Text('للتواصل ${ContrastFormat.isolate('+966 50 123 4567')}'),
        // Currency is already isolated; dates follow the locale.
        Text('المجموع ${ContrastFormat.currency(120, 'SAR')}'),
        Text('يصل ${ContrastFormat.date(context, DateTime(2027, 1, 5))}'),
        ContrastSpace.gapLg,
        ContrastListTile(
          title: 'العنوان',
          showChevron: true, // chevron points left in RTL
          onTap: () {},
        ),
      ],
    ),
  );
}
```

- **Mirroring:** `ContrastIcons.directional` glyphs (back, forward, chevrons, external, logout, send) mirror automatically; clocks, checks, media controls and logos never mirror. A one-off directional `HugeIcons` glyph does not mirror — wrap it in `Transform.flip(flipX: context.isRtl, child: …)`. Never hard-code `TextDirection.ltr` on a layout.
- **Numerals:** `ContrastFormat` and Material dates produce Western digits (0–9), the common choice in Gulf and Levant apps. If your market expects Arabic-Indic digits (٠–٩), convert after formatting, everywhere, consistently. Keep tabular figures for prices and counts; keep minus as a sign, never as colour.
- **Check:** run every screen with `locale: Locale('ar')` at text scale 2.0.
