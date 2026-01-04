// filepath: d:\dafter\lib\screens\daily_sales_screen.dart
import 'package:flutter/material.dart';
import 'package:dafter/services/db_service.dart';
import 'package:dafter/models/sale_entry.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

class DailySalesScreen extends StatelessWidget {
  const DailySalesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final box = DbService.getSalesBox();

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('\u0627\u0644\u0645\u0628\u064a\u0639\u0627\u062a \u0627\u0644\u064a\u0648\u0645\u064a\u0629', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: box.listenable(),
              builder: (context, Box<SaleEntry> b, _) {
                // Show newest entries first by reversing the values list
                final items = b.values.toList().cast<SaleEntry>().reversed.toList();
                if (items.isEmpty) {
                  return const Center(child: Text('\u0644\u0645 \u064a\u062a\u0645 \u0625\u0636\u0627\u0641\u0629 \u0645\u0628\u064a\u0639\u0627\u062a \u0628\u0639\u062f', style: TextStyle(fontSize: 16)));
                }

                return ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const Divider(),
                  itemBuilder: (context, index) {
                    final e = items[index];
                    final fmt = DateFormat.yMd().add_jm();
                    final dateStr = fmt.format(e.date);
                    return Dismissible(
                      key: Key(e.id.toString()),
                      direction: DismissDirection.endToStart,
                      confirmDismiss: (_) async {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('\u062a\u0623\u0643\u064a\u062f \u062d\u0632\u0641'),
                            content: const Text('\u0647\u0644 \u0623\u0646\u062a \u0645\u062a\u0623\u0643\u062f \u0645\u0646 \u062d\u0632\u0641 \u0627\u0644\u0645\u0628\u064a\u0639\u0629?'),
                            actions: [
                              TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('\u0625\u0644\u063a\u0627\u0621')),
                              ElevatedButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('\u062d\u0632\u0641')),
                            ],
                          ),
                        );

                        if (confirmed != true) return false;

                        final backup = await DbService.removeSaleWithBackup(e.id);
                        if (backup == null) return true;

                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: const Text('\u062a\u0645 \u062d\u0632\u0641 \u0627\u0644\u0645\u0628\u064a\u0639\u0629'),
                          action: SnackBarAction(
                            label: 'تراجع',
                            onPressed: () async {
                              await DbService.putSaleWithId(backup);
                            },
                          ),
                        ));

                        return true;
                      },
                      background: Container(
                        color: Colors.red,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      child: ListTile(
                        title: Text(e.productName),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('\u0627\u0644\u0643\u0645\u064a\u0629: ${e.quantity}  | \u0633\u0639\u0631 \u0627\u0644\u0628\u064a\u0639: ${e.sellingPrice}'),
                            Text(dateStr, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                          ],
                        ),
                        trailing: Text('${e.profit.toStringAsFixed(2)} \u062c'),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
