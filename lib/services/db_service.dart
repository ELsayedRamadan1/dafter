import 'package:hive/hive.dart';
import 'package:dafter/models/sale_entry.dart';
import 'package:dafter/models/debt_entry.dart';

class DbService {
  static const String salesBox = 'sales_box';
  static const String debtsBox = 'debts_box';

  static Future<void> init() async {
    // Register adapters if not registered yet. Generated files will provide adapters.
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(SaleEntryAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(DebtEntryAdapter());
    }

    await Hive.openBox<SaleEntry>(salesBox);
    await Hive.openBox<DebtEntry>(debtsBox);
  }

  static Box<SaleEntry> getSalesBox() => Hive.box<SaleEntry>(salesBox);
  static Box<DebtEntry> getDebtsBox() => Hive.box<DebtEntry>(debtsBox);

  static Future<void> addSale(SaleEntry entry) async {
    final box = getSalesBox();
    // Use add() to let Hive generate a valid auto-incrementing key
    int key = await box.add(entry);
    entry.id = key;
    await box.put(key, entry);
    // Ensure data is flushed to disk so it survives process termination
    await box.flush();
  }

  static Future<void> deleteSale(int id) async {
    final box = getSalesBox();
    await box.delete(id);
    await box.flush();
  }

  static Future<void> addDebt(DebtEntry entry) async {
    final box = getDebtsBox();
    // Use add() to let Hive generate a valid auto-incrementing key
    int key = await box.add(entry);
    entry.id = key;
    await box.put(key, entry);
    // Ensure data is flushed to disk so it survives process termination
    await box.flush();
  }

  static Future<void> deleteDebt(int id) async {
    final box = getDebtsBox();
    await box.delete(id);
    await box.flush();
  }

  // -------------------- New helpers --------------------
  /// Update an existing sale entry (preserves key)
  static Future<void> updateSale(SaleEntry entry) async {
    final box = getSalesBox();
    await box.put(entry.id, entry);
    await box.flush();
  }

  /// Update an existing debt entry (preserves key)
  static Future<void> updateDebt(DebtEntry entry) async {
    final box = getDebtsBox();
    await box.put(entry.id, entry);
    await box.flush();
  }

  /// Remove debt and return the removed entry so caller may offer an undo
  static Future<DebtEntry?> removeDebtWithBackup(int id) async {
    final box = getDebtsBox();
    final existing = box.get(id);
    if (existing == null) return null;
    // Make a shallow copy to preserve values (HiveObject may be lazy)
    final backup = DebtEntry(
      id: existing.id,
      name: existing.name,
      amount: existing.amount,
      note: existing.note,
      date: existing.date,
      paid: existing.paid,
      payments: List<dynamic>.from(existing.payments),
      originalAmount: existing.originalAmount,
    );
    await box.delete(id);
    await box.flush();
    return backup;
  }

  /// Put a debt back with its original id (used for undo)
  static Future<void> putDebtWithId(DebtEntry entry) async {
    final box = getDebtsBox();
    await box.put(entry.id, entry);
    await box.flush();
  }

  /// Remove sale and return the removed entry so caller may offer an undo
  static Future<SaleEntry?> removeSaleWithBackup(int id) async {
    final box = getSalesBox();
    final existing = box.get(id);
    if (existing == null) return null;
    final backup = SaleEntry(
      id: existing.id,
      productName: existing.productName,
      quantity: existing.quantity,
      sellingPrice: existing.sellingPrice,
      costPrice: existing.costPrice,
      date: existing.date,
    );
    await box.delete(id);
    await box.flush();
    return backup;
  }

  /// Put a sale back with its original id (used for undo)
  static Future<void> putSaleWithId(SaleEntry entry) async {
    final box = getSalesBox();
    await box.put(entry.id, entry);
    await box.flush();
  }
  // ------------------ end new helpers ------------------
}
