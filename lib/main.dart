import 'package:drawer_pro/drawer_pro.dart';
import 'package:flutter/material.dart';
import 'core/di.dart';
import 'core/theme.dart';
import 'features/poultry/presentation/batch_page.dart';
import 'features/poultry/presentation/costs_page.dart';
import 'features/poultry/presentation/mortality_page.dart';
import 'features/poultry/presentation/poultry_dashboard_page.dart';
import 'features/poultry/presentation/sales_page.dart';
import 'features/settings/presentation/settings_page.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(CarManagerApp(await AppDeps.init()));
}

class CarManagerApp extends StatelessWidget {
  const CarManagerApp(this.deps, {super.key});
  final AppDeps deps;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: Listenable.merge([deps.theme, deps.locale]),
        builder: (_, __) => MaterialApp(
          onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
          debugShowCheckedModeBanner: false,
          locale: deps.locale.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          themeMode: deps.theme.mode,
          home: _Shell(deps),
        ),
      );
}

class _Shell extends StatefulWidget {
  const _Shell(this.deps);
  final AppDeps deps;
  @override
  State<_Shell> createState() => _ShellState();
}

class _ShellState extends State<_Shell> {
  int _i = 0;
  int _bottomIndex = 0;
  static const _bottomPageIndexes = [0, 1, 2, 3];

  void _selectPage(int index) {
    setState(() {
      _i = index;
      final bottomIndex = _bottomPageIndexes.indexOf(index);
      if (bottomIndex >= 0) _bottomIndex = bottomIndex;
    });
  }

  Widget _bottomNavigationBar(AppLocalizations l10n) => NavigationBar(
        selectedIndex: _bottomIndex,
        onDestinationSelected: (index) =>
            _selectPage(_bottomPageIndexes[index]),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.dashboard_outlined),
            selectedIcon: const Icon(Icons.dashboard),
            label: l10n.dashboard,
          ),
          NavigationDestination(
            icon: const Icon(Icons.egg_alt_outlined),
            selectedIcon: const Icon(Icons.egg_alt),
            label: l10n.batches,
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            selectedIcon: const Icon(Icons.receipt_long),
            label: l10n.poultryCosts,
          ),
          NavigationDestination(
            icon: const Icon(Icons.point_of_sale_outlined),
            selectedIcon: const Icon(Icons.point_of_sale),
            label: l10n.poultrySales,
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final d = widget.deps;
    final pages = <Widget>[
      PoultryDashboardPage(d),
      PoultryBatchPage(d),
      PoultryCostsPage(d),
      PoultrySalesPage(d),
      PoultryMortalityPage(d),
      SettingsPage(d),
    ];
    final l10n = AppLocalizations.of(context);
    final destinations = <NavigationDestination>[
      NavigationDestination(
        icon: const Icon(Icons.dashboard_outlined),
        selectedIcon: const Icon(Icons.dashboard),
        label: l10n.dashboard,
      ),
      NavigationDestination(
        icon: const Icon(Icons.egg_alt_outlined),
        selectedIcon: const Icon(Icons.egg_alt),
        label: l10n.batches,
      ),
      NavigationDestination(
        icon: const Icon(Icons.receipt_long_outlined),
        selectedIcon: const Icon(Icons.receipt_long),
        label: l10n.poultryCosts,
      ),
      NavigationDestination(
        icon: const Icon(Icons.point_of_sale_outlined),
        selectedIcon: const Icon(Icons.point_of_sale),
        label: l10n.poultrySales,
      ),
      NavigationDestination(
        icon: const Icon(Icons.monitor_heart_outlined),
        selectedIcon: const Icon(Icons.monitor_heart),
        label: l10n.mortality,
      ),
      NavigationDestination(
        icon: const Icon(Icons.settings_outlined),
        selectedIcon: const Icon(Icons.settings),
        label: l10n.settings,
      ),
    ];

    return LayoutBuilder(builder: (context, constraints) {
      final isTablet = constraints.maxWidth >= 840;

      if (isTablet) {
        return Scaffold(
          body: Row(
            children: [
              _FleetSidebar(
                title: l10n.appTitle,
                destinations: destinations,
                selectedIndex: _i,
                onDestinationSelected: _selectPage,
              ),
              Expanded(
                child: IndexedStack(index: _i, children: pages),
              ),
            ],
          ),
          bottomNavigationBar: _bottomNavigationBar(l10n),
        );
      }

      return DrawerPro(
        drawerFraction: 0.82,
        drawer: _FleetSidebar(
          title: l10n.appTitle,
          width: constraints.maxWidth * 0.82,
          destinations: destinations,
          selectedIndex: _i,
          onDestinationSelected: _selectPage,
        ),
        child: Scaffold(
          body: IndexedStack(index: _i, children: pages),
          bottomNavigationBar: _bottomNavigationBar(l10n),
        ),
      );
    });
  }
}

class _FleetSidebar extends StatelessWidget {
  const _FleetSidebar({
    required this.title,
    this.width = 256,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final String title;
  final double width;
  final List<NavigationDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF06152B), Color(0xFF0D2743)],
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
              child: Semantics(
                label: title,
                image: true,
                child: Image.asset(
                  'assets/images/logo_gestion_poulet.png',
                  width: 184,
                  height: 146,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Container(
              height: 1,
              margin: const EdgeInsets.symmetric(horizontal: 20),
              color: Colors.white.withValues(alpha: 0.12),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 4),
                itemCount: destinations.length,
                itemBuilder: (context, index) {
                  final destination = destinations[index];
                  final selected = selectedIndex == index;
                  return Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                    child: Semantics(
                      button: true,
                      selected: selected,
                      child: Material(
                        color: selected
                            ? Colors.white.withValues(alpha: 0.11)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () {
                            onDestinationSelected(index);
                            DrawerPro.of(context)?.close();
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 9,
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 38,
                                  height: 38,
                                  child: Center(
                                    child: IconTheme(
                                      data: IconThemeData(
                                        color: selected
                                            ? const Color(0xFFFFC857)
                                            : Colors.white70,
                                        size: 22,
                                      ),
                                      child: selected
                                          ? destination.selectedIcon ??
                                              destination.icon
                                          : destination.icon,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    destination.label,
                                    style: TextStyle(
                                      color: selected
                                          ? Colors.white
                                          : Colors.white70,
                                      fontSize: 14,
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                                  ),
                                ),
                                if (selected)
                                  Container(
                                    width: 3,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFC857),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Color(0xFF58D68D),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
