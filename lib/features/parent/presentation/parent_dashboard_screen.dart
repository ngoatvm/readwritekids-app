import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/utils/dates.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/avatar_badge.dart';
import '../../../shared/widgets/big_button.dart';
import '../../../shared/widgets/child_picker.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/screen_body.dart';
import '../../auth/application/auth_controller.dart';
import '../../auth/presentation/auth_form_support.dart';
import '../../learner/application/learner_controller.dart';
import '../../learner/data/learner_models.dart';
import '../../onboarding/application/onboarding_providers.dart';
import '../../lessons/data/lesson_models.dart';
import '../../sync/application/sync_controller.dart';
import '../application/parent_providers.dart';
import '../application/recommendation.dart';
import '../data/dashboard_models.dart';

/// Progress, settings, sync and data controls for the caregiver. Reached through the parent gate.
class ParentDashboardScreen extends ConsumerWidget {
  const ParentDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final learner = ref.watch(learnerControllerProvider);
    final child = learner.child;
    if (child == null) return const Scaffold(body: SizedBox.shrink());
    final auth = ref.watch(authControllerProvider);
    final data = ref.watch(dashboardProvider);
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Grown-ups area'), backgroundColor: Colors.transparent),
      body: ScreenBody(children: [
        Row(children: [
          AvatarBadge(child.avatar),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(child.nickname, style: t.headlineMedium),
              Text('Age ${child.ageBand}', style: t.bodySmall),
            ]),
          ),
        ]),
        if (auth.status != AuthStatus.authenticated) const _SignInBanner(),
        const _VerifyEmailCard(),
        const _ChildrenCard(),
        ...data.when(
          loading: () => [const Center(child: CircularProgressIndicator())],
          error: (e, _) => [
            AppCard(child: Text('Could not load progress. $e')),
            BigButton('Try again', kind: BigButtonKind.secondary, onPressed: () => ref.invalidate(dashboardProvider)),
          ],
          data: (d) => _progressSections(context, ref, d),
        ),
        const _SyncCard(),
        const _SettingsCard(),
        const _DataCard(),
      ]),
    );
  }

  List<Widget> _progressSections(BuildContext context, WidgetRef ref, DashboardData d) {
    final t = Theme.of(context).textTheme;
    final rec = recommendNext(d);
    return [
      if (!d.fromServer)
        Text('Showing what is saved on this device. It may be missing results from other devices.', style: t.bodySmall),
      _Section(
        title: 'Recommended next',
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(rec.title, style: t.titleLarge),
          const SizedBox(height: 4),
          Text(rec.reason, style: t.bodyMedium),
          if (rec.lessonId != null) ...[
            const SizedBox(height: 12),
            BigButton('Start lesson', onPressed: () => context.push('/lesson/${rec.lessonId}')),
          ],
        ]),
      ),
      _Section(
        title: 'Going well',
        child: d.goingWell.isEmpty
            ? Text('Nothing here yet. Skills appear after the first lesson.', style: t.bodySmall)
            : _SkillList(skills: d.goingWell),
      ),
      _Section(
        title: 'Needs a little more practice',
        child: d.needsPractice.isEmpty
            ? Text('Nothing right now.', style: t.bodySmall)
            : _SkillList(skills: d.needsPractice),
      ),
      _Section(
        title: 'Try at home',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final tip in homePracticeTips(d))
              Padding(padding: const EdgeInsets.only(bottom: 6), child: Text('• $tip')),
          ],
        ),
      ),
      _Section(
        title: 'Recent activity',
        child: d.recent.isEmpty
            ? Text('No lessons finished yet.', style: t.bodySmall)
            : Column(children: [
                for (final a in d.recent)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Text(lessonNameForId(a.lessonId)),
                    subtitle: Text(friendlyDate(a.finishedAt)),
                    trailing: Text(
                      a.outcome == Outcome.secure ? 'Doing well' : 'More practice helps',
                      style: TextStyle(color: a.outcome == Outcome.secure ? AppColors.green : AppColors.textSecondary),
                    ),
                  ),
              ]),
      ),
    ];
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;
  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) => AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          child,
        ]),
      );
}

class _SkillList extends StatelessWidget {
  final List<DashboardSkill> skills;
  const _SkillList({required this.skills});

  static String _label(SkillLevel l) => switch (l) {
        SkillLevel.secure => 'Strong',
        SkillLevel.consolidating => 'Getting there',
        SkillLevel.developing => 'Practising',
        SkillLevel.newSkill => 'New',
      };

  @override
  Widget build(BuildContext context) => Column(children: [
        for (final s in skills)
          ListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: Text(s.title),
            trailing: Text(_label(s.level), style: const TextStyle(color: AppColors.textSecondary)),
          ),
      ]);
}

/// Asks the caregiver to confirm their email. Lessons are never blocked by it.
class _VerifyEmailCard extends ConsumerStatefulWidget {
  const _VerifyEmailCard();

  @override
  ConsumerState<_VerifyEmailCard> createState() => _VerifyEmailCardState();
}

class _VerifyEmailCardState extends ConsumerState<_VerifyEmailCard> {
  bool _busy = false;
  String? _message;

  Future<void> _resend() async {
    setState(() => _busy = true);
    try {
      await ref.read(authControllerProvider.notifier).resendVerification();
      _message = 'If it is not there already, we sent a new link. Check your spam folder too.';
    } catch (e) {
      _message = friendlyError(e);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final caregiver = ref.watch(authControllerProvider.select((s) => s.caregiver));
    if (caregiver == null || caregiver.emailVerified) return const SizedBox.shrink();
    final t = Theme.of(context).textTheme;
    return _Section(
      title: 'Confirm your email',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Confirm ${caregiver.email} so you can get back in if you forget your password. '
            'Open the link we emailed you.'),
        const SizedBox(height: 8),
        BigButton('Send the link again', kind: BigButtonKind.secondary, onPressed: _busy ? null : _resend),
        const SizedBox(height: 8),
        BigButton(
          'I have confirmed it',
          kind: BigButtonKind.secondary,
          onPressed: () => ref.read(authControllerProvider.notifier).refreshCaregiver(),
        ),
        if (_message != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_message!, style: t.bodySmall)),
      ]),
    );
  }
}

/// Choose who is learning, or add another child (up to six).
class _ChildrenCard extends ConsumerWidget {
  const _ChildrenCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final count = ref.watch(learnerControllerProvider.select((s) => s.children.length));
    final signedIn = ref.watch(authControllerProvider.select((s) => s.status == AuthStatus.authenticated));
    return _Section(
      title: 'Children',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const ChildPicker(),
        const SizedBox(height: 12),
        if (count < kMaxChildren)
          BigButton(
            'Add another child',
            kind: BigButtonKind.secondary,
            onPressed: signedIn
                ? () {
                    ref.read(addingChildProvider.notifier).state = true;
                    context.go('/child-setup');
                  }
                : null,
          )
        else
          Text('An account can have up to $kMaxChildren children.', style: t.bodySmall),
        if (!signedIn) Text('Sign in to add a child.', style: t.bodySmall),
      ]),
    );
  }
}

class _SignInBanner extends StatelessWidget {
  const _SignInBanner();

  @override
  Widget build(BuildContext context) => AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('You are signed out. Results are saved on this device and will upload after you sign in.'),
          const SizedBox(height: 12),
          BigButton('Sign in', onPressed: () => context.push('/reauth')),
        ]),
      );
}

class _SyncCard extends ConsumerWidget {
  const _SyncCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final pending = ref.watch(learnerControllerProvider.select((s) => s.pendingSync));
    final sync = ref.watch(syncControllerProvider);
    final signedIn = ref.watch(authControllerProvider.select((s) => s.status == AuthStatus.authenticated));
    final busy = sync.status == SyncStatus.syncing;
    return _Section(
      title: 'Sync',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(pending == 0 ? 'Everything is saved to your account.' : '$pending result(s) waiting to upload.'),
        if (sync.lastSyncedAt != null) Text('Last synced ${friendlyDate(sync.lastSyncedAt!)}.', style: t.bodySmall),
        if (sync.error != null) Text(sync.error!, style: t.bodySmall),
        const SizedBox(height: 8),
        BigButton(
          busy ? 'Syncing…' : 'Sync now',
          kind: BigButtonKind.secondary,
          onPressed: signedIn && !busy ? () => ref.read(syncControllerProvider.notifier).syncNow() : null,
        ),
      ]),
    );
  }
}

class _SettingsCard extends ConsumerWidget {
  const _SettingsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final muted = ref.watch(learnerControllerProvider.select((s) => s.muted));
    return _Section(
      title: 'Settings',
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        value: !muted,
        onChanged: (_) => ref.read(learnerControllerProvider.notifier).toggleMute(),
        title: const Text('Sound on (captions always show)'),
      ),
    );
  }
}

/// Consent, deletion, sign-out. Every destructive action asks first.
class _DataCard extends ConsumerWidget {
  const _DataCard();

  void _toast(BuildContext context, String message) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

  Future<void> _run(BuildContext context, Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      if (context.mounted) _toast(context, friendlyError(e));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final learner = ref.watch(learnerControllerProvider);
    final signedIn = ref.watch(authControllerProvider.select((s) => s.status == AuthStatus.authenticated));
    final name = learner.child?.nickname ?? 'your child';
    final consent = learner.consent;
    const needSignIn = 'Sign in first to do this.';

    return _Section(
      title: 'Privacy and data',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
          consent == null
              ? 'Consent: not given.'
              : 'Consent given ${friendlyDate(consent.at)} (notice ${consent.version}).',
          style: t.bodyMedium,
        ),
        const SizedBox(height: 12),
        BigButton('Download a copy of our data', kind: BigButtonKind.secondary, onPressed: () async {
          if (!signedIn) return _toast(context, needSignIn);
          await _run(context, () async {
            final json = await ref.read(authControllerProvider.notifier).exportAccount();
            // From memory, so it works on phones and in the browser (which has no temp folder).
            await SharePlus.instance.share(ShareParams(
              files: [
                XFile.fromData(utf8.encode(json), name: 'readwrite-kids-data.json', mimeType: 'application/json'),
              ],
              fileNameOverrides: ['readwrite-kids-data.json'],
              subject: 'ReadWrite Kids data',
            ));
          });
        }),
        const SizedBox(height: 12),
        BigButton('Withdraw consent', kind: BigButtonKind.secondary, onPressed: () async {
          if (!signedIn) return _toast(context, needSignIn);
          final ok = await confirmDialog(
            context,
            title: 'Withdraw consent?',
            message: 'Lessons stop until you give consent again. Saved progress is kept until you delete it.',
            confirmLabel: 'Withdraw',
          );
          if (ok && context.mounted) {
            await _run(context, () => ref.read(learnerControllerProvider.notifier).revokeConsent());
          }
        }),
        const SizedBox(height: 12),
        BigButton('Delete $name\'s data', kind: BigButtonKind.danger, onPressed: () async {
          if (!signedIn) return _toast(context, needSignIn);
          final ok = await confirmDialog(
            context,
            title: 'Delete $name\'s data?',
            message: 'This permanently removes $name\'s profile and all progress from your account '
                'and this device. It cannot be undone.',
            confirmLabel: 'Delete',
            danger: true,
          );
          if (ok && context.mounted) {
            await _run(context, () => ref.read(learnerControllerProvider.notifier).deleteChild());
          }
        }),
        const SizedBox(height: 12),
        BigButton('Sign out', kind: BigButtonKind.secondary, onPressed: () async {
          final pending = learner.pendingSync;
          final ok = await confirmDialog(
            context,
            title: 'Sign out?',
            message: pending > 0
                ? '$pending result(s) have not uploaded yet and will be lost if you sign out now. '
                    'Sync first, or sign out anyway.'
                : 'This removes $name\'s data from this device. It stays safe in your account.',
            confirmLabel: 'Sign out',
            danger: pending > 0,
          );
          if (ok && context.mounted) await ref.read(authControllerProvider.notifier).signOut();
        }),
        const SizedBox(height: 12),
        BigButton('Delete my account', kind: BigButtonKind.danger, onPressed: () async {
          if (!signedIn) return _toast(context, needSignIn);
          final password = await passwordDialog(
            context,
            title: 'Delete your account?',
            message: 'This permanently deletes your account and every child profile and result. '
                'Type your password to confirm.',
          );
          if (password != null && context.mounted) {
            await _run(context, () => ref.read(authControllerProvider.notifier).deleteAccount(password));
          }
        }),
      ]),
    );
  }
}
