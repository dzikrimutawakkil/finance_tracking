class SavingPocketModel {
  final String id;
  final String name;
  final int target;
  final int balance;
  final int createdAt; // millisecondsSinceEpoch
  final int colorValue; // color untuk card
  final String iconKey; // ikon untuk card

  const SavingPocketModel({
    required this.id,
    required this.name,
    required this.target,
    required this.createdAt,
    this.balance = 0,
    this.colorValue = 0xFF1E88E5, // default biru
    this.iconKey = 'savings', // default ikon
  });

  double get progress => target > 0 ? balance / target : 0;

  SavingPocketModel copyWith({
    String? name,
    int? target,
    int? balance,
    int? colorValue,
    String? iconKey,
  }) {
    return SavingPocketModel(
      id: id,
      name: name ?? this.name,
      target: target ?? this.target,
      balance: balance ?? this.balance,
      createdAt: createdAt,
      colorValue: colorValue ?? this.colorValue,
      iconKey: iconKey ?? this.iconKey,
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'name': name,
        'target': target,
        'balance': balance,
        'createdAt': createdAt,
        'colorValue': colorValue,
        'iconKey': iconKey,
      };

  factory SavingPocketModel.fromMap(Map<String, dynamic> map) {
    return SavingPocketModel(
      id: map['id'] as String,
      name: map['name'] as String,
      target: (map['target'] as num).toInt(),
      balance: ((map['balance'] as num?) ?? 0).toInt(),
      createdAt: ((map['createdAt'] as num?) ?? 0).toInt(),
      colorValue: ((map['colorValue'] as num?) ?? 0xFF1E88E5).toInt(),
      iconKey: (map['iconKey'] as String?) ?? 'savings',
    );
  }
}
