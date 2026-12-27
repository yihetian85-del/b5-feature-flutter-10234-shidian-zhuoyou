library;

import 'package:material_ui/material_ui.dart';

import 'alt_game_library.dart';
import 'alt_history_page.dart';
import 'alt_session_page.dart';
import 'alt_workspace.dart';

class AltScoreShell extends StatelessWidget {
  const AltScoreShell({super.key, required this.workspace});

  final AltScoreWorkspace workspace;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AltScoreState>(
      valueListenable: workspace.value,
      builder: (context, state, _) {
        if (state.loading) {
          return _loadingScaffold();
        }
        if (state.loadError != null) {
          return _errorScaffold(state.loadError!);
        }
        final activeId = state.activeSession?.id ?? 'none';
        return Scaffold(
          appBar: AppBar(title: const Text('拾点桌游角')),
          body: IndexedStack(
            index: state.tabIndex,
            children: [
              AltGameLibrary(workspace: workspace, state: state),
              AltSessionPage(
                key: ValueKey<String>('alt-session-$activeId'),
                workspace: workspace,
                state: state,
              ),
              AltHistoryPage(workspace: workspace, state: state),
            ],
          ),
          bottomNavigationBar: _AltNavigationBar(
            workspace: workspace,
            selectedIndex: state.tabIndex,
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

  Widget _errorScaffold(String message) {
    return Scaffold(
      appBar: AppBar(title: const Text('拾点桌游角')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                message,
                key: const Key('app-error'),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                key: const Key('app-retry-button'),
                onPressed: workspace.retry,
                child: const Text('重试'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AltNavigationBar extends StatelessWidget {
  const _AltNavigationBar({
    required this.workspace,
    required this.selectedIndex,
  });

  final AltScoreWorkspace workspace;
  final int selectedIndex;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      key: const Key('app-bottom-navigation'),
      elevation: 5,
      color: scheme.surfaceContainer,
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: _AltNavItem(
                buttonKey: 'nav-games',
                icon: Icons.casino_outlined,
                label: '游戏库',
                selected: selectedIndex == 0,
                onTap: () => workspace.setTab(0),
              ),
            ),
            Expanded(
              child: _AltNavItem(
                buttonKey: 'nav-session',
                icon: Icons.scoreboard_outlined,
                label: '对局',
                selected: selectedIndex == 1,
                onTap: () => workspace.setTab(1),
              ),
            ),
            Expanded(
              child: _AltNavItem(
                buttonKey: 'nav-history',
                icon: Icons.history,
                label: '历史',
                selected: selectedIndex == 2,
                onTap: () => workspace.setTab(2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AltNavItem extends StatelessWidget {
  const _AltNavItem({
    required this.buttonKey,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String buttonKey;
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = selected ? scheme.primary : scheme.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        key: Key(buttonKey),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 3),
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: color,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
