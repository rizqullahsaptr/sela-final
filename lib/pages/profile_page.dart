import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/account_session.dart';
import '../data/study_planner.dart';
import '../models/place.dart';
import '../theme/app_theme.dart';
import '../widgets/place_card.dart';
import 'account_page.dart';
import 'place_detail_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, this.places = const []});

  final List<Place> places;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> with WidgetsBindingObserver {
  static const _channel = MethodChannel('sela/profile');
  static const _defaultName = 'Pelajar Sela';
  static const _demoEmail = 'pelajar@sela.example';

  bool _signedIn = false;
  bool _loading = true;
  bool _saving = false;
  bool? _notificationEnabled;
  String _name = _defaultName;
  String? _version;

  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _read();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_saving) {
      _read(statusOnly: true);
    }
  }

  Future<void> _read({bool statusOnly = false}) async {
    Map<String, Object?>? snapshot;
    if (_isAndroid) {
      try {
        snapshot = await _channel.invokeMapMethod<String, Object?>('read');
      } on PlatformException {
        // Other profile sections remain available when settings cannot be read.
      } on MissingPluginException {
        // The settings channel is only available on Android.
      }
    }
    if (!mounted) return;
    setState(() {
      if (!statusOnly) {
        _signedIn = snapshot?['signedIn'] == true;
        _name = snapshot?['displayName'] as String? ?? _defaultName;
      }
      _version = snapshot?['version'] as String? ?? _version;
      _notificationEnabled = snapshot?['notificationEnabled'] as bool?;
      _loading = false;
    });
  }

  Future<void> _save({required bool signedIn, required String name}) async {
    setState(() => _saving = true);
    try {
      await _channel.invokeMethod<void>('saveDemo', {
        'signedIn': signedIn,
        'displayName': name,
      });
      if (!mounted) return;
      setState(() {
        _signedIn = signedIn;
        _name = name;
      });
    } on PlatformException {
      if (mounted) _message('Profil demo belum bisa disimpan.');
    } on MissingPluginException {
      if (mounted) _message('Profil demo tersedia di Android.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _editName([AccountSession? session]) async {
    final form = GlobalKey<FormState>();
    final current = session?.account?.name ?? _name;
    var value = current;
    final name = await showDialog<String>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Edit profil'),
        content: Form(
          key: form,
          child: TextFormField(
            initialValue: current,
            autofocus: true,
            maxLength: 40,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Nama tampilan'),
            onChanged: (name) => value = name,
            validator: (name) =>
                (name ?? '').trim().isEmpty ? 'Isi nama tampilan.' : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (form.currentState!.validate()) {
                Navigator.of(dialog).pop(value.trim());
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (mounted && name != null && name != current) {
      if (session == null) {
        await _save(signedIn: true, name: name);
      } else if (!await session.rename(name) && mounted) {
        _message(session.error ?? 'Nama belum bisa diperbarui.');
      }
    }
  }

  Future<void> _openNotificationSettings() async {
    try {
      final opened = await _channel.invokeMethod<bool>(
        'openNotificationSettings',
      );
      if (opened == true || !mounted) return;
    } on PlatformException {
      if (!mounted) return;
    } on MissingPluginException {
      if (!mounted) return;
    }
    _message('Pengaturan notifikasi belum bisa dibuka.');
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void _openInfo(String title, List<(String, String)> sections) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: _profileAppBar(title),
          body: _profileBody([
            for (final (heading, description) in sections)
              Container(
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: AppColors.warmDivider),
                  ),
                ),
                padding: const EdgeInsets.symmetric(vertical: AppSpace.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ProfileHeading(heading),
                    const SizedBox(height: AppSpace.xs),
                    Text(description, style: AppText.bodyMuted),
                  ],
                ),
              ),
          ]),
        ),
      ),
    );
  }

  void _openPrivacy() => _openInfo('Privasi & data', const [
    (
      'Akun demo',
      'Akun demo menyertakan contoh riwayat dan ulasan. Akun, riwayat, dan ulasan disimpan di server lokal Sela.',
    ),
    (
      'Data di perangkat',
      'Simpanan tempat, tempat pribadi, dan jadwal pengingat disimpan di perangkat. Data ini dapat dipakai dari mode tamu dan akun demo pada perangkat yang sama.',
    ),
    (
      'Katalog dan peta',
      'Sela meminta daftar tempat dari REST API. Peta memakai koordinat tempat di katalog dan peta dasar yang disertakan dalam aplikasi.',
    ),
    (
      'Izin notifikasi',
      'Android memakai izin notifikasi untuk menampilkan pengingat yang lu jadwalkan dari detail tempat atau tab Pengingat.',
    ),
  ]);

  void _openAbout() => _openInfo('Tentang Sela', [
    (
      'Sela',
      'Direktori tempat belajar di Malang buat nugas mandiri dan diskusi kelompok.',
    ),
    if (_version case final version?) ('Versi aplikasi', version),
    (
      'Sumber katalog',
      'Tautan pengelola dan tanggal pengecekan rating tersedia di halaman detail tiap tempat yang memiliki sumber.',
    ),
    (
      'Sumber peta',
      '© OpenStreetMap contributors melalui OpenFreeMap. Pin memakai koordinat yang disertakan pada katalog.',
    ),
  ]);

  void _openAccount({bool register = false}) {
    Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => AccountPage(register: register)),
    );
  }

  List<Widget> _visitHistory(AccountSession session) {
    final catalog = {
      for (final place in PlannerScope.of(context).savedCatalog(widget.places))
        place.id: place,
    };
    return [
      const SizedBox(height: AppSpace.xl),
      const _ProfileHeading('Riwayat kunjungan'),
      const SizedBox(height: AppSpace.sm),
      if (session.account == null)
        const Text(
          'Masuk untuk melihat riwayat kunjungan.',
          style: AppText.bodyMuted,
        )
      else if (session.visits.isEmpty)
        const Text(
          'Belum ada kunjungan. Buka detail tempat untuk mencatatnya.',
          style: AppText.bodyMuted,
        )
      else
        for (final visit in session.visits)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.sm),
            child: _VisitCard(
              visit: visit,
              place: catalog[visit.placeId],
              onOpen: catalog[visit.placeId] == null
                  ? null
                  : () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => PlaceDetailPage(
                            place: catalog[visit.placeId]!,
                            dataNote: '',
                          ),
                        ),
                      );
                    },
              onReview: session.busy
                  ? null
                  : () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ReviewPage(
                            visit: visit,
                            placeName:
                                catalog[visit.placeId]?.name ??
                                'Tempat di katalog',
                          ),
                        ),
                      );
                    },
            ),
          ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final session = AccountScope.maybeOf(context);
    final member = session?.account;
    final status = switch (_notificationEnabled) {
      true => 'Aktif · Buka pengaturan Android',
      false => 'Nonaktif · Buka pengaturan Android',
      null => _isAndroid ? 'Buka pengaturan Android' : 'Tersedia di Android',
    };
    final canEdit = _isAndroid && !_loading && !_saving;

    return Scaffold(
      appBar: _profileAppBar('Profil'),
      body: _profileBody([
        const _ProfileHeading('Akun', large: true),
        const SizedBox(height: AppSpace.md),
        _ProfileAccountCard(
          name: session == null
              ? (_signedIn ? _name : 'Tamu')
              : member?.name ?? 'Akun Sela',
          email: session == null
              ? (_signedIn ? _demoEmail : null)
              : member?.email,
          signedIn: session == null ? _signedIn : member != null,
          demo: session == null ? _signedIn : member?.demo == true,
          guestDescription: session != null
              ? (member != null
                    ? 'Akun demo'
                    : 'Riwayat kunjungan dan ulasan ada di sini.')
              : _loading
              ? 'Memuat akun…'
              : _isAndroid
              ? 'Akun demo tersimpan di perangkat ini.'
              : 'Akun demo tersedia di Android.',
          actions: session != null
              ? Wrap(
                  spacing: AppSpace.sm,
                  runSpacing: AppSpace.sm,
                  children: member == null
                      ? [
                          FilledButton(
                            onPressed: session.busy ? null : _openAccount,
                            child: const Text('Masuk'),
                          ),
                          OutlinedButton(
                            onPressed: session.busy
                                ? null
                                : () => _openAccount(register: true),
                            child: const Text('Daftar'),
                          ),
                        ]
                      : [
                          OutlinedButton(
                            onPressed: session.busy
                                ? null
                                : () => _editName(session),
                            child: const Text('Edit profil'),
                          ),
                          OutlinedButton(
                            onPressed: session.busy ? null : session.signOut,
                            child: const Text('Keluar'),
                          ),
                        ],
                )
              : _signedIn
              ? Wrap(
                  spacing: AppSpace.sm,
                  runSpacing: AppSpace.sm,
                  children: [
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.input),
                        ),
                      ),
                      onPressed: canEdit ? _editName : null,
                      child: const Text('Edit profil'),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        foregroundColor: AppColors.inkMuted,
                      ),
                      onPressed: canEdit
                          ? () => _save(signedIn: false, name: _name)
                          : null,
                      child: const Text('Keluar'),
                    ),
                  ],
                )
              : FilledButton.icon(
                  onPressed: canEdit
                      ? () => _save(signedIn: true, name: _name)
                      : null,
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                  label: const Text('Masuk untuk demo'),
                ),
        ),
        if (session != null) ..._visitHistory(session),
        const SizedBox(height: AppSpace.xxl),
        const _ProfileHeading('Pengaturan'),
        const SizedBox(height: AppSpace.md),
        const Divider(color: AppColors.warmDivider),
        _ProfileSetting(
          icon: Icons.notifications_none_rounded,
          title: 'Notifikasi pengingat',
          detail: status,
          onTap: _isAndroid ? _openNotificationSettings : null,
        ),
        _ProfileSetting(
          icon: Icons.privacy_tip_outlined,
          title: 'Privasi & data',
          onTap: _openPrivacy,
        ),
        _ProfileSetting(
          icon: Icons.info_outline_rounded,
          title: 'Tentang Sela',
          onTap: _openAbout,
        ),
      ]),
    );
  }
}

class _ProfileHeading extends StatelessWidget {
  const _ProfileHeading(this.label, {this.large = false});

  final String label;
  final bool large;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(label, style: large ? AppText.title : AppText.sectionTitle),
  );
}

class _ProfileAccountCard extends StatelessWidget {
  const _ProfileAccountCard({
    required this.name,
    required this.email,
    required this.guestDescription,
    required this.actions,
    required this.signedIn,
    required this.demo,
  });

  final String name;
  final String? email;
  final String guestDescription;
  final Widget actions;
  final bool signedIn;
  final bool demo;

  @override
  Widget build(BuildContext context) {
    final accountEmail = email;
    return Card(
      clipBehavior: Clip.antiAlias,
      color: AppColors.primarySoft,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: const BorderSide(color: AppColors.warmBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: AppColors.primarySoft,
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.lg),
              child: Row(
                children: [
                  ExcludeSemantics(
                    child: Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: !signedIn || name.isEmpty
                          ? const Icon(
                              Icons.person_outline_rounded,
                              color: AppColors.primaryPressed,
                              size: 29,
                            )
                          : Padding(
                              padding: const EdgeInsets.all(AppSpace.sm),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  name.characters.first.toUpperCase(),
                                  style: AppText.title.copyWith(
                                    color: AppColors.primaryPressed,
                                  ),
                                ),
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: AppSpace.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (demo && accountEmail != null)
                          Text(
                            'Akun demo',
                            style: AppText.caption.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.inkMuted,
                            ),
                          ),
                        Text(
                          name,
                          style: AppText.title.copyWith(
                            color: AppColors.ink,
                            fontSize: 23,
                          ),
                        ),
                        Text(
                          accountEmail ?? guestDescription,
                          style: AppText.bodyMuted.copyWith(
                            color: AppColors.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpace.md),
            child: Align(alignment: Alignment.centerLeft, child: actions),
          ),
        ],
      ),
    );
  }
}

class _ProfileSetting extends StatelessWidget {
  const _ProfileSetting({
    required this.icon,
    required this.title,
    required this.onTap,
    this.detail,
  });

  final IconData icon;
  final String title;
  final String? detail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          onTap: onTap,
          enabled: onTap != null,
          minTileHeight: 62,
          minVerticalPadding: AppSpace.md,
          contentPadding: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
          horizontalTitleGap: AppSpace.md,
          leading: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.warmSurface,
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          title: Text(title, style: AppText.label.copyWith(fontSize: 15)),
          subtitle: detail == null
              ? null
              : Text(detail!, style: AppText.caption),
          trailing: onTap == null
              ? null
              : const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.inkMuted,
                  size: 21,
                ),
        ),
        const Divider(color: AppColors.warmDivider),
      ],
    );
  }
}

AppBar _profileAppBar(String title) => AppBar(
  title: Text(title, style: AppText.sectionTitle),
  centerTitle: true,
  backgroundColor: AppColors.header,
  surfaceTintColor: Colors.transparent,
  systemOverlayStyle: SystemUiOverlayStyle.dark,
  shape: const Border(
    bottom: BorderSide(color: AppColors.headerRule, width: 2),
  ),
);

Widget _profileBody(List<Widget> children) => SafeArea(
  top: false,
  child: Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.lg,
          AppSpace.xl,
          AppSpace.lg,
          AppSpace.xxl,
        ),
        children: children,
      ),
    ),
  ),
);

class _VisitCard extends StatelessWidget {
  const _VisitCard({
    required this.visit,
    required this.place,
    this.onOpen,
    this.onReview,
  });

  final PlaceVisit visit;
  final Place? place;
  final VoidCallback? onOpen;
  final VoidCallback? onReview;

  @override
  Widget build(BuildContext context) {
    final destination = place;
    final date = MaterialLocalizations.of(context)
        .formatShortDate(visit.visitedAt);
    final stars = visit.stars;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpace.sm,
          children: [
            InkWell(
              onTap: onOpen,
              borderRadius: BorderRadius.circular(AppRadius.input),
              child: Row(
                children: [
                  if (destination != null) ...[
                    PlaceImage(
                      place: destination,
                      height: 54,
                      width: 54,
                      borderRadius: 12,
                    ),
                    const SizedBox(width: AppSpace.md),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          destination == null
                              ? date
                              : '${destination.area} · $date',
                          style: AppText.caption,
                        ),
                        Text(
                          destination?.name ?? 'Tempat di katalog',
                          style: AppText.cardTitle,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (stars != null)
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(AppRadius.input),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpace.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '★ $stars dari 5',
                        style: AppText.label.copyWith(color: AppColors.primary),
                      ),
                      if (visit.review case final text?)
                        Text(text, style: AppText.bodyMuted),
                    ],
                  ),
                ),
              ),
            OutlinedButton(
              onPressed: onReview,
              child: Text(stars == null ? 'Tulis ulasan' : 'Edit ulasan'),
            ),
          ],
        ),
      ),
    );
  }
}
