import 'package:material_ui/material_ui.dart';

import '../services/app_controller.dart';
import 'academic_dashboard_screen.dart';
import 'profile_screen.dart';
import 'progress_screen.dart';

/// Clean 3-tab navigation shell hosting the Same-Screen Accordion Dashboard,
/// Progress & Analytics, and Profile/Settings tabs.
class ModernHomeScreen extends StatefulWidget {
  const ModernHomeScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<ModernHomeScreen> createState() => _ModernHomeScreenState();
}

class _ModernHomeScreenState extends State<ModernHomeScreen> {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        if (ctrl.isLoading && ctrl.departmentModels.isEmpty) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final pages = [
          AcademicDashboardScreen(
            controller: ctrl,
            onOpenProgress: () => setState(() => _selectedTab = 1),
          ),
          ProgressScreen(
            controller: ctrl,
            onSelectTab: (idx) => setState(() => _selectedTab = idx),
          ),
          ProfileScreen(controller: ctrl),
        ];

        final isWide = MediaQuery.sizeOf(context).width >= 760;

        return Scaffold(
          body: Row(
            children: [
              if (isWide)
                NavigationRail(
                  selectedIndex: _selectedTab,
                  onDestinationSelected: (idx) =>
                      setState(() => _selectedTab = idx),
                  labelType: NavigationRailLabelType.all,
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.dashboard_outlined),
                      selectedIcon: Icon(Icons.dashboard_rounded),
                      label: Text('Dashboard'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.insights_outlined),
                      selectedIcon: Icon(Icons.insights_rounded),
                      label: Text('Progress'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.person_outline_rounded),
                      selectedIcon: Icon(Icons.person_rounded),
                      label: Text('Profile'),
                    ),
                  ],
                ),
              Expanded(child: pages[_selectedTab]),
            ],
          ),
          bottomNavigationBar: isWide
              ? null
              : NavigationBar(
                  selectedIndex: _selectedTab,
                  onDestinationSelected: (idx) =>
                      setState(() => _selectedTab = idx),
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.dashboard_outlined),
                      selectedIcon: Icon(Icons.dashboard_rounded),
                      label: 'Dashboard',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.insights_outlined),
                      selectedIcon: Icon(Icons.insights_rounded),
                      label: 'Progress',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.person_outline_rounded),
                      selectedIcon: Icon(Icons.person_rounded),
                      label: 'Profile',
                    ),
                  ],
                ),
        );
      },
    );
  }
}
