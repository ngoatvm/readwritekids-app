import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/audio_service.dart';
import '../../core/providers/core_providers.dart';
import 'app_card.dart';

/// Mascot speech bubble. Shows the caption and speaks the cue when it first
/// appears or changes. The replay button speaks it again.
class PromptBubble extends ConsumerStatefulWidget {
  final Cue cue;
  const PromptBubble(this.cue, {super.key});

  @override
  ConsumerState<PromptBubble> createState() => _PromptBubbleState();
}

class _PromptBubbleState extends ConsumerState<PromptBubble> {
  late final AudioService _audio = ref.read(audioServiceProvider);

  @override
  void initState() {
    super.initState();
    _audio.say(widget.cue);
  }

  @override
  void didUpdateWidget(PromptBubble old) {
    super.didUpdateWidget(old);
    if (old.cue.id != widget.cue.id) _audio.say(widget.cue);
  }

  @override
  void dispose() {
    _audio.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const ExcludeSemantics(child: Text('🦉', style: TextStyle(fontSize: 48))),
        const SizedBox(width: 8),
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: AppCard(
              padding: const EdgeInsets.all(14),
              child: Text(widget.cue.text,
                  style: Theme.of(context).textTheme.bodyLarge),
            ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton.filled(
          tooltip: 'Hear it again',
          style: IconButton.styleFrom(
            backgroundColor: Colors.white,
            minimumSize: const Size(52, 52),
          ),
          onPressed: () => _audio.say(widget.cue),
          icon: const Text('🔊', style: TextStyle(fontSize: 22)),
        ),
      ],
    );
  }
}
