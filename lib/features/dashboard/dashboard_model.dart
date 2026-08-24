import 'package:hive/hive.dart';

part 'dashboard_model.g.dart';

/// Caches the last successfully fetched `/api/dashboard` response so the
/// dashboard can still render (read-only) while offline.
@HiveType(typeId: 56)
class DashboardCacheEntity extends HiveObject {
  @HiveField(0)
  String rawJson;

  @HiveField(1)
  String cachedAt;

  DashboardCacheEntity({required this.rawJson, required this.cachedAt});
}

class GrowthStat {
  final num current;
  final num previous;
  final num growthRate;

  const GrowthStat({
    this.current = 0,
    this.previous = 0,
    this.growthRate = 0,
  });

  bool get isPositive => growthRate >= 0;

  factory GrowthStat.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const GrowthStat();
    return GrowthStat(
      current: (json['current'] as num?) ?? 0,
      previous: (json['previous'] as num?) ?? 0,
      growthRate: (json['growth_rate'] as num?) ?? 0,
    );
  }
}

class DashboardStatistics {
  final int month;
  final int year;
  final num allTimeEarnings;
  final GrowthStat weeklySales;
  final GrowthStat totalSales;
  final GrowthStat totalOrders;
  final GrowthStat itemsSold;

  const DashboardStatistics({
    required this.month,
    required this.year,
    this.allTimeEarnings = 0,
    this.weeklySales = const GrowthStat(),
    this.totalSales = const GrowthStat(),
    this.totalOrders = const GrowthStat(),
    this.itemsSold = const GrowthStat(),
  });

  factory DashboardStatistics.fromJson(Map<String, dynamic>? json) {
    final now = DateTime.now();
    if (json == null) {
      return DashboardStatistics(month: now.month, year: now.year);
    }
    return DashboardStatistics(
      month: (json['month'] as num?)?.toInt() ?? now.month,
      year: (json['year'] as num?)?.toInt() ?? now.year,
      allTimeEarnings: (json['all_time_earnings'] as num?) ?? 0,
      weeklySales: GrowthStat.fromJson(json['weekly_sales']),
      totalSales: GrowthStat.fromJson(json['total_sales']),
      totalOrders: GrowthStat.fromJson(json['total_orders']),
      itemsSold: GrowthStat.fromJson(json['items_sold']),
    );
  }
}

class MonthlyChart {
  final int year;
  final List<num> data;

  const MonthlyChart({required this.year, this.data = const []});

  num get maxValue =>
      data.isEmpty ? 0 : data.reduce((a, b) => a > b ? a : b);

  factory MonthlyChart.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return MonthlyChart(year: DateTime.now().year);
    }
    return MonthlyChart(
      year: (json['year'] as num?)?.toInt() ?? DateTime.now().year,
      data: ((json['data'] as List?) ?? [])
          .map((e) => (e as num?) ?? 0)
          .toList(),
    );
  }
}

class ProductUnit {
  final int? id;
  final String? name;
  final String? shortName;

  const ProductUnit({this.id, this.name, this.shortName});

  factory ProductUnit.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ProductUnit();
    return ProductUnit(
      id: (json['id'] as num?)?.toInt(),
      name: json['name'],
      shortName: json['short_name'],
    );
  }
}

class TopSellingProduct {
  final int id;
  final String name;
  final String? sku;
  final String? image;
  final ProductUnit unit;
  final int totalQuantitySold;
  final int currentStock;

  const TopSellingProduct({
    required this.id,
    required this.name,
    this.sku,
    this.image,
    this.unit = const ProductUnit(),
    this.totalQuantitySold = 0,
    this.currentStock = 0,
  });

  factory TopSellingProduct.fromJson(Map<String, dynamic> json) {
    return TopSellingProduct(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] ?? '',
      sku: json['sku'],
      image: json['image'],
      unit: ProductUnit.fromJson(json['unit']),
      totalQuantitySold: (json['total_quantity_sold'] as num?)?.toInt() ?? 0,
      currentStock: (json['current_stock'] as num?)?.toInt() ?? 0,
    );
  }
}

class LowStockProduct {
  final int id;
  final String name;
  final String? sku;
  final String? image;
  final ProductUnit unit;
  final int currentStock;
  final int minStockLevel;

  const LowStockProduct({
    required this.id,
    required this.name,
    this.sku,
    this.image,
    this.unit = const ProductUnit(),
    this.currentStock = 0,
    this.minStockLevel = 0,
  });

  bool get isOutOfStock => currentStock <= 0;

  double get progress {
    if (minStockLevel <= 0) return 0;
    return (currentStock / minStockLevel).clamp(0, 1).toDouble();
  }

  factory LowStockProduct.fromJson(Map<String, dynamic> json) {
    return LowStockProduct(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] ?? '',
      sku: json['sku'],
      image: json['image'],
      unit: ProductUnit.fromJson(json['unit']),
      currentStock: (json['current_stock'] as num?)?.toInt() ?? 0,
      minStockLevel: (json['min_stock_level'] as num?)?.toInt() ?? 0,
    );
  }
}

class DashboardSummary {
  final num todaySales;
  final int todayOrders;
  final int newCustomersToday;
  final int totalCustomers;
  final int totalProducts;
  final int lowStockCount;
  final int outOfStockCount;

  const DashboardSummary({
    this.todaySales = 0,
    this.todayOrders = 0,
    this.newCustomersToday = 0,
    this.totalCustomers = 0,
    this.totalProducts = 0,
    this.lowStockCount = 0,
    this.outOfStockCount = 0,
  });

  factory DashboardSummary.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const DashboardSummary();
    return DashboardSummary(
      todaySales: (json['today_sales'] as num?) ?? 0,
      todayOrders: (json['today_orders'] as num?)?.toInt() ?? 0,
      newCustomersToday: (json['new_customers_today'] as num?)?.toInt() ?? 0,
      totalCustomers: (json['total_customers'] as num?)?.toInt() ?? 0,
      totalProducts: (json['total_products'] as num?)?.toInt() ?? 0,
      lowStockCount: (json['low_stock_count'] as num?)?.toInt() ?? 0,
      outOfStockCount: (json['out_of_stock_count'] as num?)?.toInt() ?? 0,
    );
  }
}

class DashboardData {
  final DashboardStatistics statistics;
  final MonthlyChart monthlyChart;
  final List<TopSellingProduct> topSellingProducts;
  final List<LowStockProduct> lowStockProducts;
  final DashboardSummary summary;

  const DashboardData({
    required this.statistics,
    required this.monthlyChart,
    this.topSellingProducts = const [],
    this.lowStockProducts = const [],
    this.summary = const DashboardSummary(),
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      statistics: DashboardStatistics.fromJson(
        json['statistics'] as Map<String, dynamic>?,
      ),
      monthlyChart: MonthlyChart.fromJson(
        json['monthly_chart'] as Map<String, dynamic>?,
      ),
      topSellingProducts: ((json['top_selling_products'] as List?) ?? [])
          .map((e) => TopSellingProduct.fromJson(e as Map<String, dynamic>))
          .toList(),
      lowStockProducts: ((json['low_stock_products'] as List?) ?? [])
          .map((e) => LowStockProduct.fromJson(e as Map<String, dynamic>))
          .toList(),
      summary: DashboardSummary.fromJson(
        json['summary'] as Map<String, dynamic>?,
      ),
    );
  }
}
