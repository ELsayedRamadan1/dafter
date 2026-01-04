import 'package:flutter/material.dart';
import 'package:dafter/models/debt_entry.dart';
import 'package:dafter/widgets/debt_payment_dialog.dart';
import 'package:intl/intl.dart';
import 'package:dafter/services/db_service.dart';

class DebtDetailScreen extends StatefulWidget {
  final DebtEntry debt;
  const DebtDetailScreen({Key? key, required this.debt}) : super(key: key);

  @override
  State<DebtDetailScreen> createState() => _DebtDetailScreenState();
}

class _DebtDetailScreenState extends State<DebtDetailScreen> {
  late DebtEntry _debt;

  @override
  void initState() {
    super.initState();
    _debt = widget.debt;
  }

  Future<void> _addPayment() async {
    final res = await showDialog<bool>(context: context, builder: (_) => DebtPaymentDialog(debt: _debt));
    if (res == true) {
      // Dialog already updated the debt and saved in DB; reload UI
      // reload the up-to-date debt from box to reflect other changes
      final box = DbService.getDebtsBox();
      final latest = box.get(_debt.id);
      if (latest != null) _debt = latest;
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تفاصيل الدين')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('اسم: ${_debt.name}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('المتبقي: ${_debt.amount.toStringAsFixed(2)} ج'),
            const SizedBox(height: 8),
            Text('المبلغ الاصلي: ${_debt.originalAmount.toStringAsFixed(2)} ج'),
            const SizedBox(height: 12),
            const Text('سجل الدفعات:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Expanded(
              child: _debt.payments.isEmpty
                  ? const Center(child: Text('لا توجد دفعات بعد'))
                  : ListView.separated(
                      // Show newest payments first
                      itemCount: _debt.payments.length,
                      separatorBuilder: (_, __) => const Divider(),
                      itemBuilder: (context, visualIndex) {
                        // visualIndex 0 -> newest item, so map to real index
                        final realIndex = _debt.payments.length - 1 - visualIndex;
                        final p = _debt.payments[realIndex] as Map<dynamic, dynamic>;
                        final amt = (p['amount'] as num).toDouble();
                        final note = p['note'] as String?;
                        final dateStr = p['date'] as String? ?? '';
                        final type = (p['type'] as String?) ?? 'payment';
                        // color: green for payment, red for debt/charge
                        final color = type == 'payment' ? Colors.green : Colors.red;
                        // try to format date if ISO string
                        String formattedDate = dateStr;
                        try {
                          final dt = DateTime.parse(dateStr);
                          formattedDate = DateFormat.yMd().add_jm().format(dt);
                        } catch (_) {}

                        return ListTile(
                          title: Text('${amt.toStringAsFixed(2)} ج', style: TextStyle(color: color, fontWeight: FontWeight.bold)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if ((note ?? '').isNotEmpty) Text(note!),
                              Text(formattedDate, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                            ],
                          ),
                          trailing: IconButton(
                            icon: Icon(Icons.delete, color: Colors.grey[600]),
                            onPressed: () async {
                              // remove payment at realIndex & save
                              final removed = _debt.removePaymentAt(realIndex);
                              await DbService.updateDebt(_debt);
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم حذف السجل: ${removed.toStringAsFixed(2)} ج')));
                              setState(() {});
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(onPressed: _addPayment, child: const Icon(Icons.add)),
    );
  }
}
