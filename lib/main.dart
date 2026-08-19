import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
//import 'services/preload_packages.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:google_fonts/google_fonts.dart';
import '../screens/user/wrapper.dart';
import '../screens/admin/main_admin.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color.fromARGB(255, 255, 233, 202),
        ),
        textTheme: GoogleFonts.montserratTextTheme(),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _budget = TextEditingController();

  bool _nameError = false;
  bool _budgetError = false;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    const double contentMaxWidth = 280;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Sabah RailGuide',
          style: GoogleFonts.montserrat(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        centerTitle: true, // Keep the title centered
        backgroundColor: const Color.fromARGB(255, 255, 161, 30),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 7.0, vertical: 7.0),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color.fromARGB(255, 255, 161, 30),
                elevation: 3,
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 7),
                textStyle: GoogleFonts.montserrat(
                  fontWeight: FontWeight.w800,
                  fontSize: 10,
                ),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (context) => const SplashCheck(),
                  ),
                );
              },
              child: const Text('ADMIN 👤'),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Center(
                    child: Container(
                      width: screenWidth < contentMaxWidth
                          ? screenWidth * 0.9
                          : contentMaxWidth,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 20,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Logo
                          Center(
                            child: SizedBox(
                              width: screenWidth * 0.5,
                              height: screenWidth * 0.5,
                              child: Image.asset(
                                'assets/applogo.png',
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                          const SizedBox(height: 15),

                          // Title
                          Text(
                            'Welcome!',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.montserrat(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 5),

                          // Tagline
                          Text(
                            'Your Sabah journey, your budget, your plan! Explore affordable rail tours and create a personalized adventure in just a few taps.',
                            textAlign: TextAlign.justify,
                            style: GoogleFonts.montserrat(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 15),

                          // Instructions
                          Text(
                            'To start, fill in the details below:',
                            style: GoogleFonts.montserrat(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 10),

                          // Name input
                          TextField(
                            controller: _name,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(),
                              labelText: 'Your name',
                              errorText: _nameError
                                  ? "Name can't be empty"
                                  : null,
                              hintText: 'Enter your name',
                            ),
                          ),
                          const SizedBox(height: 10),

                          // Budget input
                          TextField(
                            controller: _budget,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(),
                              labelText: 'Your Trip Budget in RM',
                              errorText: _budgetError
                                  ? "Enter a valid number"
                                  : null,
                              hintText: 'Enter budget',
                            ),
                          ),
                          const SizedBox(height: 15),

                          // Start button
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: const Color.fromARGB(
                                  255,
                                  255,
                                  161,
                                  30,
                                ),
                                elevation: 3,

                                padding: const EdgeInsets.symmetric(
                                  vertical: 15,
                                ),
                                textStyle: GoogleFonts.montserrat(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                              onPressed: () {
                                setState(() {
                                  _nameError = _name.text.isEmpty;
                                  _budgetError =
                                      _budget.text.isEmpty ||
                                      double.tryParse(_budget.text) == null;
                                });

                                if (!_nameError && !_budgetError) {
                                  final String sessionId = DateTime.now()
                                      .millisecondsSinceEpoch
                                      .toString();
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      // Builder for the nextpage class's constructor.
                                      builder: (context) => Wrapper(
                                        sessionId: sessionId,
                                        name: _name.text,
                                        budget: _budget.text,
                                      ),
                                    ),
                                  );
                                }
                              },
                              child: const Text("Start"),
                            ),
                          ),
                          const SizedBox(height: 30),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
