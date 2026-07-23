import 'package:flutter/material.dart';

import 'package:bloom/presentation/plants/add_plant_page.dart';
import 'package:bloom/presentation/plants/my_garden_page.dart';
import 'package:bloom/presentation/plants/today_page.dart';
import 'package:bloom/presentation/plants/widgets/bloom_app_bar.dart';
import 'package:bloom/presentation/plants/widgets/bloom_bottom_nav.dart';

/// Root navigation scaffold hosting the three bottom-nav destinations
/// (Today, My Garden, Add Plant). Keeps each tab's state alive via an
/// [IndexedStack] so switching tabs is instant and preserves scroll/form state.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  BloomTab _tab = BloomTab.today;

  void _select(BloomTab tab) {
    if (tab == _tab) return;
    setState(() => _tab = tab);
  }

  @override
  Widget build(BuildContext context) {
    // A single Scaffold owns the shared app bar + bottom nav; the tabs supply
    // only their body content. (Nesting a Scaffold per tab inside IndexedStack
    // gives their Expanded bodies unbounded height and collapses them to 0.)
    return Scaffold(
      appBar: const BloomAppBar(),
      body: IndexedStack(
        sizing: StackFit.expand,
        index: _tab.index,
        children: [
          TodayPage(onAddPlant: () => _select(BloomTab.addPlant)),
          MyGardenPage(onAddPlant: () => _select(BloomTab.addPlant)),
          AddPlantPage(onSaved: () => _select(BloomTab.myGarden)),
        ],
      ),
      bottomNavigationBar: BloomBottomNav(
        current: _tab,
        onSelected: _select,
      ),
    );
  }
}
