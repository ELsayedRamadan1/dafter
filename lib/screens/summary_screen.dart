// filepath: d:\dafter\lib\screens\summary_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:dafter/services/db_service.dart';
import 'package:dafter/models/sale_entry.dart';
import 'package:hive_flutter/hive_flutter.dart';

enum SummaryPeriod { daily, weekly, monthly, yearly }

class SummaryScreen extends StatefulWidget {
  const SummaryScreen({super.key});

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  SummaryPeriod _period = SummaryPeriod.daily;
  DateTime _selectedDate = DateTime.now();

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  bool _inPeriod(DateTime d) {
    if (_period == SummaryPeriod.daily) {
      return d.year == _selectedDate.year && d.month == _selectedDate.month && d.day == _selectedDate.day;
    } else if (_period == SummaryPeriod.weekly) {
      // compute week start as Monday
      final weekday = _selectedDate.weekday; // 1=Mon
      final weekStart = _selectedDate.subtract(Duration(days: weekday - 1));
      final weekEnd = weekStart.add(const Duration(days: 7));
      return d.isAtSameMomentAs(weekStart) || (d.isAfter(weekStart) && d.isBefore(weekEnd)) || d.isAtSameMomentAs(weekEnd.subtract(const Duration(seconds:1)));
    } else if (_period == SummaryPeriod.monthly) {
      return d.year == _selectedDate.year && d.month == _selectedDate.month;
    } else {
      // yearly
      return d.year == _selectedDate.year;
    }
  }

  @override
  Widget build(BuildContext context) {
    final box = DbService.getSalesBox();

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('الملخص', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DropdownButton<SummaryPeriod>(
                  value: _period,
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(value: SummaryPeriod.daily, child: Text('يومي')),
                    DropdownMenuItem(value: SummaryPeriod.weekly, child: Text('أسبوعي')),
                    DropdownMenuItem(value: SummaryPeriod.monthly, child: Text('شهري')),
                    DropdownMenuItem(value: SummaryPeriod.yearly, child: Text('سنوي')),
                  ],
                  onChanged: (v) {
                    if (v == null) return;
                    setState(() => _period = v);
                  },
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(onPressed: _pickDate, child: Text(DateFormat.yMd().format(_selectedDate))),
            ],
          ),
          const SizedBox(height: 12),

          Expanded(
            child: ValueListenableBuilder(
              valueListenable: box.listenable(),
              builder: (context, Box<SaleEntry> b, _) {
                final items = b.values.toList().cast<SaleEntry>();
                final filtered = items.where((e) => _inPeriod(e.date)).toList();
                // Show newest first
                filtered.sort((a, b) => b.date.compareTo(a.date));
                // totals
                double totalSales = 0.0;
                double totalProfit = 0.0;
                for (final s in filtered) {
                  totalSales += s.sellingPrice * s.quantity;
                  totalProfit += s.profit;
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('الإجمالي', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Theme.of(context).primaryColor)),
                            const SizedBox(height: 8),
                            Text('مجموع المبيعات: ${totalSales.toStringAsFixed(2)} ج'),
                            SizedBox(height: 8,),
                            Text('إجمالي الربح: ${totalProfit.toStringAsFixed(2)} ج'),
                            const SizedBox(height: 6),
                            Text('عدد العمليات: ${filtered.length}'),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: filtered.isEmpty
                          ? const Center(child: Text('لا توجد مبيعات للفترة المحددة'))
                          : ListView.separated(
                              itemCount: filtered.length,
                              separatorBuilder: (_, __) => const Divider(),
                              itemBuilder: (context, index) {
                                final s = filtered[index];
                                final dateStr = DateFormat.yMd().add_jm().format(s.date);
                                final amount = (s.sellingPrice * s.quantity);
                                return ListTile(
                                  title: Text(s.productName),
                                  subtitle: Text('$dateStr'),
                                  trailing: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text('${amount.toStringAsFixed(2)} ج', style: const TextStyle(fontWeight: FontWeight.bold)),
                                      Text('ربح: ${s.profit.toStringAsFixed(2)} ج', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
