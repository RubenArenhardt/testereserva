import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

class BasePage extends StatefulWidget {
  const BasePage({super.key});

  @override
  State<BasePage> createState() => _BasePageState();
}

class _BasePageState extends State<BasePage> {
  int _currentIndex = 0;

  void _setIndexFromPath() {
    final path = Modular.to.path;
    if (path.startsWith('/base/games')) {
      _currentIndex = 0;
    } else if (path.startsWith('/base/user')) {
      _currentIndex = 1;
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        _setIndexFromPath();
      });
      final currentPath = Modular.to.path;
      if (currentPath == '/base' || currentPath == '/base/') {
        Modular.to.navigate('/base/games/myGames');
      }
    });
  }

  void _onTap(int index) {
    setState(() {
      _currentIndex = index;
    });
    switch (index) {
      case 0:
        Modular.to.navigate('/base/games/myGames');
        break;
      case 1:
        Modular.to.navigate('/base/user/myProfile');
        break;
      case 2:
        Modular.to.navigate('/base/social/myGroups');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentPath = Modular.to.path;
    return Scaffold(
      appBar: AppBar(
        title: const Text('PARTIDAHORA'),
        centerTitle: true,
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: child,
        ),
        child: RouterOutlet(key: ValueKey(currentPath)),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTap,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.sports_soccer),
            label: 'Jogos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Perfil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.group),
            label: 'Grupos',
          ),
        ],
      ),
    );
  }
}