import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../learner/application/learner_controller.dart';
import '../../profile/presentation/profile_tab.dart';
import 'home_tab.dart';
import 'journey_tab.dart';
import 'rewards_tab.dart';

/// Bottom-tab shell: Home, Journey, Stickers, Me.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _index = 0;

  void _startLesson(String lessonId) => context.push('/lesson/$lessonId');

  @override
  Widget build(BuildContext context) {
    final learner = ref.watch(learnerControllerProvider);
    if (learner.child == null) return const SizedBox.shrink();

    final pages = <Widget>[
      HomeTab(
        learner: learner,
        onStartLesson: _startLesson,
        onOpenJourney: () => setState(() => _index = 1),
      ),
      JourneyTab(learner: learner, onStartLesson: _startLesson),
      RewardsTab(learner: learner),
      const ProfileTab(),
    ];

    return Scaffold(
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
              icon: Text('🏠', style: TextStyle(fontSize: 26)), label: 'Home'),
          NavigationDestination(
              icon: Text('🗺️', style: TextStyle(fontSize: 26)), label: 'Journey'),
          NavigationDestination(
              icon: Text('⭐', style: TextStyle(fontSize: 26)), label: 'Stickers'),
          NavigationDestination(
              icon: Text('🙂', style: TextStyle(fontSize: 26)), label: 'Me'),
        ],
      ),
    );
  }
}
