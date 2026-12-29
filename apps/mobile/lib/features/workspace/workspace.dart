import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

enum WorkspaceDestination {
  today('Today', '/', Icons.today_outlined),
  people('People', '/people', Icons.people_outline),
  services('Services', '/services', Icons.event_outlined),
  device('Device', '/device', Icons.settings_outlined);

  const WorkspaceDestination(this.label, this.path, this.icon);
  final String label;
  final String path;
  final IconData icon;
}

final workspaceRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    routes: [
      for (final destination in WorkspaceDestination.values)
        GoRoute(
          path: destination.path,
          builder: (context, state) => Workspace(destination: destination),
        ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class Workspace extends StatelessWidget {
  const Workspace({
    required this.destination,
    this.content,
    this.onLock,
    super.key,
  });

  final WorkspaceDestination destination;
  final Widget? content;
  final VoidCallback? onLock;

  void _select(BuildContext context, int index) {
    context.go(WorkspaceDestination.values[index].path);
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 720;
    final largeText = MediaQuery.textScalerOf(context).scale(16) >= 23;
    final useRail = wide && !largeText;
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (onLock != null)
            IconButton(
              tooltip: 'Lock staff workspace',
              onPressed: onLock,
              icon: const Icon(Icons.lock_outline),
            ),
        ],
        backgroundColor: const Color(0xfff5f1e8),
        shape: const Border(bottom: BorderSide(color: Color(0xffddd5c4))),
        title: const OneFlockBrand(),
      ),
      bottomNavigationBar: useRail || largeText
          ? null
          : NavigationBar(
              selectedIndex: destination.index,
              onDestinationSelected: (index) => _select(context, index),
              destinations: [
                for (final item in WorkspaceDestination.values)
                  NavigationDestination(
                    icon: Icon(item.icon),
                    label: item.label,
                  ),
              ],
            ),
      body: SafeArea(
        child: Row(
          children: [
            if (useRail)
              NavigationRail(
                labelType: NavigationRailLabelType.all,
                selectedIndex: destination.index,
                onDestinationSelected: (index) => _select(context, index),
                destinations: [
                  for (final item in WorkspaceDestination.values)
                    NavigationRailDestination(
                      icon: Icon(item.icon),
                      label: Text(item.label),
                    ),
                ],
              ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1104),
                  child: ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      if (largeText)
                        ...WorkspaceDestination.values.map(
                          (item) => ListTile(
                            leading: Icon(item.icon),
                            title: Text(item.label),
                            selected: item == destination,
                            onTap: () => _select(context, item.index),
                          ),
                        ),
                      if (destination != WorkspaceDestination.today ||
                          content == null)
                        Semantics(
                          header: true,
                          child: Text(
                            destination.label,
                            style: const TextStyle(
                              fontFamily: 'Instrument Serif',
                              fontSize: 48,
                              height: 1.1,
                            ),
                          ),
                        ),
                      const SizedBox(height: 20),
                      content ?? _Section(destination: destination),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OneFlockBrand extends StatelessWidget {
  const OneFlockBrand({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'DFCCI OneFlock',
    excludeSemantics: true,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset('assets/design/door-mark.png', width: 34, height: 34),
          const SizedBox(width: 8),
          const Text(
            'DFCCI',
            style: TextStyle(
              color: Color(0xff0b4892),
              fontWeight: FontWeight.w800,
            ),
          ),
          Container(
            width: 1,
            height: 25,
            margin: const EdgeInsets.symmetric(horizontal: 10),
            color: const Color(0xffe8961e),
          ),
          const Text(
            'OneFlock',
            style: TextStyle(fontFamily: 'Instrument Serif', fontSize: 28),
          ),
        ],
      ),
    ),
  );
}

class _Section extends StatelessWidget {
  const _Section({required this.destination});

  final WorkspaceDestination destination;

  @override
  Widget build(BuildContext context) {
    final (title, detail, icon) = switch (destination) {
      WorkspaceDestination.today => (
        'Standalone workspace',
        'Your local workspace is ready. Registration and attendance tools will appear here as they become available.',
        Icons.home_outlined,
      ),
      WorkspaceDestination.people => (
        'Registration',
        'Member and visitor registration will be available after staff setup is added.',
        Icons.people_outline,
      ),
      WorkspaceDestination.services => (
        'Worship services',
        'Service scheduling and check-in will appear in this workspace.',
        Icons.event_outlined,
      ),
      WorkspaceDestination.device => (
        'Encrypted storage ready',
        'This build opens its local database without a server. Face check-in is off.',
        Icons.lock_outline,
      ),
    };
    return Card(
      color: Colors.white,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: const Color(0xff0b4892)),
            const SizedBox(height: 12),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(detail),
          ],
        ),
      ),
    );
  }
}
