import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'db.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppDb.instance.init();
  runApp(const FieldMonitorApp());
}

class FieldMonitorApp extends StatelessWidget {
  const FieldMonitorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Field Monitor',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.green,
      ),
      home: const LoginPage(),
    );
  }
}

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final idController = TextEditingController();
    final pinController = TextEditingController();

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.agriculture,
                    size: 72,
                    color: Colors.green,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'FIELD MONITOR',
                    style: TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text('Smart Field & Grower Monitoring'),
                  const SizedBox(height: 25),
                  TextField(
                    controller: idController,
                    decoration: const InputDecoration(
                      labelText: 'Supervisor ID / Mobile',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: pinController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'PIN / Password',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const DashboardPage(),
                          ),
                        );
                      },
                      child: const Text('LOGIN'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Demo: any ID and PIN',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int farmers = 0;
  int fields = 0;
  int visits = 0;

  Future<void> load() async {
    final farmerCount = await AppDb.instance.count('farmers');
    final fieldCount = await AppDb.instance.count('fields');
    final visitCount = await AppDb.instance.count('visits');

    if (mounted) {
      setState(() {
        farmers = farmerCount;
        fields = fieldCount;
        visits = visitCount;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Field Monitor'),
        actions: [
          IconButton(
            onPressed: load,
            icon: const Icon(Icons.sync),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Dashboard',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                stat('Farmers', farmers, Icons.people),
                const SizedBox(width: 8),
                stat('Fields', fields, Icons.grass),
                const SizedBox(width: 8),
                stat('Visits', visits, Icons.assignment),
              ],
            ),
            const SizedBox(height: 18),
            action(
              'Add Farmer',
              Icons.person_add,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const FarmerPage(),
                  ),
                ).then((_) => load());
              },
            ),
            action(
              'Add Field',
              Icons.add_location_alt,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const FieldPage(),
                  ),
                ).then((_) => load());
              },
            ),
            action(
              'Add Field Visit',
              Icons.edit_note,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const VisitPage(),
                  ),
                ).then((_) => load());
              },
            ),
            action(
              'Visit History',
              Icons.history,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const VisitHistoryPage(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget stat(String label, int value, IconData icon) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Icon(icon, color: Colors.green),
              Text(
                '$value',
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(label),
            ],
          ),
        ),
      ),
    );
  }

  Widget action(String title, IconData icon, VoidCallback function) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          child: Icon(icon),
        ),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: function,
      ),
    );
  }
}

class FarmerPage extends StatefulWidget {
  const FarmerPage({super.key});

  @override
  State<FarmerPage> createState() => _FarmerPageState();
}

class _FarmerPageState extends State<FarmerPage> {
  final controllers = List.generate(
    7,
    (_) => TextEditingController(),
  );

  final labels = [
    'Farmer Name',
    'CNIC',
    'Mobile',
    'Village',
    'Agreement No.',
    'Number of Barns',
    'Cultivation Area (Acres)',
  ];

  Future<void> save() async {
    if (controllers[0].text.trim().isEmpty) {
      return;
    }

    await AppDb.instance.insert(
      'farmers',
      {
        'name': controllers[0].text,
        'cnic': controllers[1].text,
        'mobile': controllers[2].text,
        'village': controllers[3].text,
        'agreement': controllers[4].text,
        'barns': controllers[5].text,
        'area': controllers[6].text,
      },
    );

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: 'Add Farmer',
      labels: labels,
      controllers: controllers,
      onSave: save,
    );
  }
}

class FieldPage extends StatefulWidget {
  const FieldPage({super.key});

  @override
  State<FieldPage> createState() => _FieldPageState();
}

class _FieldPageState extends State<FieldPage> {
  final controllers = List.generate(
    7,
    (_) => TextEditingController(),
  );

  final labels = [
    'Farmer Name',
    'Field Name / No.',
    'Area (Acres)',
    'GPS Coordinates',
    'Soil Type',
    'Variety / Hybrid',
    'Planting Date',
  ];

  Future<void> save() async {
    await AppDb.instance.insert(
      'fields',
      {
        'farmer': controllers[0].text,
        'name': controllers[1].text,
        'area': controllers[2].text,
        'gps': controllers[3].text,
        'soil': controllers[4].text,
        'variety': controllers[5].text,
        'planting_date': controllers[6].text,
      },
    );

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: 'Add Field',
      labels: labels,
      controllers: controllers,
      onSave: save,
    );
  }
}

class VisitPage extends StatefulWidget {
  const VisitPage({super.key});

  @override
  State<VisitPage> createState() => _VisitPageState();
}

class _VisitPageState extends State<VisitPage> {
  final controllers = List.generate(
    11,
    (_) => TextEditingController(),
  );

  final labels = [
    'Farmer Name',
    'Field Name / No.',
    'Crop Stage',
    'NTRM Status',
    'Tramline Status',
    'LCS Status',
    'CPA / Chemical Use',
    'Fertilizer',
    'Pest / Disease',
    'Field Condition',
    'Remarks',
  ];

  Future<void> save() async {
    await AppDb.instance.insert(
      'visits',
      {
        'date': DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now()),
        'farmer': controllers[0].text,
        'field': controllers[1].text,
        'stage': controllers[2].text,
        'ntrm': controllers[3].text,
        'tramline': controllers[4].text,
        'lcs': controllers[5].text,
        'cpa': controllers[6].text,
        'fertilizer': controllers[7].text,
        'pest': controllers[8].text,
        'condition': controllers[9].text,
        'remarks': controllers[10].text,
      },
    );

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: 'Add Field Visit',
      labels: labels,
      controllers: controllers,
      onSave: save,
      multiLineLast: true,
    );
  }
}

class FormPage extends StatelessWidget {
  final String title;
  final List<String> labels;
  final List<TextEditingController> controllers;
  final VoidCallback onSave;
  final bool multiLineLast;

  const FormPage({
    super.key,
    required this.title,
    required this.labels,
    required this.controllers,
    required this.onSave,
    this.multiLineLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (int i = 0; i < labels.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TextField(
                controller: controllers[i],
                maxLines:
                    multiLineLast && i == labels.length - 1 ? 4 : 1,
                decoration: InputDecoration(
                  labelText: labels[i],
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
          SizedBox(
            height: 50,
            child: FilledButton.icon(
              onPressed: onSave,
              icon: const Icon(Icons.save),
              label: const Text('SAVE'),
            ),
          ),
        ],
      ),
    );
  }
}

class VisitHistoryPage extends StatelessWidget {
  const VisitHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Visit History'),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: AppDb.instance.all('visits'),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final rows = snapshot.data!;

          if (rows.isEmpty) {
            return const Center(
              child: Text('No visits recorded yet.'),
            );
          }

          return ListView.builder(
            itemCount: rows.length,
            itemBuilder: (context, index) {
              final visit = rows[rows.length - 1 - index];

              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.assignment),
                  ),
                  title: Text(
                    '${visit['farmer'] ?? ''} — ${visit['field'] ?? ''}',
                  ),
                  subtitle: Text(
                    '${visit['date']}\n'
                    'Stage: ${visit['stage'] ?? ''} | '
                    'NTRM: ${visit['ntrm'] ?? ''}',
                  ),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
