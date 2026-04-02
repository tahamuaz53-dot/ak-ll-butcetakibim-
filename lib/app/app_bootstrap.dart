import 'package:akll_bte_tabikim/data/db/app_database.dart';
import 'package:akll_bte_tabikim/data/db/prefs_app_database.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) => throw UnimplementedError('Database not initialized'));

/// Initializes local storage.
///
/// This app is designed to work fully offline and store all user data only on
/// the device. No external backend (Firebase/Supabase/etc.) is used.
class AppBootstrap extends StatefulWidget {
  const AppBootstrap({super.key, required this.child});
  final Widget child;

  @override
  State<AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<AppBootstrap> {
  AppDatabase? _db;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final db = await _initDatabase();

      if (!mounted) return;
      setState(() {
        _db = db;
        _error = null;
      });

      // AdMob (google_mobile_ads) is not supported on web. Keep preview/web stable.
      if (!kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS)) {
        try {
          await MobileAds.instance.initialize();
        } catch (e, st) {
          debugPrint('MobileAds initialize failed (non-fatal): $e');
          debugPrint('$st');
        }
      }
    } catch (e, st) {
      debugPrint('App bootstrap failed: $e');
      debugPrint('$st');
      if (!mounted) return;
      setState(() => _error = e);
    }
  }

  Future<AppDatabase> _initDatabase() async {
    // Always use local storage.
    // SharedPreferences works on Android/iOS and is also web-friendly for
    // Dreamflow preview.
    final prefs = PrefsAppDatabase();
    await prefs.init();
    await prefs.seedIfNeeded();
    return prefs;
  }

  @override
  Widget build(BuildContext context) {
    if (_db == null && _error == null) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [SizedBox(height: 12), CircularProgressIndicator()],
            ),
          ),
        ),
      );
    }

    if (_error != null) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Uygulama başlatılamadı.\n\n$_error',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      );
    }

    return ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(_db!)],
      child: widget.child,
    );
  }
}
