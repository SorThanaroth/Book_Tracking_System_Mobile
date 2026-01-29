import 'package:flutter/material.dart';
import '../scanner/main.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leadingWidth: 50,
        leading: Center(
          child: Image.asset('assets/images/dashboard_icon.png', width: 20, height: 20),
        ),
        actions: [
          Image.asset('assets/images/search_icon.png', width: 20, height: 20),
          const SizedBox(width: 20),
          Center(
            child: Badge(
              label: const Text('3'),
              child: Image.asset('assets/images/notification_icon.png', width: 22, height: 22),
            ),
          ),
          const SizedBox(width: 25),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            _buildMainBanner(),
            const SizedBox(height: 35),
            Row(
              children: [
                Expanded(
                  child: _buildActionCard(
                    "Reading",
                    "assets/images/reading.png",
                    const Color(0xFF6AB7FB),
                        () { /* Navigate to Reading */ },
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: _buildActionCard(
                    "Return",
                    "assets/images/return.png",
                    const Color(0xFF6AB7FB),
                        () { /* Navigate to Return */ },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF6AB7FB),
        onPressed: () => _openScanner(context),
        child: const Icon(Icons.qr_code_scanner, color: Colors.white, size: 30),
      ),
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              IconButton(icon: const Icon(Icons.home_outlined), onPressed: () {}),
              const SizedBox(width: 40), // Space for the floating button
              IconButton(icon: const Icon(Icons.person_outline), onPressed: () {}),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainBanner() {
    return Container(
      width: double.infinity,
      height: 200,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        image: const DecorationImage(
          image: AssetImage('assets/images/dashboard.png'),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(25),
          gradient: LinearGradient(
            colors: [Colors.black.withOpacity(0.5), Colors.transparent],
            begin: Alignment.centerLeft,
          ),
        ),
        padding: const EdgeInsets.all(25.0),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Hello Naroth", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500)),
            Text("Welcome to", style: TextStyle(color: Colors.white70, fontSize: 14)),
            SizedBox(height: 8),
            Text("LIBRARY TRACKING\nSYSTEM",
                style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, height: 1.2)),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(String title, String imagePath, Color color, VoidCallback onTap) {
    return InkWell( // Added InkWell for tap feedback
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(imagePath, height: 60),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Future<void> _openScanner(BuildContext context) async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => const ScannerScreen(),
      ),
    );

    if (result != null) {
      debugPrint("Scanned Code: $result");

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Scanned: $result"),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }
}