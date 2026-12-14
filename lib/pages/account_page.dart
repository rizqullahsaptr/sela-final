import 'package:flutter/material.dart';

import '../data/account_session.dart';
import '../theme/app_theme.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key, this.register = false});

  final bool register;

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _showPassword = false;
  bool _attempted = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit(AccountSession session, {bool demo = false}) async {
    if (!demo && !_form.currentState!.validate()) return;
    setState(() => _attempted = true);
    final success = demo
        ? await session.useDemo()
        : await session.signIn(
            email: _email.text.trim(),
            password: _password.text,
            name: widget.register ? _name.text.trim() : null,
          );
    if (mounted && success) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final session = AccountScope.maybeOf(context)!;
    return Scaffold(
      appBar: AppBar(title: const Text('Akun Sela')),
      body: AccountFormBody(
        children: [
          Text(
            widget.register ? 'Daftar akun' : 'Masuk ke Sela',
            style: AppText.title,
          ),
          const SizedBox(height: AppSpace.xl),
          AutofillGroup(
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpace.md,
                children: [
                  if (widget.register)
                    TextFormField(
                      controller: _name,
                      maxLength: 40,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.name],
                      decoration: const InputDecoration(
                        labelText: 'Nama tampilan',
                      ),
                      validator: (value) => (value ?? '').trim().isEmpty
                          ? 'Isi nama tampilan.'
                          : null,
                    ),
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    decoration: const InputDecoration(labelText: 'Email'),
                    validator: (value) => !(value ?? '').contains('@')
                        ? 'Isi alamat email yang valid.'
                        : null,
                  ),
                  TextFormField(
                    controller: _password,
                    obscureText: !_showPassword,
                    maxLength: 128,
                    autofillHints: [
                      widget.register
                          ? AutofillHints.newPassword
                          : AutofillHints.password,
                    ],
                    decoration: InputDecoration(
                      labelText: 'Kata sandi',
                      helperText: widget.register ? 'Minimal 8 karakter' : null,
                      counterText: '',
                      suffixIcon: IconButton(
                        tooltip: _showPassword
                            ? 'Sembunyikan kata sandi'
                            : 'Tampilkan kata sandi',
                        icon: Icon(
                          _showPassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                        onPressed: () =>
                            setState(() => _showPassword = !_showPassword),
                      ),
                    ),
                    onFieldSubmitted: (_) {
                      if (!session.busy) _submit(session);
                    },
                    validator: (value) =>
                        (value ?? '').length < 8 ? 'Minimal 8 karakter.' : null,
                  ),
                  if (_attempted && session.error != null)
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        session.error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  FilledButton(
                    onPressed: session.busy ? null : () => _submit(session),
                    child: Text(
                      session.busy
                          ? 'Tunggu sebentar…'
                          : widget.register
                          ? 'Buat akun'
                          : 'Masuk',
                    ),
                  ),
                  if (!widget.register)
                    OutlinedButton(
                      onPressed: session.busy
                          ? null
                          : () => _submit(session, demo: true),
                      child: const Text('Coba akun demo'),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ReviewPage extends StatefulWidget {
  const ReviewPage({super.key, required this.visit, required this.placeName});

  final PlaceVisit visit;
  final String placeName;

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  final _form = GlobalKey<FormState>();
  late final _input = TextEditingController(text: widget.visit.review);
  late int _stars = widget.visit.stars ?? 0;
  bool _attempted = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _save(AccountSession session) async {
    setState(() => _attempted = true);
    if (!_form.currentState!.validate() || _stars == 0) return;
    final saved = await session.saveReview(widget.visit, _stars, _input.text);
    if (mounted && saved) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final session = AccountScope.maybeOf(context)!;
    return Scaffold(
      appBar: AppBar(title: const Text('Ulas tempat')),
      body: AccountFormBody(
        children: [
          Text('Ulas kunjunganmu', style: AppText.title),
          const SizedBox(height: AppSpace.xs),
          Text(widget.placeName, style: AppText.bodyMuted),
          const SizedBox(height: AppSpace.xl),
          const Text('Rating tempat', style: AppText.label),
          const SizedBox(height: AppSpace.sm),
          Wrap(
            spacing: AppSpace.sm,
            runSpacing: AppSpace.xs,
            children: [
              for (var star = 1; star <= 5; star++)
                Semantics(
                  selected: _stars == star,
                  child: IconButton(
                    tooltip: '$star bintang',
                    style: IconButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      backgroundColor: AppColors.primarySoft,
                      foregroundColor: AppColors.primary,
                    ),
                    onPressed: session.busy
                        ? null
                        : () => setState(() => _stars = star),
                    icon: Icon(
                      star <= _stars
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.xs),
          Text(
            _stars > 0 ? '$_stars dari 5 bintang' : 'Pilih jumlah bintang',
            style: AppText.bodyMuted,
          ),
          const SizedBox(height: AppSpace.lg),
          Form(
            key: _form,
            child: TextFormField(
              controller: _input,
              minLines: 3,
              maxLines: 6,
              maxLength: 300,
              decoration: const InputDecoration(labelText: 'Pengalamanmu'),
              validator: (value) =>
                  (value ?? '').trim().isEmpty ? 'Isi ulasan singkat.' : null,
            ),
          ),
          if (_attempted && session.error != null)
            Semantics(
              liveRegion: true,
              child: Text(session.error!, style: AppText.bodyMuted),
            ),
          const SizedBox(height: AppSpace.md),
          FilledButton(
            onPressed: session.busy ? null : () => _save(session),
            child: const Text('Simpan ulasan'),
          ),
        ],
      ),
    );
  }
}

class AccountFormBody extends StatelessWidget {
  const AccountFormBody({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: ListView(
            padding: const EdgeInsets.all(AppSpace.lg),
            children: children,
          ),
        ),
      ),
    );
  }
}
