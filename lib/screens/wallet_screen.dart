import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  final supabase = Supabase.instance.client;

  late final Stream<List<Map<String, dynamic>>> _walletStream;
  late final Stream<List<Map<String, dynamic>>> _transactionStream;

  @override
  void initState() {
    super.initState();
    final user = supabase.auth.currentUser;
    if (user != null) {
      _walletStream = supabase
          .from('wallets')
          .stream(primaryKey: ['id'])
          .eq('user_id', user.id);

      _transactionStream = supabase
          .from('transactions')
          .stream(primaryKey: ['id'])
          .eq('user_id', user.id)
          .order('created_at', ascending: false);
    } else {
      _walletStream = const Stream.empty();
      _transactionStream = const Stream.empty();
    }
  }

  String _formatDate(dynamic raw) {
    final date = DateTime.tryParse(raw?.toString() ?? '');
    if (date == null) return 'Recently';
    final local = date.toLocal().toString();
    return local.length >= 16 ? local.substring(0, 16) : local;
  }

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Please log in to view your wallet.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('My Wallet'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Available Balance',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),

            const SizedBox(height: 12),

            StreamBuilder<List<Map<String, dynamic>>>(
              stream: _walletStream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Text(
                    'Unable to load wallet.',
                    style: TextStyle(color: Colors.red),
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final wallets = snapshot.data ?? [];

                if (wallets.isEmpty) {
                  return const Text('Your wallet is not available yet.');
                }

                final balance =
                    (wallets.first['demo_balance'] as num?)?.toDouble() ?? 0.0;

                final currency =
                    wallets.first['currency']?.toString() ?? 'NGN';

                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF7952B3), Color(0xFF4A267F)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$currency DEMO BALANCE',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),

                      const SizedBox(height: 15),

                      Text(
                        '₦${balance.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 15),

                      const Text(
                        'Love Bank Demo Wallet',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 30),

            const Text(
              'Recent Transactions',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 15),

            StreamBuilder<List<Map<String, dynamic>>>(
              stream: _transactionStream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Text(
                    'Unable to load transactions.',
                    style: TextStyle(color: Colors.red),
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final transactions = snapshot.data ?? [];

                if (transactions.isEmpty) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(25),
                      child: Center(
                        child: Text(
                          'No transactions yet.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ),
                  );
                }

                return Column(
                  children: transactions.map((transaction) {
                    final amount =
                        (transaction['amount'] as num?)?.toDouble() ?? 0.0;

                    final type =
                        transaction['transaction_type']?.toString() ??
                        'Transaction';

                    final isIncome = type.endsWith('_credit') ||
                        type == 'credit' ||
                        type == 'savings_withdrawal';

                    final description =
                        transaction['description']?.toString() ?? '';

                    final status =
                        transaction['status']?.toString() ?? 'demo';

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: const Color(
                            0xFF7952B3,
                          ).withValues(alpha: 0.12),
                          child: Icon(
                            isIncome
                                ? Icons.arrow_downward
                                : Icons.arrow_upward,
                            color: const Color(0xFF7952B3),
                          ),
                        ),
                        title: Text(description),
                        subtitle: Text(
                          '$type • $status\n'
                          '${_formatDate(transaction['created_at'])}',
                        ),
                        isThreeLine: true,
                        trailing: Text(
                          '${isIncome ? '+' : '-'} ₦${amount.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isIncome ? Colors.green : Colors.red,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
