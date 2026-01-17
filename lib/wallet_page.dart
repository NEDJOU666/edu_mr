
import 'package:flutter/material.dart';
import 'supabase_api_service.dart';
import 'user_state.dart';

class WalletPage extends StatefulWidget {
  const WalletPage({super.key});

  @override
  State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage> {
  double? balance;
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _fetchBalance();
  }

  Future<void> _fetchBalance() async {
    setState(() { loading = true; error = null; });
    try {
      final api = SupabaseApiService();
      // Use UserState for user id
      final userId = UserState.email.isNotEmpty ? UserState.email : UserState.name;
      final result = await api.getWallet(userId);
      setState(() {
        balance = result?['balance']?.toDouble() ?? 0.0;
        loading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Earnings & Wallet"), 
        backgroundColor: const Color(0xFF6A1B9A),
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: loading
            ? const CircularProgressIndicator()
            : error != null
                ? Text(error!, style: const TextStyle(color: Colors.red))
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.account_balance_wallet, size: 80, color: Colors.purple),
                      const SizedBox(height: 20),
                      Text("Total Balance: \$${balance?.toStringAsFixed(2) ?? '0.00'}", 
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    ],
                  ),
      ),
    );
  }
}