import 'package:flutter/material.dart';
import 'package:dafter/models/debt_entry.dart';
import 'package:dafter/services/db_service.dart';

class DebtPaymentDialog extends StatefulWidget {
  final DebtEntry debt;
  const DebtPaymentDialog({Key? key, required this.debt}) : super(key: key);

  @override
  State<DebtPaymentDialog> createState() => _DebtPaymentDialogState();
}

class _DebtPaymentDialogState extends State<DebtPaymentDialog> {
  final _amountCtl = TextEditingController();
  final _noteCtl = TextEditingController();
  bool _loading = false;
  // mode: true => payment (customer pays), false => charge (customer takes more)
  bool _isPayment = true;

  @override
  void dispose() {
    _amountCtl.dispose();
    _noteCtl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _amountCtl.text.trim();
    final amt = double.tryParse(text) ?? 0.0;
    if (amt <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('الرجاء إدخال مبلغ صحيح')));
      return;
    }

    setState(() => _loading = true);
    if (_isPayment) {
      // Apply payment locally then update the DB
      final applied = widget.debt.applyPayment(amt, note: _noteCtl.text.trim(), at: DateTime.now());
      await DbService.updateDebt(widget.debt);
      setState(() => _loading = false);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم تطبيق دفعة: ${applied.toStringAsFixed(2)} ج')));
      Navigator.of(context).pop(true);
    } else {
      // Add charge
      widget.debt.addCharge(amt, note: _noteCtl.text.trim(), at: DateTime.now());
      await DbService.updateDebt(widget.debt);
      setState(() => _loading = false);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم إضافة دين: ${amt.toStringAsFixed(2)} ج')));
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('إضافة دفعة / دين'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('المتبقي: ${widget.debt.amount.toStringAsFixed(2)} ج'),
            const SizedBox(height: 8),
            ToggleButtons(
              isSelected: [_isPayment, !_isPayment],
              onPressed: (i) => setState(() => _isPayment = i == 0),
              children: const [
                Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('دفعة', style: TextStyle(color: Colors.green))),
                Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('دين', style: TextStyle(color: Colors.red))),
              ],
            ),
            const SizedBox(height: 8),
            TextField(controller: _amountCtl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'المبلغ')),
            TextField(controller: _noteCtl, decoration: const InputDecoration(labelText: 'ملاحظة (اختياري)')),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('إلغاء')),
        ElevatedButton(onPressed: _loading ? null : _submit, child: _loading ? const CircularProgressIndicator() : const Text('تأكيد')),
      ],
    );
  }
}
