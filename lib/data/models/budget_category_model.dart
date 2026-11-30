import '../../core/constants/category_palette.dart';

class BudgetCategoryModel {
  final String id;
  final String name;
  final String subtitle;
  final String iconKey;
  final int limit;
  final int order;
  final int colorValue;

  const BudgetCategoryModel({
    required this.id,
    required this.name,
    required this.limit,
    required this.colorValue,
    this.subtitle = '',
    this.iconKey = 'default',
    this.order = 0,
  });

  BudgetCategoryModel copyWith({
    String? name,
    String? subtitle,
    String? iconKey,
    int? limit,
    int? colorValue,
    int? order,
  }) {
    return BudgetCategoryModel(
      id: id,
      name: name ?? this.name,
      subtitle: subtitle ?? this.subtitle,
      iconKey: iconKey ?? this.iconKey,
      limit: limit ?? this.limit,
      colorValue: colorValue ?? this.colorValue,
      order: order ?? this.order,
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'name': name,
        'subtitle': subtitle,
        'iconKey': iconKey,
        'limit': limit,
        'order': order,
        'colorValue': colorValue,
      };

  factory BudgetCategoryModel.fromMap(Map<String, dynamic> map) {
    final order = ((map['order'] as num?) ?? 0).toInt();
    return BudgetCategoryModel(
      id: map['id'] as String,
      name: map['name'] as String,
      subtitle: (map['subtitle'] as String?) ?? '',
      iconKey: (map['iconKey'] as String?) ?? 'default',
      limit: (map['limit'] as num).toInt(),
      order: order,
      // Data lama (sebelum ada warna) -> warna dari palet sesuai urutan.
      colorValue: ((map['colorValue'] as num?) ??
              CategoryPalette.colorValueAt(order))
          .toInt(),
    );
  }
}
