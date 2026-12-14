import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data/account_session.dart';
import 'data/place_photo_repository.dart';
import 'data/place_repository.dart';
import 'data/study_planner.dart';
import 'pages/home_page.dart';
import 'theme/app_theme.dart';

/// Titik masuk aplikasi: memuat data sekali, lalu menyerahkannya ke beranda.
///
/// Pemuatan data dipisahkan dari widget halaman supaya sumber data dapat
/// diganti API pada tahap berikutnya tanpa mengubah tampilan.
class SelaApp extends StatefulWidget {
  const SelaApp({super.key, this.repository = const PlaceRepository()});

  final PlaceRepository repository;

  @override
  State<SelaApp> createState() => _SelaAppState();
}

class _SelaAppState extends State<SelaApp> with WidgetsBindingObserver {
  late final _planner = StudyPlanner(
    photoRepository: PlacePhotoRepository(widget.repository.apiBaseUrl),
  );
  AccountSession? _account;
  late final Future<void> _local;
  PlaceData? _archives;
  late Future<({PlaceData? data, String? error})> _future;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final baseUrl = widget.repository.apiBaseUrl;
    if (baseUrl != null && baseUrl.isNotEmpty) {
      _account = AccountSession(baseUrl)..restore();
    }
    _local = _loadLocal();
    _future = _load();
  }

  Future<void> _loadLocal() async {
    await _planner.load();
    if (widget.repository.apiBaseUrl != null) {
      try {
        _archives = await widget.repository.loadExamples();
      } on PlaceDataException {
        // Legacy examples are only needed to resolve earlier bookmarks.
      }
    }
  }

  Future<({PlaceData? data, String? error})> _load() async {
    try {
      await _local;
      final data = await widget.repository.load();
      if (widget.repository.apiBaseUrl != null) {
        await _planner.rememberCatalog(data.records);
      }
      return (data: data, error: null);
    } on PlaceDataException catch (error) {
      return (data: null, error: error.message);
    } catch (_) {
      return (data: null, error: 'Terjadi kesalahan saat membaca katalog.');
    }
  }

  void _retry() {
    setState(() {
      _future = _load();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _planner.dispose();
    _account?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _planner.refreshReminders();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sela',
      debugShowCheckedModeBanner: false,
      theme: buildSelaTheme(),
      locale: const Locale('id'),
      supportedLocales: const [Locale('id')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (_, child) {
        final planner = PlannerScope(planner: _planner, child: child!);
        final account = _account;
        return account == null
            ? planner
            : AccountScope(session: account, child: planner);
      },
      home: FutureBuilder<({PlaceData? data, String? error})>(
        future: _future,
        builder: (context, snapshot) {
          final data = snapshot.data?.data;
          return HomePage(
            places: data?.places ?? const [],
            dataNote: data?.note ?? '',
            archives: _archives?.places ?? const [],
            archiveNote: _archives?.note,
            loading: snapshot.connectionState != ConnectionState.done,
            catalogError: snapshot.data?.error,
            onReload: _retry,
          );
        },
      ),
    );
  }
}
