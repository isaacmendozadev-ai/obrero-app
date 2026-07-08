/// Configuración general de la aplicación, almacenada como pares
/// clave-valor en la tabla `settings`.
class AppSettings {
  AppSettings({
    this.businessName = 'Mi Emprendimiento',
    this.defaultMargin = 1.0,
    this.currencySymbol = '\$',
    this.lowStockAlertsEnabled = true,
  });

  final String businessName;
  final double defaultMargin;
  final String currencySymbol;
  final bool lowStockAlertsEnabled;

  AppSettings copyWith({
    String? businessName,
    double? defaultMargin,
    String? currencySymbol,
    bool? lowStockAlertsEnabled,
  }) {
    return AppSettings(
      businessName: businessName ?? this.businessName,
      defaultMargin: defaultMargin ?? this.defaultMargin,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      lowStockAlertsEnabled: lowStockAlertsEnabled ?? this.lowStockAlertsEnabled,
    );
  }

  Map<String, String> toKeyValueMap() {
    return {
      'business_name': businessName,
      'default_margin': defaultMargin.toString(),
      'currency_symbol': currencySymbol,
      'low_stock_alerts_enabled': lowStockAlertsEnabled.toString(),
    };
  }

  factory AppSettings.fromKeyValueMap(Map<String, String> map) {
    return AppSettings(
      businessName: map['business_name'] ?? 'Mi Emprendimiento',
      defaultMargin: double.tryParse(map['default_margin'] ?? '') ?? 1.0,
      currencySymbol: map['currency_symbol'] ?? '\$',
      lowStockAlertsEnabled: (map['low_stock_alerts_enabled'] ?? 'true') == 'true',
    );
  }
}
