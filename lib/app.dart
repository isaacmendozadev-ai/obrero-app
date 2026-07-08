import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'features/inventory/providers/inventory_provider.dart';
import 'features/inventory/screens/inventory_screen.dart';
import 'features/losses/providers/losses_provider.dart';
import 'features/losses/screens/losses_screen.dart';
import 'features/orders/providers/orders_provider.dart';
import 'features/orders/screens/orders_screen.dart';
import 'features/production/providers/production_provider.dart';
import 'features/production/screens/production_screen.dart';
import 'features/products/providers/products_provider.dart';
import 'features/products/screens/products_screen.dart';
import 'features/reports/providers/reports_provider.dart';
import 'features/reports/screens/reports_screen.dart';
import 'features/sales/providers/sales_provider.dart';
import 'features/sales/screens/sales_screen.dart';
import 'features/settings/providers/settings_provider.dart';
import 'features/settings/screens/settings_screen.dart';
import 'shared/theme/app_theme.dart';
import 'shared/widgets/home_card.dart';

/// Widget raíz de la aplicación Obrero. Configura los providers de estado
/// global y las rutas de navegación entre módulos.
class ObreroApp extends StatelessWidget {
  const ObreroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => InventoryProvider()),
        ChangeNotifierProvider(create: (_) => ProductsProvider()),
        ChangeNotifierProvider(create: (_) => OrdersProvider()),
        ChangeNotifierProvider(create: (_) => ProductionProvider()),
        ChangeNotifierProvider(create: (_) => SalesProvider()),
        ChangeNotifierProvider(create: (_) => LossesProvider()),
        ChangeNotifierProvider(create: (_) => ReportsProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ],
      child: MaterialApp(
        title: 'Obrero',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: HomeScreen.routeName,
        routes: {
          HomeScreen.routeName: (_) => const HomeScreen(),
          InventoryScreen.routeName: (_) => const InventoryScreen(),
          ProductsScreen.routeName: (_) => const ProductsScreen(),
          OrdersScreen.routeName: (_) => const OrdersScreen(),
          ProductionScreen.routeName: (_) => const ProductionScreen(),
          SalesScreen.routeName: (_) => const SalesScreen(),
          LossesScreen.routeName: (_) => const LossesScreen(),
          ReportsScreen.routeName: (_) => const ReportsScreen(),
          SettingsScreen.routeName: (_) => const SettingsScreen(),
        },
      ),
    );
  }
}

/// Pantalla de inicio de Obrero: presenta accesos directos a todos los
/// módulos de la aplicación.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const routeName = '/';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Obrero'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).pushNamed(SettingsScreen.routeName),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.count(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          children: [
            HomeCard(
              title: 'Inventario',
              icon: Icons.inventory_2_outlined,
              onTap: () => Navigator.of(context).pushNamed(InventoryScreen.routeName),
            ),
            HomeCard(
              title: 'Productos',
              icon: Icons.widgets_outlined,
              onTap: () => Navigator.of(context).pushNamed(ProductsScreen.routeName),
            ),
            HomeCard(
              title: 'Órdenes',
              icon: Icons.receipt_long_outlined,
              onTap: () => Navigator.of(context).pushNamed(OrdersScreen.routeName),
            ),
            HomeCard(
              title: 'Producción',
              icon: Icons.precision_manufacturing_outlined,
              onTap: () => Navigator.of(context).pushNamed(ProductionScreen.routeName),
            ),
            HomeCard(
              title: 'Ventas',
              icon: Icons.point_of_sale_outlined,
              onTap: () => Navigator.of(context).pushNamed(SalesScreen.routeName),
            ),
            HomeCard(
              title: 'Pérdidas',
              icon: Icons.report_problem_outlined,
              onTap: () => Navigator.of(context).pushNamed(LossesScreen.routeName),
            ),
            HomeCard(
              title: 'Reportes',
              icon: Icons.bar_chart_outlined,
              onTap: () => Navigator.of(context).pushNamed(ReportsScreen.routeName),
            ),
          ],
        ),
      ),
    );
  }
}
