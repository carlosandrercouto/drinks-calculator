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
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final duration = disableAnimations ? Duration.zero : const Duration(milliseconds: 200);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: List<Widget>.generate(
          _tabs.length,
          (index) => _AnimatedShellTab(
            isSelected: index == _selectedIndex,
            duration: duration,
            child: _tabs[index],
          ),
        ),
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

class _AnimatedShellTab extends StatelessWidget {
  final bool isSelected;
  final Duration duration;
  final Widget child;

  const _AnimatedShellTab({
    required this.isSelected,
    required this.duration,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !isSelected,
      child: ExcludeSemantics(
        excluding: !isSelected,
        child: AnimatedOpacity(
          opacity: isSelected ? 1.0 : 0.0,
          duration: duration,
          curve: Curves.easeOutCubic,
          child: AnimatedSlide(
            offset: isSelected ? Offset.zero : const Offset(0, 0.015),
            duration: duration,
            curve: Curves.easeOutCubic,
            child: child,
          ),
        ),
      ),
    );
  }
}
