import 'package:flutter/material.dart';
import '../core/app_config.dart';
import '../data/app_store.dart';
import '../widgets/offline_status_pill.dart';
import 'dashboard_screen.dart';

class AppShell extends StatefulWidget {
  final AppStore store;
  final int initialTab;
  final List<Widget> pages;
  final ValueNotifier<int> tabNotifier;

  const AppShell({
    super.key,
    required this.store,
    required this.pages,
    required this.tabNotifier,
    this.initialTab = 0,
  });

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late int _index = widget.initialTab;

  @override
  void initState() {
    super.initState();
    widget.tabNotifier.addListener(_onNotified);
  }

  void _onNotified() {
    if (widget.tabNotifier.value != _index) {
      setState(() => _index = widget.tabNotifier.value);
    }
  }

  @override
  void dispose() {
    widget.tabNotifier.removeListener(_onNotified);
    super.dispose();
  }

  static const List<String> _titles = ['PLEDORA', 'Pledges', 'Challenges', 'Resources', 'Profile'];
  static const List<IconData> _icons = [
    Icons.home_rounded,
    Icons.volunteer_activism_outlined,
    Icons.checklist_rounded,
    Icons.menu_book_outlined,
    Icons.person_outline_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
        actions: [Padding(padding: const EdgeInsets.only(right: 12), child: OfflineStatusPill(store: widget.store))],
      ),
      body: IndexedStack(index: _index, children: widget.pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) {
          setState(() => _index = i);
          widget.tabNotifier.value = i;
        },
        items: List.generate(_titles.length, (i) => BottomNavigationBarItem(icon: Icon(_icons[i]), label: _titles[i])),
      ),
      floatingActionButton: _index == 1
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.of(context).pushNamed('/pledge-taker'),
              backgroundColor: AppColors.terracotta,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_task),
              label: const Text('Take a Pledge'),
            )
          : null,
    );
  }
}
