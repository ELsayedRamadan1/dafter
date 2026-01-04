// filepath: d:\dafter\lib\models\debt_entry.dart
import 'package:hive/hive.dart';

part 'debt_entry.g.dart';

@HiveType(typeId: 1)
class DebtEntry extends HiveObject {
  @HiveField(0)
  int id;

  @HiveField(1)
  String name;

  // Remaining amount to be paid
  @HiveField(2)
  double amount;

  @HiveField(3)
  String? note;

  @HiveField(4)
  DateTime date;

  @HiveField(5)
  bool paid;

  // List of payments: each payment is a Map with keys: 'amount', 'note', 'date'
  @HiveField(6)
  List<dynamic> payments;

  // original amount when the debt was created
  @HiveField(7)
  double originalAmount;

  DebtEntry({
    required this.id,
    required this.name,
    required this.amount,
    this.note,
    required this.date,
    this.paid = false,
    List<dynamic>? payments,
    double? originalAmount,
  })  : payments = payments ?? <dynamic>[],
        originalAmount = originalAmount ?? amount;

  /// Add a payment record and update remaining amount. Returns actual applied amount.
  double applyPayment(double paidAmount, {String? note, DateTime? at}) {
    final before = amount;
    final applied = paidAmount >= before ? before : paidAmount;
    amount = (amount - applied).clamp(0.0, double.infinity);
    if (amount == 0) paid = true;

    // record a payment type entry (backwards compatible: older entries may lack 'type')
    payments.add({
      'amount': applied,
      'note': note,
      'date': (at ?? DateTime.now()).toIso8601String(),
      'type': 'payment',
    });

    return applied;
  }

  /// Add a new debt/charge to this entry (customer took more without paying).
  /// This increases both the current remaining amount and the originalAmount.
  void addCharge(double chargeAmount, {String? note, DateTime? at}) {
    if (chargeAmount <= 0) return;
    amount = (amount + chargeAmount);
    originalAmount = (originalAmount + chargeAmount);
    payments.add({
      'amount': chargeAmount,
      'note': note,
      'date': (at ?? DateTime.now()).toIso8601String(),
      'type': 'debt',
    });
    // if a charge was added, the debt cannot be paid
    if (amount > 0) paid = false;
  }

  /// Remove a payment by index and roll back its amount to the remaining balance
  double removePaymentAt(int index) {
    if (index < 0 || index >= payments.length) return 0.0;
    final p = payments.removeAt(index) as Map<dynamic, dynamic>;
    final amt = (p['amount'] as num).toDouble();
    final type = (p['type'] as String?) ?? 'payment';
    // if removed item was a payment, we roll it back (increase remaining). If it was a charge, removing it reduces remaining.
    if (type == 'payment') {
      amount = amount + amt;
      if (amount > 0) paid = false;
    } else {
      // type == 'debt' (a charge): removing the charge reduces the owed amount
      amount = (amount - amt).clamp(0.0, double.infinity);
      if (amount == 0) paid = true;
      // also adjust originalAmount down if possible
      originalAmount = (originalAmount - amt).clamp(0.0, double.infinity);
    }
    return amt;
  }
}
