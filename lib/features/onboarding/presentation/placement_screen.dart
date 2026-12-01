import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/audio/audio_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/big_button.dart';
import '../../../shared/widgets/glyph_button.dart';
import '../../../shared/widgets/prompt_bubble.dart';
import '../../../shared/widgets/screen_body.dart';
import '../../auth/presentation/auth_form_support.dart';
import '../../learner/application/learner_controller.dart';
import '../application/onboarding_providers.dart';
import '../data/onboarding_models.dart';

/// Short, low-pressure placement. "I'm not sure" is always a fine answer.
/// When it finishes, the child profile is saved and the router moves to Home.
class PlacementScreen extends ConsumerStatefulWidget {
  const PlacementScreen({super.key});

  @override
  ConsumerState<PlacementScreen> createState() => _PlacementScreenState();
}

class _PlacementScreenState extends ConsumerState<PlacementScreen> {
  int _i = 0;
  int _known = 0;
  bool _saving = false;

  Future<void> _next(bool correct) async {
    final known = _known + (correct ? 1 : 0);
    if (_i + 1 >= kPlacementQuestions.length) {
      final d = ref.read(childDraftProvider)!;
      // Read before awaiting: the router may leave this screen as soon as the child exists.
      final draft = ref.read(childDraftProvider.notifier);
      final adding = ref.read(addingChildProvider.notifier);
      setState(() => _saving = true);
      try {
        await ref.read(learnerControllerProvider.notifier).createChild(
              nickname: d.nickname,
              avatar: d.avatar,
              ageBand: d.ageBand,
              known: known,
            );
        // The router moves on once the child exists.
        draft.state = null;
        adding.state = false;
      } catch (e) {
        if (!mounted) return;
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyError(e))));
      }
    } else {
      setState(() {
        _known = known;
        _i++;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = kPlacementQuestions[_i];
    return Scaffold(
      body: ScreenBody(center: true, children: [
        SizedBox(
          width: double.infinity,
          child: PromptBubble(Cue('pl$_i', 'Can you find the letter ${q.target}?')),
        ),
        Wrap(
          spacing: 14,
          runSpacing: 14,
          alignment: WrapAlignment.center,
          children: [
            for (final o in q.options)
              GlyphButton(
                label: 'Letter $o',
                onTap: _saving ? () {} : () => _next(o == q.target),
                child: Text(
                  o,
                  style: const TextStyle(
                    fontSize: 56,
                    fontWeight: FontWeight.w700,
                    color: AppColors.blueDeep,
                  ),
                ),
              ),
          ],
        ),
        BigButton("I'm not sure",
            kind: BigButtonKind.secondary, onPressed: _saving ? null : () => _next(false)),
        if (_saving) const CircularProgressIndicator(),
        Text(
          'Question ${_i + 1} of ${kPlacementQuestions.length}. There are no wrong answers here.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ]),
    );
  }
}
