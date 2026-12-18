import 'dart:async';

import 'package:flutter/material.dart';
import 'package:invoice_easy/screens/subscription_screen.dart';

import 'design_tokens.dart';
import '../core/widgets/subscription_banner.dart';
import '../screens/account/account_screen.dart';
import '../screens/archived_invoices_screen.dart';
import '../screens/business_settings_screen.dart';
import '../screens/create_invoice_screen.dart';
import '../screens/customers_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/invoice_list_screen.dart';
import '../screens/products_screen.dart';
import '../screens/reports_screen.dart';
import '../screens/sync_status_banner.dart';

/// Authenticated application shell for Android phones and tablets.
///
/// Primary destinations retain their state after first visit. Secondary
/// destinations continue to use the existing Navigator push/pop model.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.onThemeModeChanged});

  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  static const double _tabletBreakpoint = 600;

  int index = 0;
  bool _moreActive = false;
  final Set<int> _mountedPages = {0};

  static const _destinations = <_ShellDestination>[
    _ShellDestination(
      label: 'Home',
      title: 'Dashboard',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
    ),
    _ShellDestination(
      label: 'Invoices',
      title: 'Invoices',
      icon: Icons.receipt_long_outlined,
      selectedIcon: Icons.receipt_long_rounded,
    ),
    _ShellDestination(
      label: 'Customers',
      title: 'Customers',
      icon: Icons.people_outline,
      selectedIcon: Icons.people_rounded,
    ),
    _ShellDestination(
      label: 'Catalog',
      title: 'Products & Services',
      icon: Icons.inventory_2_outlined,
      selectedIcon: Icons.inventory_2_rounded,
    ),
  ];

  static const _secondaryDestinations = <_SecondaryDestination>[
    _SecondaryDestination(
      label: 'Reports',
      description: 'Review sales and payment performance',
      icon: Icons.insights_outlined,
      page: ReportsScreen(),
    ),
    _SecondaryDestination(
      label: 'Archived invoices',
      description: 'View invoices moved out of the active list',
      icon: Icons.archive_outlined,
      page: ArchivedInvoicesScreen(),
    ),
    _SecondaryDestination(
      label: 'Business settings',
      description: 'Manage business and invoice defaults',
      icon: Icons.settings_outlined,
      page: BusinessSettingsScreen(),
    ),
    _SecondaryDestination(
      label: 'Account',
      description: 'Manage your account and sign-in details',
      icon: Icons.person_outline,
      page: AccountScreen(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final pages = _buildPages();

    return LayoutBuilder(
      builder: (context, constraints) {
        // Use the width allocated to this shell. This is more reliable than
        // an outer MediaQuery when the app is embedded in test or split views.
        final useRail = constraints.maxWidth >= _tabletBreakpoint;
        final mainContent = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SyncStatusBanner(),
            const SubscriptionBanner(),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSizes.contentMaxWidth,
                  ),
                  child: SizedBox.expand(
                    child: IndexedStack(
                      index: index,
                      children: [
                        for (
                          var pageIndex = 0;
                          pageIndex < pages.length;
                          pageIndex++
                        )
                          if (_mountedPages.contains(pageIndex))
                            _PageMotionLayer(
                              key: ValueKey('invoiceeasy-page-$pageIndex'),
                              active: pageIndex == index,
                              reduceMotion: reduceMotion,
                              child: pages[pageIndex],
                            )
                          else
                            const SizedBox.shrink(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );

        return Scaffold(
          appBar: AppBar(
            title: AnimatedSwitcher(
              duration: reduceMotion ? Duration.zero : AppMotion.standard,
              reverseDuration: reduceMotion ? Duration.zero : AppMotion.quick,
              switchInCurve: AppMotion.enterCurve,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                final slide = Tween<Offset>(
                  begin: const Offset(0, 0.10),
                  end: Offset.zero,
                ).animate(animation);
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(position: slide, child: child),
                );
              },
              child: Text(
                _destinations[index].title,
                key: ValueKey(_destinations[index].title),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            actions: [
              IconButton(
                tooltip: isDark ? 'Use light mode' : 'Use dark mode',
                onPressed: () => widget.onThemeModeChanged(
                  isDark ? ThemeMode.light : ThemeMode.dark,
                ),
                icon: Icon(
                  isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                ),
              ),
              IconButton(
                tooltip: 'Subscription',
                onPressed: () => _open(const SubscriptionScreen()),
                icon: const Icon(Icons.workspace_premium_outlined),
              ),
            ],
          ),
          body: Row(
            children: [
              if (useRail) ...[
                _buildNavigationRail(),
                VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ],
              Expanded(child: mainContent),
            ],
          ),
          bottomNavigationBar: useRail
              ? null
              : _buildBottomNavigation(reduceMotion),
          floatingActionButtonAnimator: reduceMotion
              ? FloatingActionButtonAnimator.noAnimation
              : FloatingActionButtonAnimator.scaling,
          floatingActionButton: index == 0 || index == 1
              ? FloatingActionButton.extended(
                  onPressed: _create,
                  icon: const Icon(Icons.add),
                  label: const Text('Invoice'),
                )
              : null,
        );
      },
    );
  }

  List<Widget> _buildPages() => [
    DashboardScreen(onCreateInvoice: _create),
    InvoiceListScreen(onCreate: _create),
    const CustomersScreen(),
    const ProductsScreen(),
  ];

  Widget _buildBottomNavigation(bool reduceMotion) {
    return NavigationBar(
      selectedIndex: _moreActive ? _destinations.length : index,
      onDestinationSelected: (selectedIndex) {
        if (selectedIndex == _destinations.length) {
          _showMoreDestinations();
        } else {
          _selectDestination(selectedIndex);
        }
      },
      animationDuration: reduceMotion ? Duration.zero : AppMotion.navigation,
      labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
      destinations: [
        for (final destination in _destinations)
          NavigationDestination(
            icon: Icon(destination.icon),
            selectedIcon: Icon(destination.selectedIcon),
            label: destination.label,
            tooltip: destination.title,
          ),
        const NavigationDestination(
          icon: Icon(Icons.more_horiz_rounded),
          selectedIcon: Icon(Icons.more_horiz_rounded),
          label: 'More',
          tooltip: 'More destinations',
        ),
      ],
    );
  }

  Widget _buildNavigationRail() {
    return NavigationRail(
      selectedIndex: _moreActive ? _destinations.length : index,
      onDestinationSelected: (selectedIndex) {
        if (selectedIndex == _destinations.length) {
          _showMoreDestinations();
        } else {
          _selectDestination(selectedIndex);
        }
      },
      labelType: NavigationRailLabelType.selected,
      groupAlignment: -0.72,
      minWidth: 76,
      backgroundColor: Theme.of(context).colorScheme.surface,
      destinations: [
        for (final destination in _destinations)
          NavigationRailDestination(
            icon: Icon(destination.icon),
            selectedIcon: Icon(destination.selectedIcon),
            label: Text(
              destination.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        const NavigationRailDestination(
          icon: Icon(Icons.more_horiz_rounded),
          selectedIcon: Icon(Icons.more_horiz_rounded),
          label: Text('More'),
        ),
      ],
    );
  }

  void _selectDestination(int nextIndex) {
    if (nextIndex == index ||
        nextIndex < 0 ||
        nextIndex >= _destinations.length) {
      return;
    }

    setState(() {
      index = nextIndex;
      _mountedPages.add(nextIndex);
    });
  }

  void _showMoreDestinations() {
    if (_moreActive) return;
    setState(() => _moreActive = true);

    unawaited(
      showModalBottomSheet<_SecondaryDestination>(
        context: context,
        useSafeArea: true,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (sheetContext) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.58,
          minChildSize: 0.34,
          maxChildSize: 0.88,
          builder: (context, scrollController) => ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Semantics(
                  header: true,
                  child: Text(
                    'More in InvoiceEasy',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
              for (final item in _secondaryDestinations)
                Semantics(
                  button: true,
                  label: '${item.label}. ${item.description}',
                  child: ListTile(
                    key: ValueKey('more-${item.label}'),
                    minTileHeight: 52,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                    leading: Icon(item.icon),
                    title: Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    dense: true,
                    visualDensity: const VisualDensity(vertical: -2),
                    onTap: () => Navigator.of(sheetContext).pop(item),
                  ),
                ),
            ],
          ),
        ),
      ).then((destination) {
        if (!mounted) return;
        setState(() => _moreActive = false);
        if (destination != null) _open(destination.page);
      }),
    );
  }

  void _create() => _open(const CreateInvoiceScreen());

  void _open(Widget page) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: reduceMotion ? Duration.zero : AppMotion.overlay,
        reverseTransitionDuration: reduceMotion
            ? Duration.zero
            : AppMotion.standard,
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: AppMotion.enterCurve,
            reverseCurve: Curves.easeInCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.025, 0),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }
}

/// A page reveals once when first mounted, then fades between destinations.
/// This preserves each destination's widget state in the surrounding stack.
class _PageMotionLayer extends StatelessWidget {
  const _PageMotionLayer({
    super.key,
    required this.active,
    required this.reduceMotion,
    required this.child,
  });

  final bool active;
  final bool reduceMotion;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final navigationDuration = reduceMotion
        ? Duration.zero
        : AppMotion.navigation;
    final revealDuration = reduceMotion ? Duration.zero : AppMotion.pageReveal;

    return IgnorePointer(
      ignoring: !active,
      child: ExcludeSemantics(
        excluding: !active,
        child: AnimatedOpacity(
          opacity: active ? 1 : 0,
          duration: navigationDuration,
          curve: AppMotion.enterCurve,
          child: TickerMode(
            enabled: active,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: 1),
              duration: revealDuration,
              curve: AppMotion.enterCurve,
              child: child,
              builder: (context, value, child) => Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, 7 * (1 - value)),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ShellDestination {
  const _ShellDestination({
    required this.label,
    required this.title,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final String title;
  final IconData icon;
  final IconData selectedIcon;
}

class _SecondaryDestination {
  const _SecondaryDestination({
    required this.label,
    required this.description,
    required this.icon,
    required this.page,
  });

  final String label;
  final String description;
  final IconData icon;
  final Widget page;
}
