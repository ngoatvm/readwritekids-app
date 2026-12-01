/// Details collected on the child setup screen, held until placement finishes.
class ChildDraft {
  final String nickname;
  final String avatar;
  final String ageBand;
  const ChildDraft({
    required this.nickname,
    required this.avatar,
    required this.ageBand,
  });
}

/// One low-pressure placement question: find [target] among [options].
class PlacementQuestion {
  final String target;
  final List<String> options;
  const PlacementQuestion(this.target, this.options);
}

/// Letter-recognition check. Sets the starting level only; never a score shown
/// to the child.
const List<PlacementQuestion> kPlacementQuestions = [
  PlacementQuestion('A', ['M', 'A', 'S']),
  PlacementQuestion('M', ['S', 'A', 'M']),
  PlacementQuestion('S', ['S', 'M', 'A']),
];
