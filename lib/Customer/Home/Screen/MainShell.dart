import 'package:flutter/material.dart';
import 'package:profix/Customer/Home/Screen/ServiceRequiest.dart';
import 'package:profix/Customer/Home/Widget/LiquidGlass.dart';
import 'package:profix/Customer/Home/Widget/Palette.dart';
import 'package:profix/Customer/Profile/Screen/ProfileScreenCustomer.dart';
import 'package:profix/Customer/Request&Rating/Screen/MyRequestsScreen.dart';
import 'package:profix/File_Public/Chat/Screen/ChatScreen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _TabNavObserver extends NavigatorObserver {
  final VoidCallback onChanged;
  _TabNavObserver({required this.onChanged});

  @override
  void didPush(Route route, Route? previousRoute) {
    super.didPush(route, previousRoute);
    WidgetsBinding.instance.addPostFrameCallback((_) => onChanged());
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    super.didPop(route, previousRoute);
    WidgetsBinding.instance.addPostFrameCallback((_) => onChanged());
  }
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;
  bool _showNavBar = true;

  final List<GlobalKey<NavigatorState>> _navigatorKeys = [
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
  ];

  late final List<_TabNavObserver> _observers = List.generate(
    4,
    (_) => _TabNavObserver(onChanged: _updateNavBarVisibility),
  );

  void _updateNavBarVisibility() {
    final nav = _navigatorKeys[_selectedIndex].currentState;
    final canPop = nav?.canPop() ?? false;
    final shouldShow = !canPop;
    if (_showNavBar != shouldShow) {
      setState(() => _showNavBar = shouldShow);
    }
  }

  Widget _buildPage(int index) {
    switch (index) {
      case 0:
        return const CreateServiceRequestScreen();
      case 1:
        return const MyRequestsScreen();
      case 2:
        return const ChatScreen();
      case 3:
        return const ProfileScreenCustomer();
      default:
        return const CreateServiceRequestScreen();
    }
  }

  void _onNavTap(int index) {
    if (index == _selectedIndex) {
      _navigatorKeys[index].currentState?.popUntil((route) => route.isFirst);
      return;
    }
    setState(() => _selectedIndex = index);
    // After switching tabs, re-check whether the new tab has pushed routes.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _updateNavBarVisibility(),
    );
  }

  Future<bool> _onWillPop() async {
    final nav = _navigatorKeys[_selectedIndex].currentState;
    if (nav != null && nav.canPop()) {
      nav.pop();
      return false;
    }
    if (_selectedIndex != 0) {
      setState(() => _selectedIndex = 0);
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: Palette.bgTop,
        body: Stack(
          children: [
            for (int i = 0; i < 4; i++)
              Offstage(
                offstage: _selectedIndex != i,
                child: Navigator(
                  key: _navigatorKeys[i],
                  observers: [_observers[i]],
                  onGenerateRoute: (_) =>
                      MaterialPageRoute(builder: (_) => _buildPage(i)),
                ),
              ),

            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                top: false,
                child: AnimatedSlide(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  offset: _showNavBar ? Offset.zero : const Offset(0, 1.4),
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 180),
                    opacity: _showNavBar ? 1 : 0,
                    child: IgnorePointer(
                      ignoring: !_showNavBar,
                      child: _buildBottomNavBar(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: LiquidGlass(
        borderRadius: 24,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _navItem(
              icon: Icons.home_rounded,
              label: 'Home',
              selected: _selectedIndex == 0,
              onTap: () => _onNavTap(0),
            ),
            _navItem(
              icon: Icons.badge_outlined,
              label: 'Requests',
              selected: _selectedIndex == 1,
              onTap: () => _onNavTap(1),
            ),
            _navItem(
              icon: Icons.chat_bubble_outline_rounded,
              label: 'Profix AI',
              selected: _selectedIndex == 2,
              onTap: () => _onNavTap(2),
            ),
            _navItem(
              icon: Icons.person_outline_rounded,
              label: 'Profile',
              selected: _selectedIndex == 3,
              onTap: () => _onNavTap(3),
            ),
          ],
        ),
      ),
    );
  }

  Widget _navItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool selected = false,
  }) {
    final color = selected ? Palette.signal : Palette.textMuted;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                fontSize: 11.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
