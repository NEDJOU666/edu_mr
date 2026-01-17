import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'app_routes.dart';
import 'user_provider.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final userRole = Provider.of<UserProvider>(context).role;
    if (userRole != "Student") {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (userRole == "Company") {
          Navigator.pushReplacementNamed(context, AppRoutes.companyDashboard);
        } else if (userRole == "Teacher") {
          Navigator.pushReplacementNamed(context, AppRoutes.teacherDashboard);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF4A148C),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Dashboard', style: TextStyle(color: Colors.white)),
      ),
      backgroundColor: const Color(0xFF9C27B0),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF4A148C), Color(0xFF9C27B0)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 60),
                const Icon(Icons.psychology, size: 60, color: Colors.white),
                const Text(
                  "EDU-MR",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 30),
                Container(
                  width: double.infinity,
                  constraints: BoxConstraints(
                    minHeight: MediaQuery.of(context).size.height * 0.8,
                  ),
                  padding: const EdgeInsets.all(25),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(45),
                      topRight: Radius.circular(45),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 20),
                      _buildActiveProject(context),
                      const SizedBox(height: 30),
                      const Text(
                        "Management Hub",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 15),
                      _buildGrid(context),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        CircleAvatar(
          backgroundColor: Colors.purple[50],
          child: const Icon(Icons.person, color: Colors.purple),
        ),
        const SizedBox(width: 15),
        Consumer<UserProvider>(
          builder: (context, userProvider, _) => Text(
            "Hello, ${userProvider.name}",
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Widget _buildActiveProject(BuildContext context) {
    // TODO: Fetch and display real active project from Supabase
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.purple[50],
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        children: [
          Icon(Icons.rocket_launch, color: Colors.purple),
          SizedBox(width: 15),
          Expanded(
            child: Text(
              "No active project.",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Icon(Icons.arrow_forward_ios, size: 14),
        ],
      ),
    );
  }

  Widget _buildGrid(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 15,
      mainAxisSpacing: 15,
      children: [
        _hubTile(context, Icons.work, "Marketplace", AppRoutes.marketplace),
        _hubTile(context, Icons.assignment, "Take Exam", AppRoutes.exam),
        _hubTile(
            context, Icons.account_balance_wallet, "Wallet", AppRoutes.wallet),
        _hubTile(context, Icons.chat, "Messages", AppRoutes.chat),
      ],
    );
  }

  Widget _hubTile(
      BuildContext context, IconData icon, String label, String route) {
    return InkWell(
      onTap: () async {
        try {
          Navigator.pushNamed(context, route);
        } catch (e) {
          Fluttertoast.showToast(
            msg: 'Navigation error: ${e.toString()}',
            backgroundColor: Colors.red,
          );
        }
      },
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade200),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.purple),
            const SizedBox(height: 10),
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}