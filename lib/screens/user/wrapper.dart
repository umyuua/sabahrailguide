import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'explore_page.dart';
import 'myplan_page.dart';
import 'profile.dart';

class Wrapper extends StatefulWidget {
  const Wrapper({
    super.key,
    required this.sessionId,
    required this.name,
    required this.budget,
  });
  final String sessionId;
  final String name;
  final String budget;

  @override
  State<Wrapper> createState() => _WrapperState();
}

class _WrapperState extends State<Wrapper> {
  int _currentIndex = 0;
  late double remainingBudget;

  @override
  void initState() {
    super.initState();
    remainingBudget = double.parse(widget.budget);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      ExplorePage(
        sessionId: widget.sessionId,
        name: widget.name,
        remainingBudget: remainingBudget,
        onBudgetChanged: (newBudget) {
          setState(() {
            remainingBudget = newBudget;
          });
        },
      ),
      MyPlanPage(
        sessionId: widget.sessionId,
        remainingBudget: remainingBudget,
        onBudgetChanged: (newBudget) {
          setState(() => remainingBudget = newBudget);
        },
      ),
      ProfilePage(
        sessionId: widget.sessionId,
        name: widget.name,
        budget: double.parse(widget.budget),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: _currentIndex == 0,
        leading: _currentIndex == 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        title: Text(
          _getAppBarTitle(_currentIndex),
          style: GoogleFonts.montserrat(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 255, 161, 30),
      ),
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.bookmark), label: 'My Plan'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  String _getAppBarTitle(int index) {
    switch (index) {
      case 0:
        return 'For You';
      case 1:
        return 'My Plan';
      case 2:
        return 'Profile';
      default:
        return '';
    }
  }
}
