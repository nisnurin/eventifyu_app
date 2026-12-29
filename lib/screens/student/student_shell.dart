import 'package:material_ui/material_ui.dart';

import '../shared/profile_tab.dart';
import 'home_tab.dart';
import 'my_events_tab.dart';
import 'timetable_tab.dart';

/// Main student screen with the bottom navigation bar.
///
/// THUMB ZONE: primary navigation lives at the bottom (like the Figma) and has
/// four destinations - Home, Timetable (new CSC661 feature), My Events, Profile.
/// Four items keeps each target wide enough (>= 48dp) for one-handed use.
/// IndexedStack keeps each tab's scroll position when switching tabs.
class StudentShell extends StatefulWidget {
  const StudentShell({super.key});

  @override
  State<StudentShell> createState() => _StudentShellState();
}

class _StudentShellState extends State<StudentShell> {
  int _index = 0;

  static const _tabs = <Widget>[
    HomeTab(),
    TimetableTab(),
    MyEventsTab(),
    ProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.event_note_outlined),
              selectedIcon: Icon(Icons.event_note),
              label: 'Timetable'),
          NavigationDestination(
              icon: Icon(Icons.confirmation_number_outlined),
              selectedIcon: Icon(Icons.confirmation_number),
              label: 'My Events'),
          NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile'),
        ],
      ),
    );
  }
}
