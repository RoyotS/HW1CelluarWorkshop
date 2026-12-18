import 'package:material_ui/material_ui.dart';

import 'rental_logic.dart';

// Student IDs for personal rental limit
const kStudentIds = ['123456789', ''];

void main() {
  runApp(const RentalApp());
}

class RentalApp extends StatelessWidget {
  const RentalApp({super.key});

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
  // Controllers for rental input fields
  final _nameController = TextEditingController();
  final _computersController = TextEditingController();
  final _hoursController = TextEditingController();

  // Additional equipment
  bool _charger = false;
  bool _bag = false;

  // Calculate the personal rental limit
  final int _limit = personalLimit(kStudentIds[0], kStudentIds[1]);

  // Validation errors for input fields
  Map<String, String> _errors = {};

  // Store the current rental calculation result
  RentalQuote? _quote;

  @override
  void dispose() {
    _nameController.dispose();
    _computersController.dispose();
    _hoursController.dispose();
    super.dispose();
  }

  // Validate input and calculate rental cost
  void _calculate() {
    final ParseResult result = parseRequest(
      _nameController.text,
      _computersController.text,
      _hoursController.text,
      _limit,
      _charger,
      _bag,
    );

    setState(() {
      _errors = result.errors;

      if (result.req != null) {
        _quote = calculate(result.req!);
      } else {
        _quote = null;
      }
    });
  }

  // Confirm rental
  void _confirm() {
    debugPrint('Confirm button pressed');
  }

  // Reset the rental form
  void _newRental() {
    debugPrint('New rental button pressed');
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
            decoration: InputDecoration(
              labelText: 'שם המשכיר',
              border: const OutlineInputBorder(),
              errorText: _errors['name'],
            ),
          ),

          const SizedBox(height: 16),

          // Number of computers
          TextField(
            controller: _computersController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'מספר מחשבים (1-5)',
              border: const OutlineInputBorder(),
              errorText: _errors['Computer'],
            ),
          ),

          const SizedBox(height: 16),

          // Number of hours
          TextField(
            controller: _hoursController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'מספר שעות (1-8)',
              border: const OutlineInputBorder(),
              errorText: _errors['Hours'],
            ),
          ),

          const SizedBox(height: 16),

          // Additional charger
          CheckboxListTile(
            title: const Text('מטען נוסף (5 ש"ח למחשב)'),
            value: _charger,
            onChanged: (bool? value) {
              setState(() {
                _charger = value ?? false;
              });
            },
          ),

          // Carrying bag
          CheckboxListTile(
            title: const Text('תיק נשיאה (8 ש"ח למחשב)'),
            value: _bag,
            onChanged: (bool? value) {
              setState(() {
                _bag = value ?? false;
              });
            },
          ),

          const SizedBox(height: 16),

          // Display the personal rental limit
          Text(
            'מגבלה אישית: עד $_limit שעות שימוש מצטברות (מחשבים × שעות)',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),

          // Display personal limit error
          if (_errors.containsKey('Limit'))
            Text(
              _errors['Limit']!,
              style: const TextStyle(
                color: Colors.red,
                fontSize: 14,
              ),
            ),

          const SizedBox(height: 24),

          // Calculate and confirm buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _calculate,
                  child: const Text('חישוב עלות'),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: ElevatedButton(
                  onPressed: _confirm,
                  child: const Text('אישור השכרה'),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // New rental button
          ElevatedButton(
            onPressed: _newRental,
            child: const Text('השכרה חדשה'),
          ),

          // Display results only after a successful calculation
          if (_quote != null) ...[
            const SizedBox(height: 24),
            _ResultCard(quote: _quote!),
          ],
        ],
      ),
    );
  }
}

// Display rental price breakdown
class _ResultCard extends StatelessWidget {
  final RentalQuote quote;

  const _ResultCard({required this.quote});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'פירוט העלות',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const Divider(),

            Text('עלות המחשבים: ${money(quote.laptops)} ₪'),

            Text('ציוד נלווה: ${money(quote.accessories)} ₪'),

            Text(
              'הנחה (${quote.percent}%): -${money(quote.discount)} ₪',
            ),

            const Divider(),

            Text(
              'סה"כ לתשלום: ${money(quote.total)} ₪',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
