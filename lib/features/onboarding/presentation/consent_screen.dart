import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/big_button.dart';
import '../../../shared/widgets/screen_body.dart';
import '../../auth/presentation/auth_form_support.dart';
import '../../learner/application/learner_controller.dart';
import '../data/consent_notice.dart';

/// Caregiver consent. The version accepted comes from the server, and only when this app
/// displays that exact version of the notice. Draft wording: needs legal review (POPIA).
class ConsentScreen extends ConsumerStatefulWidget {
  const ConsentScreen({super.key});

  @override
  ConsumerState<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends ConsumerState<ConsentScreen> {
  bool _caregiver = false;
  bool _consent = false;
  bool _busy = false;
  bool _loading = true;
  String? _serverVersion;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final status = await ref.read(learnerControllerProvider.notifier).loadConsentStatus();
      if (mounted) setState(() => _serverVersion = status.currentVersion);
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  bool get _outdated => _serverVersion != null && _serverVersion != kBundledNoticeVersion;

  Future<void> _continue() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(learnerControllerProvider.notifier).acceptConsent(kBundledNoticeVersion);
      if (mounted) context.go('/child-setup');
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final ready = _serverVersion != null && !_outdated;
    return Scaffold(
      body: ScreenBody(children: [
        Text('For grown-ups', style: t.headlineMedium),
        Text(
          'ReadWrite Kids collects as little as possible: a nickname, an avatar, an age band and '
          'learning progress.',
          style: t.bodyLarge,
        ),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final b in kNoticeBullets)
                Padding(padding: const EdgeInsets.only(bottom: 6), child: Text('• $b')),
            ],
          ),
        ),
        if (_loading) const Center(child: CircularProgressIndicator()),
        if (_outdated)
          const FormError('This version of the app needs an update before it can ask for consent.'),
        if (!_loading && _serverVersion == null) ...[
          FormError(_error),
          BigButton('Try again', kind: BigButtonKind.secondary, onPressed: _load),
        ],
        if (ready) ...[
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _caregiver,
            onChanged: (v) => setState(() => _caregiver = v ?? false),
            title: const Text('I am the parent or legal caregiver of the child who will use this app.'),
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _consent,
            onChanged: (v) => setState(() => _consent = v ?? false),
            title: const Text('I consent to the data described above being stored for my child.'),
          ),
          FormError(_error),
          BigButton(_busy ? 'Saving…' : 'Continue',
              onPressed: _caregiver && _consent && !_busy ? _continue : null),
        ],
      ]),
    );
  }
}
