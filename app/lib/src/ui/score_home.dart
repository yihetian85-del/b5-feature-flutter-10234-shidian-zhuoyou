library;

import 'package:material_ui/material_ui.dart';

import '../state/score_controller.dart';
import 'game_library_view.dart';

class ScoreHome extends StatelessWidget {
  const ScoreHome({super.key, required this.controller});

  final ScoreController controller;

  Icon _navIcon(String key, IconData icon) => Icon(icon, key: Key(key));

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        if (controller.loading) {
          return _loadingScaffold();
        }
        if (controller.loadError != null) {
          return _errorScaffold();
        }
        return Scaffold(
          appBar: AppBar(title: const Text('拾点桌游角')),
          body: IndexedStack(
            index: controller.tabIndex,
            children: [
              GameLibraryView(controller: controller),
              const Center(child: Text('对局记分功能待实现')),
              const Center(child: Text('历史记录功能待实现')),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            key: const Key('app-bottom-navigation'),
            selectedIndex: controller.tabIndex,
            onDestinationSelected: controller.setTab,
            destinations: [
              NavigationDestination(
                icon: _navIcon('nav-games', Icons.casino_outlined),
                label: '游戏库',
              ),
              NavigationDestination(
                icon: _navIcon('nav-session', Icons.scoreboard_outlined),
                label: '对局',
              ),
              NavigationDestination(
                icon: _navIcon('nav-history', Icons.history),
                label: '历史',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _loadingScaffold() {
    return Scaffold(
      appBar: AppBar(title: const Text('拾点桌游角')),
      body: const Center(
        child: CircularProgressIndicator(key: Key('app-loading')),
      ),
    );
  }

  Widget _errorScaffold() {
    return Scaffold(
      appBar: AppBar(title: const Text('拾点桌游角')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                controller.loadError!,
                key: const Key('app-error'),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                key: const Key('app-retry-button'),
                onPressed: controller.retry,
                child: const Text('重试'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
