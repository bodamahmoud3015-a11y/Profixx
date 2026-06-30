import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:profix/File_Public/Location/Screen/LiveLocationPickerScreen.dart';
import 'package:profix/File_Public/Chat/Screen/ChatScreen.dart';
import 'package:profix/Techincal/Home/Screen/HomeScreen.dart';
import 'package:profix/Techincal/Home/Widget/GlassBottomNavBar.dart';
import 'package:profix/Techincal/Profile/Screen/ProfileScreen.dart';
import 'package:profix/Techincal/Profile/Widget/TechnicianProfileCubit.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  final List<Widget> _pages = [
    const HomeScreen(),
    const LiveLocationPickerScreen(),
    const ChatScreen(),
    BlocProvider(
      create: (_) => TechnicianProfileCubit(),
      child: const ProfileScreen(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: GlassBottomNavBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}
