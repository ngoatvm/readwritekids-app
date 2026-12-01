import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/onboarding_models.dart';

/// Child details entered on the setup screen, read by the placement screen.
final childDraftProvider = StateProvider<ChildDraft?>((ref) => null);

/// True while a grown-up adds another child to an account that is already set up.
final addingChildProvider = StateProvider<bool>((ref) => false);
