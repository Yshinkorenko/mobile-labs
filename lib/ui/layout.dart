import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

const violet = Color(0xFF5936B6);
const lime = Color(0xFFD7F36B);
const ink = Color(0xFF241E30);
const muted = Color(0xFF675E73);
const line = Color(0xFFE6E1EB);
const lilac = Color(0xFFF2EDF8);
const background = Color(0xFFFAF9FC);
const darkPanel = Color(0xFF2E2242);

class LabApp extends StatelessWidget {
  const LabApp({super.key, required this.title, required this.home});

  final String title;
  final Widget home;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: title,
    debugShowCheckedModeBanner: false,
    locale: const Locale('ru'),
    supportedLocales: const [Locale('ru')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: violet).copyWith(
        primary: violet,
        onPrimary: Colors.white,
        primaryContainer: lilac,
        onPrimaryContainer: ink,
        secondaryContainer: lime,
        onSecondaryContainer: ink,
        surface: Colors.white,
        onSurface: ink,
        onSurfaceVariant: muted,
        outlineVariant: line,
      ),
      scaffoldBackgroundColor: background,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: line),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    ),
    home: home,
  );
}

class LabScreen extends StatelessWidget {
  const LabScreen({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 30, 18, 24),
            children: [
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(height: 22),
              ...children,
            ],
          ),
        ),
      ),
    ),
  );
}

class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.dark = false});

  final Widget child;
  final bool dark;

  @override
  Widget build(BuildContext context) => Material(
    color: dark ? darkPanel : Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: BorderSide(color: dark ? darkPanel : line),
    ),
    child: Padding(padding: const EdgeInsets.all(16), child: child),
  );
}
