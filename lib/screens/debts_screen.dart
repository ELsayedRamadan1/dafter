// filepath: d:\dafter\lib\screens\debts_screen.dart
import 'package:flutter/material.dart';
import 'package:dafter/services/db_service.dart';
import 'package:dafter/models/debt_entry.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'debt_detail_screen.dart';

class DebtsScreen extends StatelessWidget {
  const DebtsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final box = DbService.getDebtsBox();

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('\u0627\u0644\u062f\u064a\u0648\u0646', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: box.listenable(),
              builder: (context, Box<DebtEntry> b, _) {
                // Show newest debts first
                final items = b.values.toList().cast<DebtEntry>().reversed.toList();
                if (items.isEmpty) {
                  return const Center(child: Text('\u0644\u0627 \u062a\u0648\u062c\u062f \u062f\u064a\u0648\u0646 \u062d\u0627\u0644\u064a\u0627\u064b'));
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
                            content: const Text('\u0647\u0644 \u0623\u0646\u062a \u0645\u062a\u0623\u0643\u062f \u0645\u0646 \u062d\u0632\u0641 \u0627\u0644\u062f\u064a\u0646?'),
                            actions: [
                              TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('\u0625\u0644\u063a\u0627\u0621')),
                              ElevatedButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('\u062d\u0632\u0641')),
                            ],
                          ),
                        );

                        if (confirmed != true) return false;

                        final backup = await DbService.removeDebtWithBackup(e.id);
                        if (backup == null) return true;

                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: const Text('\u062a\u0645 \u062d\u0632\u0641 \u0627\u0644\u062f\u064a\u0646'),
                          action: SnackBarAction(
                            label: 'تراجع',
                            onPressed: () async {
                              await DbService.putDebtWithId(backup);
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
                        title: Text(e.name),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if ((e.note ?? '').isNotEmpty) Text(e.note ?? ''),
                            Text(dateStr, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                          ],
                        ),
                        // Tapping the card opens debt details (no quick toggle)
                        onTap: () async {
                          await Navigator.of(context).push(MaterialPageRoute(builder: (_) => DebtDetailScreen(debt: e)));
                        },
                        // Provide a delete button on each card (besides swipe-to-delete)
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('${e.amount.toStringAsFixed(2)} \u062c'),
                                const SizedBox(height: 4),
                                Text(e.paid ? '\u0645\u0633\u062f\u0651\u062f' : '\u063a\u064a\u0631 \u0645\u0633\u062f\u0651\u062f', style: TextStyle(color: e.paid ? Colors.green : Colors.red)),
                              ],
                            ),
                            const SizedBox(width: 16),
                            // IconButton(
                            //   icon: const Icon(Icons.delete, color: Colors.grey),
                            //   onPressed: () async {
                            //     final confirmed = await showDialog<bool>(
                            //       context: context,
                            //       builder: (ctx) => AlertDialog(
                            //          title: const Text('\u062a\u0623\u0643\u064a\u062f \u062d\u0632\u0641'),
                            //         content: const Text('\u0647\u0644 \u0623\u0646\u062a \u0645\u062a\u0623\u0643\u062f \u0645\u0646 \u062d\u0632\u0641 \u0627\u0644\u062f\u064a\u0646?'),
                            //         actions: [
                            //           TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('\u0625\u0644\u063a\u0627\u0621')),
                            //           ElevatedButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('\u062d\u0632\u0641')),
                            //         ],
                            //       ),
                            //     );
                            //
                            //     if (confirmed != true) return;
                            //
                            //     final backup = await DbService.removeDebtWithBackup(e.id);
                            //     if (backup == null) return;
                            //
                            //     ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            //       content: const Text('\u062a\u0645 \u062d\u0632\u0641 \u0627\u0644\u062d\u064a\u0646'),
                            //       action: SnackBarAction(
                            //         label: 'تراجع',
                            //         onPressed: () async {
                            //           await DbService.putDebtWithId(backup);
                            //         },
                            //       ),
                            //     ));
                            //   },
                            // ),
                          ],
                        ),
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
