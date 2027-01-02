import 'package:material_ui/material_ui.dart';
import 'package:smart_tabbar/smart_tabbar.dart';

import '../theme/app_theme.dart';
import '../widgets/common.dart';

typedef _Drink = ({String name, String price, IconData icon});
typedef _Order = ({int number, _Drink drink});

const _drinks = <_Drink>[
  (name: 'Iced latte', price: r'$2.50', icon: Icons.local_cafe_outlined),
  (
    name: 'Green tea',
    price: r'$1.75',
    icon: Icons.emoji_food_beverage_outlined,
  ),
  (name: 'Mango smoothie', price: r'$3.00', icon: Icons.local_drink_outlined),
  (name: 'Espresso', price: r'$1.50', icon: Icons.coffee_outlined),
  (name: 'Lemon soda', price: r'$2.00', icon: Icons.local_bar_outlined),
  (name: 'Hot chocolate', price: r'$2.75', icon: Icons.coffee_maker_outlined),
  (name: 'Coconut water', price: r'$1.25', icon: Icons.water_drop_outlined),
  (name: 'Milk tea', price: r'$2.25', icon: Icons.bubble_chart_outlined),
];

const _barHeight = 60.0;
const _barMargin = 12.0;
const _maxWidth = 640.0;

/// A small app with a Liquid Glass tab bar: Home, Order and Setting.
///
/// The bar floats in a [Stack] above the pages, so that they scroll behind the
/// glass.
class LiquidGlassScreen extends StatefulWidget {
  const LiquidGlassScreen({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<LiquidGlassScreen> createState() => _LiquidGlassScreenState();
}

class _LiquidGlassScreenState extends State<LiquidGlassScreen> {
  // Kept here, because Home adds orders and the bar counts them.
  final _orders = <_Order>[];
  int _lastNumber = 0;
  bool _showCount = true;

  void _add(_Drink drink) =>
      setState(() => _orders.add((number: ++_lastNumber, drink: drink)));

  void _cancel(_Order order) => setState(() => _orders.remove(order));

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 3,
    initialIndex: widget.initialIndex,
    child: Scaffold(
      appBar: AppBar(title: const Text('Liquid Glass')),
      body: GlassBackdrop(
        child: Stack(
          children: [
            Positioned.fill(
              child: TabBarView(
                children: [
                  _HomeTab(onOrder: _add),
                  _OrderTab(orders: _orders, onCancel: _cancel),
                  _SettingTab(
                    showCount: _showCount,
                    onShowCount: (value) => setState(() => _showCount = value),
                  ),
                ],
              ),
            ),
            Positioned(
              top: _barMargin,
              left: 0,
              right: 0,
              child: SafeArea(
                top: false,
                bottom: false,
                minimum: const EdgeInsets.symmetric(horizontal: 16),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: _maxWidth),
                    child: SmartTabBar(
                      style: SmartTabStyle.liquidGlass,
                      layout: SmartTabLayout.fixed,
                      height: _barHeight,
                      tabs: [
                        const SmartTab(
                          label: 'Home',
                          icon: Icons.home_outlined,
                          selectedIcon: Icons.home_rounded,
                        ),
                        SmartTab(
                          label: 'Order',
                          icon: Icons.receipt_long_outlined,
                          selectedIcon: Icons.receipt_long_rounded,
                          badgeCount: _showCount ? _orders.length : null,
                        ),
                        const SmartTab(
                          label: 'Setting',
                          icon: Icons.settings_outlined,
                          selectedIcon: Icons.settings_rounded,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// A list that starts below the bar and scrolls behind it.
class _TabPage extends StatelessWidget {
  const _TabPage({required this.name, required this.children});

  final String name;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    bottom: false,
    child: ListView.separated(
      // Keeps the scroll position while another tab shows.
      key: PageStorageKey(name),
      padding: EdgeInsets.fromLTRB(
        16,
        _barMargin + _barHeight + 16,
        16,
        24 + MediaQuery.paddingOf(context).bottom,
      ),
      itemCount: children.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, index) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: children[index],
        ),
      ),
    ),
  );
}

class _DrinkCard extends StatelessWidget {
  const _DrinkCard({
    super.key,
    required this.drink,
    required this.subtitle,
    required this.action,
  });

  final _Drink drink;
  final String subtitle;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(16, 6, 12, 6),
        leading: CircleAvatar(
          backgroundColor: scheme.secondaryContainer,
          foregroundColor: scheme.onSecondaryContainer,
          child: Icon(drink.icon),
        ),
        title: Text(drink.name),
        subtitle: Text(subtitle),
        trailing: action,
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  const _HomeTab({required this.onOrder});

  final ValueChanged<_Drink> onOrder;

  @override
  Widget build(BuildContext context) => _TabPage(
    name: 'home',
    children: [
      for (final drink in _drinks)
        _DrinkCard(
          drink: drink,
          subtitle: drink.price,
          action: IconButton.filledTonal(
            tooltip: 'Order ${drink.name}',
            onPressed: () => onOrder(drink),
            icon: const Icon(Icons.add_rounded),
          ),
        ),
    ],
  );
}

class _OrderTab extends StatelessWidget {
  const _OrderTab({required this.orders, required this.onCancel});

  final List<_Order> orders;
  final ValueChanged<_Order> onCancel;

  @override
  Widget build(BuildContext context) => _TabPage(
    name: 'order',
    children: [
      if (orders.isEmpty)
        Section(
          title: 'No orders yet',
          subtitle: 'Drinks you order on Home show up here',
          child: FilledButton(
            onPressed: () => DefaultTabController.of(context).animateTo(0),
            child: const Text('See the drinks'),
          ),
        ),
      // The newest first.
      for (final order in orders.reversed)
        _DrinkCard(
          key: ValueKey(order.number),
          drink: order.drink,
          subtitle: 'Order ${order.number} · ${order.drink.price}',
          action: IconButton(
            tooltip: 'Cancel order ${order.number}',
            onPressed: () => onCancel(order),
            icon: const Icon(Icons.close_rounded),
          ),
        ),
    ],
  );
}

class _SettingTab extends StatelessWidget {
  const _SettingTab({required this.showCount, required this.onShowCount});

  final bool showCount;
  final ValueChanged<bool> onShowCount;

  @override
  Widget build(BuildContext context) {
    final settings = AppSettingsScope.of(context);
    return _TabPage(
      name: 'setting',
      children: [
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              SwitchListTile(
                secondary: const Icon(Icons.dark_mode_outlined),
                title: const Text('Dark mode'),
                value: Theme.of(context).brightness == Brightness.dark,
                onChanged: (dark) =>
                    settings.mode = dark ? ThemeMode.dark : ThemeMode.light,
              ),
              SwitchListTile(
                secondary: const Icon(Icons.looks_one_outlined),
                title: const Text('Order count'),
                subtitle: const Text('Show a badge on the Order tab'),
                value: showCount,
                onChanged: onShowCount,
              ),
            ],
          ),
        ),
        Section(
          title: 'App colour',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final MapEntry(:key, :value) in seeds.entries)
                ChoiceChip(
                  avatar: CircleAvatar(backgroundColor: value),
                  showCheckmark: false,
                  label: Text(key),
                  selected: settings.seed == value,
                  onSelected: (_) => settings.seed = value,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
