import 'package:drinks_calculator/core/localization/app_localizations_extension.dart';
import 'package:drinks_calculator/features/calculator/presentation/ui/screens/calculator_screen.dart';
import 'package:drinks_calculator/features/table_counter/presentation/ui/screens/table_counter_screen.dart';
import 'package:flutter/material.dart';

/// Shell principal do aplicativo com `BottomNavigationBar` de 2 abas (`Calculadora` e `Contador de Mesa`).
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _selectedIndex = 0;

  static const List<Widget> _tabs = [
    CalculatorScreen(),
    TableCounterScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _tabs,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          FocusScope.of(context).unfocus();
          setState(() => _selectedIndex = index);
        },
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.calculate_outlined),
            activeIcon: const Icon(Icons.calculate_rounded),
            label: context.translate('nav_calculator'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.table_bar_outlined),
            activeIcon: const Icon(Icons.table_bar_rounded),
            label: context.translate('nav_table_counter'),
          ),
        ],
      ),
    );
  }
}
