import 'package:material_ui/material_ui.dart';

import 'reports_screen.dart';
import 'today_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: IndexedStack(index: _tab, children: const [TodayScreen(), ReportsScreen()]),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (tab) => setState(() => _tab = tab),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.check_box_outlined), label: 'Today'),
            NavigationDestination(icon: Icon(Icons.bar_chart_rounded), label: 'Reports'),
          ],
        ),
      );
}
