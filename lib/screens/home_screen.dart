// filepath: d:\dafter\lib\screens\home_screen.dart
import 'package:flutter/material.dart';
import 'daily_sales_screen.dart';
import 'summary_screen.dart';
import 'debts_screen.dart';
import 'package:dafter/services/db_service.dart';
import 'package:dafter/models/sale_entry.dart';
import 'package:dafter/models/debt_entry.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final _pages = const [
    DailySalesScreen(),
    SummaryScreen(),
    DebtsScreen(),
  ];

  void _onFabPressed() async {
    // Decide action based on currently selected tab
    switch (_selectedIndex) {
      case 0:
        await _showAddSaleDialog();
        break;
      case 1:
        // No add action for summary; inform user
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('لا توجد إضافة للملخص')));
        break;
      case 2:
        await _showAddDebtDialog();
        break;
      default:
        break;
    }
  }

  Future<void> _showAddSaleDialog() async {
    final productCtl = TextEditingController();
    final qtyCtl = TextEditingController();
    final sellCtl = TextEditingController();
    final costCtl = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إضافة مبيعة'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: productCtl, decoration: const InputDecoration(labelText: 'اسم المنتج')),
              SizedBox(height: 8,),

              TextField(controller: qtyCtl, decoration: const InputDecoration(labelText: 'الكمية'), keyboardType: TextInputType.number),
              SizedBox(height: 8,),

              TextField(controller: sellCtl, decoration: const InputDecoration(labelText: 'سعر البيع'), keyboardType: TextInputType.number),
              SizedBox(height: 8,),

              TextField(controller: costCtl, decoration: const InputDecoration(labelText: 'سعر التكلفة'), keyboardType: TextInputType.number),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('إلغاء')),
          ElevatedButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('إضافة')),
        ],
      ),
    );

    if (!mounted) return;
    if (result != true) return;

    final name = productCtl.text.trim();
    final qty = double.tryParse(qtyCtl.text.trim()) ?? 0.0;
    final sell = double.tryParse(sellCtl.text.trim()) ?? 0.0;
    final cost = double.tryParse(costCtl.text.trim()) ?? 0.0;

    if (name.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('أدخل اسم المنتج')));
      return;
    }

    final entry = SaleEntry(
      id: 0, // Will be replaced by Hive's auto-increment key
      productName: name,
      quantity: qty,
      sellingPrice: sell,
      costPrice: cost,
      date: DateTime.now(),
    );

    await DbService.addSale(entry);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تمت إضافة المبيعة')));
  }

  Future<void> _showAddDebtDialog() async {
    final nameCtl = TextEditingController();
    final amountCtl = TextEditingController();
    final noteCtl = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إضافة دين'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtl, decoration: const InputDecoration(labelText: 'الاسم')),
              SizedBox(height: 8,),
              TextField(controller: amountCtl, decoration: const InputDecoration(labelText: 'المبلغ'), keyboardType: TextInputType.number),
              SizedBox(height: 8,),

              TextField(controller: noteCtl, decoration: const InputDecoration(labelText: 'ملاحظة (اختياري)')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('إلغاء')),
          ElevatedButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('إضافة')),
        ],
      ),
    );

    if (!mounted) return;
    if (result != true) return;

    final name = nameCtl.text.trim();
    final amount = double.tryParse(amountCtl.text.trim()) ?? 0.0;
    final note = noteCtl.text.trim().isEmpty ? null : noteCtl.text.trim();

    if (name.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('أدخل الاسم')));
      return;
    }

    final entry = DebtEntry(
      id: 0, // Will be replaced by Hive's auto-increment key
      name: name,
      amount: amount,
      note: note,
      date: DateTime.now(),
      paid: false,
    );

    await DbService.addDebt(entry);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تمت إضافة الدين')));
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.orangeAccent,
          title: const Text('الدفتر ', style: TextStyle(fontSize: 28)),
        ),
        body: _pages[_selectedIndex],
        floatingActionButton: _selectedIndex == 1
            ? null
            : FloatingActionButton(
                onPressed: _onFabPressed,
                child: const Icon(Icons.add),
              ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedIndex,
          backgroundColor: Colors.orangeAccent,
          selectedItemColor: Colors.white,
          unselectedItemColor: Colors.black,
          onTap: (i) => setState(() => _selectedIndex = i),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.note_alt), label: 'المبيعات'),
            BottomNavigationBarItem(icon: Icon(Icons.summarize), label: 'الملخص'),
            BottomNavigationBarItem(icon: Icon(Icons.person_off), label: 'الديون'),
          ],
        ),
      ),
    );
  }
}
