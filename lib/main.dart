import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle; // Required to read local file assets

void main() {
  runApp(const InstiPlaceApp());
}

class InstiPlaceApp extends StatelessWidget {
  const InstiPlaceApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'InstiPlace Hub',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: Colors.grey[100],
      ),
      home: const MainNavigationScreen(),
    );
  }
}

// ============================================================================
// CENTRAL NAVIGATION BRIDGE (Ties all 4 modules into one UI framework)
// ============================================================================
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({Key? key}) : super(key: key);

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  List <PlacementModel> sharedPlacements=[];

  final List<Widget> _screens = [
    const PlacementListScreen(),     // Module 2 Entry
    const CompanyGridScreen(),        // Module 4 Entry
    const RegistrationFormScreen(),   // Module 1 Entry
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.indigo,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.school), label: 'Placements'),
          BottomNavigationBarItem(icon: Icon(Icons.business), label: 'Partners'),
          BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Register Drive'),
        ],
      ),
    );
  }
}

// ============================================================================
// MODULE 2: STRUCTURED LOCAL JSON DATA FETCHING & UI RENDERING
// Responsible: Member 2
// ============================================================================
class PlacementModel {
  final int id;
  final String name;
  final String companyName;
  final String catchPhrase;
  final String email;

  PlacementModel({
    required this.id,
    required this.name,
    required this.companyName,
    required this.catchPhrase,
    required this.email,
  });

  factory PlacementModel.fromJson(Map<String, dynamic> json) {
    return PlacementModel(
      id: json['id'],
      name: json['name'] ?? 'N/A',
      companyName: json['companyName'] ?? 'Tech Corporation',
      catchPhrase: json['catchPhrase'] ?? 'Software Engineer',
      email: json['email'] ?? 'contact@institute.com',
    );
  }
}

class PlacementListScreen extends StatefulWidget {
  const PlacementListScreen({Key? key}) : super(key: key);

  @override
  State<PlacementListScreen> createState() => _PlacementListScreenState();
}

class _PlacementListScreenState extends State<PlacementListScreen> {
  List<PlacementModel> placements = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadJsonDataAsset();
  }

  // Parses data asynchronously from the bundled system directory file
  Future<void> loadJsonDataAsset() async {
    try {
      // Simulates network delay for professional loading spinner demonstration
      await Future.delayed(const Duration(milliseconds: 800));
      
      final String jsonString = await rootBundle.loadString('assets/placement_data.json');
      final List<dynamic> jsonList = jsonDecode(jsonString);
      
      setState(() {
        placements = jsonList.map((data) => PlacementModel.fromJson(data)).toList();
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Placement Tracker')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.indigo))
          : ListView.builder(
              itemCount: placements.length,
              itemBuilder: (context, index) {
                final student = placements[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  elevation: 2,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.indigo,
                      child: Text(student.name[0], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                    title: Text(student.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('Company: ${student.companyName}\nDesignation: ${student.catchPhrase}'),
                    isThreeLine: true,
                    trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                    onTap: () {
                      // Delivers individual structured entity directly across modules to Member 4's detail view
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PlacementDetailScreen(student: student),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}

// ============================================================================
// MODULE 4: PARTNER DASHBOARD GRID & DETAILED DEEP LINKS
// Responsible: Member 4
// ============================================================================
class CompanyGridScreen extends StatelessWidget {
  const CompanyGridScreen({Key? key}) : super(key: key);

  final List<Map<String, String>> companies = const [
    {'name': 'Google India', 'logo': 'G', 'package': '12.5 LPA'},
    {'name': 'Microsoft Corporation', 'logo': 'M', 'package': '16.0 LPA'},
    {'name': 'Amazon AWS', 'logo': 'A', 'package': '14.2 LPA'},
    {'name': 'TCS Digital', 'logo': 'T', 'package': '7.0 LPA'},
    {'name': 'Infosys Limited', 'logo': 'I', 'package': '6.2 LPA'},
    {'name': 'Wipro Technologies', 'logo': 'W', 'package': '5.5 LPA'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Our Hiring Partners')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.15,
          ),
          itemCount: companies.length,
          itemBuilder: (context, index) {
            final comp = companies[index];
            return Card(
              color: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.indigo.withOpacity(0.1),
                    child: Text(comp['logo']!, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.indigo)),
                  ),
                  const SizedBox(height: 8),
                  Text(comp['name']!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold), //textAlign: Center
                  ),
                  const SizedBox(height: 4),
                  Text('Avg Package: ${comp['package']}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class PlacementDetailScreen extends StatelessWidget {
  final PlacementModel student;
  const PlacementDetailScreen({Key? key, required this.student}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Alumni Placement File')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 36,
                    backgroundColor: Colors.indigo,
                    child: Text(student.name[0], style: const TextStyle(fontSize: 28, color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 12),
                const Text('Alumni Name', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 13)),
                Text(student.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                const Text('Corporate Placement', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 13)),
                Text(student.companyName, style: const TextStyle(fontSize: 16, color: Colors.indigo, fontWeight: FontWeight.w600)),
                const SizedBox(height: 16),
                const Text('Assigned Work Role', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 13)),
                Text(student.catchPhrase, style: const TextStyle(fontSize: 15, fontStyle: FontStyle.italic)),
                const SizedBox(height: 16),
                const Text('Alumni Verification Email', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 13)),
                Text(student.email, style: const TextStyle(fontSize: 14)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// MODULE 1: INTERACTIVE FORM INPUT & VALIDATION RUNTIMES
// Responsible: Member 1
// ============================================================================
class RegistrationFormScreen extends StatefulWidget {
  const RegistrationFormScreen({Key? key}) : super(key: key);

  @override
  State<RegistrationFormScreen> createState() => _RegistrationFormScreenState();
}

class _RegistrationFormScreenState extends State<RegistrationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _skillsController = TextEditingController();

  void _validateAndSubmit() {
    if (_formKey.currentState!.validate()) {
      // Input verified: Securely routes parameters downstream to Member 3's screen
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => StudentProfileScreen(
            name: _nameController.text,
            email: _emailController.text,
            skills: _skillsController.text,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Drive Registration')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: const Text(
                      'Campus Placement Registration Portal',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.indigo),
                                    //    textAlign: Center,
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Full Name', border: OutlineInputBorder()),
                    validator: (value) => value == null || value.isEmpty ? 'Please enter your official student record name' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Student Email Address', border: OutlineInputBorder()),
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Email entry cannot be blank';
                      if (!value.contains('@')) return 'Enter a verified email formatting handle';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _skillsController,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Technical Competency (e.g. Dart, Flutter, Java)', border: OutlineInputBorder()),
                    validator: (value) => value == null || value.isEmpty ? 'List core technical proficiencies' : null,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _validateAndSubmit,
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14), backgroundColor: Colors.indigo),
                    child: const Text('Generate Profile Review Card', style: TextStyle(fontSize: 15, color: Colors.white)),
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

// ============================================================================
// MODULE 3: STUDENT DATA SNAKSHOT VISUALIZER (Displays Form Input Results)
// Responsible: Member 3
// ============================================================================
class StudentProfileScreen extends StatelessWidget {
  final String name;
  final String email;
  final String skills;

  const StudentProfileScreen({
    Key? key,
    required this.name,
    required this.email,
    required this.skills,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registration Receipt Ledger')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.indigo,
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const CircleAvatar(radius: 32, backgroundColor: Colors.white, child: Icon(Icons.assignment_ind, size: 36, color: Colors.indigo)),
                  const SizedBox(height: 12),
                  Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 4),
                  Text(email, style: const TextStyle(color: Colors.white70, fontSize: 14)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 2,
              child: ListTile(
                leading: const Icon(Icons.verified, color: Colors.green),
                title: const Text('Registered Skills Profile', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 6.0),
                  child: Text(skills, style: const TextStyle(fontSize: 14, color: Colors.black87, height: 1.3)),
                ),
              ),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Drive tracking application logged successfully.')),
                );
              },
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 45), backgroundColor: Colors.indigo),
              child: const Text('Finalize Submission Ledger', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}