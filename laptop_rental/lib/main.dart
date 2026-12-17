import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'השכרת מחשבים ניידים',
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: RentalPage(),
      ),
    );
  }
}

class RentalPage extends StatefulWidget {
  const RentalPage({super.key});

  @override
  State<RentalPage> createState() => _RentalPageState();
}

class _RentalPageState extends State<RentalPage> {
  final _nameController = TextEditingController();
  final _computersController = TextEditingController();
  final _hoursController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _computersController.dispose();
    _hoursController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('השכרת מחשבים ניידים'),
        centerTitle: true,
        backgroundColor: Colors.lightBlue,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'שם המשכיר',
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 16),

          // Number of computers
          TextField(
            controller: _computersController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'מספר מחשבים (1-5)',
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 16),

          // Number of hours
          TextField(
            controller: _hoursController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'מספר שעות (1-8)',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
    );
  }
}