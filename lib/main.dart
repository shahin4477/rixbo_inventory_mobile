import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'core/services/locale_provider.dart';
import 'core/services/network_provider.dart';
import 'core/utils/app_keys.dart';
import 'features/auth/auth_model.dart';
import 'features/auth/auth_provider.dart';
import 'features/auth/forgot_password_provider.dart';
import 'features/auth/register_model.dart';
import 'features/auth/register_provider.dart';
import 'features/profile/profile_provider.dart';
import 'features/profile/password_change_model.dart';
import 'features/profile/account_delete_model.dart';
import 'features/auth/splash_screen.dart';
import 'features/settings/settings_provider.dart';
import 'features/brand/brand_model.dart';
import 'features/brand/brand_provider.dart';
import 'features/category/category_model.dart';
import 'features/category/category_provider.dart';
import 'features/customer/customer_model.dart';
import 'features/customer/customer_provider.dart';
import 'features/dashboard/dashboard_model.dart';
import 'features/dashboard/dashboard_provider.dart';
import 'features/supplier/supplier_provider.dart';
import 'features/supplier/supplier_model.dart';
import 'features/unit/unit_model.dart';
import 'features/unit/unit_provider.dart';
import 'features/branch/branch_model.dart';
import 'features/branch/branch_provider.dart';
import 'features/product/product_model.dart';
import 'features/product/product_provider.dart';
import 'features/stock_transfer/stock_transfer_model.dart';
import 'features/stock_transfer/stock_transfer_provider.dart';
import 'features/purchases/purchase_model.dart';
import 'features/purchases/purchase_provider.dart';
import 'features/damage_wastage/damage_wastage_model.dart';
import 'features/damage_wastage/damage_wastage_provider.dart';
import 'features/sales_history/sale_model.dart';
import 'features/sales_history/sales_history_provider.dart';
import 'features/pos/pos_model.dart';
import 'features/pos/pos_provider.dart';
import 'injection/service_locator.dart';
import 'l10n/app_localizations.dart';
import 'shared/controllers/theme_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  setupLocator();

  await Hive.initFlutter();
  Hive.registerAdapter(EmployeeEntityAdapter());
  Hive.registerAdapter(RegisterEntityAdapter());
  Hive.registerAdapter(SupplierEntityAdapter());
  Hive.registerAdapter(CustomerEntityAdapter());
  Hive.registerAdapter(CategoryEntityAdapter());
  Hive.registerAdapter(UnitEntityAdapter());
  Hive.registerAdapter(BranchEntityAdapter());
  Hive.registerAdapter(BrandEntityAdapter());
  Hive.registerAdapter(ProductEntityAdapter());
  Hive.registerAdapter(StockTransferEntityAdapter());
  Hive.registerAdapter(PasswordChangeEntityAdapter());
  Hive.registerAdapter(AccountDeleteEntityAdapter());
  Hive.registerAdapter(PurchaseHiveEntityAdapter());
  Hive.registerAdapter(DamageWastageEntityAdapter());
  Hive.registerAdapter(SaleHiveEntityAdapter());
  Hive.registerAdapter(PosProductEntityAdapter());
  Hive.registerAdapter(PosSaleEntityAdapter());
  Hive.registerAdapter(PosHeldSaleEntityAdapter());
  Hive.registerAdapter(DashboardCacheEntityAdapter());

  await Hive.openBox<EmployeeEntity>('employees');
  await Hive.openBox<RegisterEntity>('registrations');
  await Hive.openBox<SupplierEntity>('supplier');
  await Hive.openBox<CustomerEntity>('customers');
  await Hive.openBox<CategoryEntity>('categories');
  await Hive.openBox<UnitEntity>('units');
  await Hive.openBox<BranchEntity>('branches');
  await Hive.openBox<BrandEntity>('brands');
  await Hive.openBox<ProductEntity>('products');
  await Hive.openBox<StockTransferEntity>('stock_transfers');
  await Hive.openBox<PasswordChangeEntity>('password_changes');
  await Hive.openBox<AccountDeleteEntity>('account_delete_requests');
  await Hive.openBox<PurchaseHiveEntity>('purchases');
  await Hive.openBox<DamageWastageEntity>('damage_wastages');
  await Hive.openBox<SaleHiveEntity>('sales_history');
  await Hive.openBox<PosProductEntity>('pos_products');
  await Hive.openBox<PosSaleEntity>('pos_pending_sales');
  await Hive.openBox<PosHeldSaleEntity>('pos_held_sales');
  await Hive.openBox<DashboardCacheEntity>('dashboard');

  final themeController = ThemeController();
  await themeController.loadThemeFromStorage();

  runApp(MyApp(themeController: themeController));
}

class MyApp extends StatelessWidget {
  final ThemeController themeController;

  const MyApp({super.key, required this.themeController});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ChangeNotifierProvider(create: (_) => NetworkProvider()),
        ChangeNotifierProvider<ThemeController>.value(value: themeController),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ForgotPasswordProvider()),
        ChangeNotifierProvider(create: (_) => RegisterProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => SupplierProvider()),
        ChangeNotifierProvider(create: (_) => CustomerProvider()),
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ChangeNotifierProvider(create: (_) => BrandProvider()),
        ChangeNotifierProvider(create: (_) => UnitProvider()),
        ChangeNotifierProvider(create: (_) => BranchProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => StockTransferProvider()),
        ChangeNotifierProvider(create: (_) => PurchaseProvider()),
        ChangeNotifierProvider(create: (_) => DamageWastageProvider()),
        ChangeNotifierProvider(create: (_) => SalesHistoryProvider()),
        ChangeNotifierProvider(create: (_) => PosProvider()),
        ChangeNotifierProvider(
          create: (_) => SettingsProvider()..loadSettings(),
        ),
      ],
      child: Consumer<ThemeController>(
        builder: (context, theme, _) {
          return Consumer<LocaleProvider>(
            builder: (context, localeProvider, _) {
              return MaterialApp(
                navigatorKey: navigatorKey,
                debugShowCheckedModeBanner: false,
                title: 'Rixbo Inventory',
                locale: localeProvider.locale,
                theme: theme.lightTheme,
                darkTheme: theme.darkTheme,
                themeMode: theme.themeMode,
                supportedLocales: const [Locale('en'), Locale('bn')],
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                home: const SplashScreen(),
              );
            },
          );
        },
      ),
    );
  }
}
