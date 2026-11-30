class TransactionType {
  TransactionType._();

  static const String expense = 'expense';
  static const String saving = 'saving';
  static const String income = 'income';
}

class IncomeSource {
  IncomeSource._();

  static const String salary = 'salary';
  static const String bonus = 'bonus';
  static const String other = 'other';

  static const Map<String, String> labels = <String, String>{
    salary: 'Gaji Bulanan',
    bonus: 'THR / Bonus',
    other: 'Pemasukan Lainnya',
  };
}

class TransactionModel {
  final String id;
  final String type; // expense | saving | income
  final int amount;

  /// expense -> id kategori, saving -> id kantong, income -> kode sumber.
  final String targetId;
  final String note;
  final DateTime date;

  const TransactionModel({
    required this.id,
    required this.type,
    required this.amount,
    required this.targetId,
    required this.date,
    this.note = '',
  });

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'type': type,
        'amount': amount,
        'targetId': targetId,
        'note': note,
        'date': date.millisecondsSinceEpoch,
      };

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] as String,
      type: map['type'] as String,
      amount: (map['amount'] as num).toInt(),
      targetId: map['targetId'] as String,
      note: (map['note'] as String?) ?? '',
      date: DateTime.fromMillisecondsSinceEpoch((map['date'] as num).toInt()),
    );
  }
}
