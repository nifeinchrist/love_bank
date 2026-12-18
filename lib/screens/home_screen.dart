import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const Color purple = Color(0xFF7952B3);
  static const Color background = Color(0xFFF8F7FC);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final supabase = Supabase.instance.client;

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;

    return Scaffold(
      backgroundColor: HomeScreen.background,

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Hello, Welcome 👋',
                        style: TextStyle(color: Colors.grey, fontSize: 14),
                      ),

                      SizedBox(height: 5),
                    ],
                  ),

                  CircleAvatar(
                    backgroundColor: HomeScreen.purple.withValues(alpha: 0.12),
                    child: const Icon(Icons.person, color: HomeScreen.purple),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // BALANCE CARD
              if (user == null)
                const Text('Please log in to view your balance.')
              else
                StreamBuilder<List<Map<String, dynamic>>>(
                  stream: supabase
                      .from('wallets')
                      .stream(primaryKey: ['id'])
                      .eq('user_id', user.id),
                  builder: (context, snapshot) {
                    final wallet = snapshot.data?.isNotEmpty == true
                        ? snapshot.data!.first
                        : null;
                    final balance =
                        (wallet?['demo_balance'] as num?)?.toDouble() ?? 0;

                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF7952B3), Color(0xFFAD83D9)],
                        ),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Available Balance (Demo)',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '₦ ${balance.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 25),
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'LOVE BANK WALLET',
                                style: TextStyle(
                                  color: Colors.white70,
                                  letterSpacing: 2,
                                  fontSize: 11,
                                ),
                              ),
                              Icon(Icons.favorite, color: Colors.white),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),

              const SizedBox(height: 30),

              // QUICK ACTIONS
              const Text(
                'Quick Actions',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 18),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  ActionButton(icon: Icons.add, label: 'Add Money'),

                  ActionButton(icon: Icons.send, label: 'Transfer'),

                  ActionButton(icon: Icons.account_balance, label: 'Withdraw'),

                  ActionButton(icon: Icons.more_horiz, label: 'More'),
                ],
              ),

              const SizedBox(height: 30),

              // TRANSACTIONS
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text(
                    'Recent Transactions',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                  ),
                ],
              ),

              const SizedBox(height: 15),
              if (user == null)
                const Text('Please log in to view transactions.')
              else
                StreamBuilder<List<Map<String, dynamic>>>(
                  stream: supabase
                      .from('transactions')
                      .stream(primaryKey: ['id'])
                      .eq('user_id', user.id)
                      .order('created_at', ascending: false),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Text(
                        'Unable to load transactions.',
                        style: TextStyle(color: Colors.red),
                      );
                    }

                    final transactions = snapshot.data ?? [];
                    if (transactions.isEmpty) {
                      return const Text(
                        'No transactions yet.',
                        style: TextStyle(color: Colors.grey),
                      );
                    }

                    return Column(
                      children: transactions.take(5).map((transaction) {
                        final amount =
                            (transaction['amount'] as num?)?.toDouble() ?? 0;
                        final isIncome =
                            transaction['transaction_type'] == 'demo_credit';
                        final description =
                            transaction['description']?.toString() ??
                            'Transaction';
                        final date = DateTime.tryParse(
                          transaction['created_at']?.toString() ?? '',
                        );

                        return TransactionTile(
                          icon: isIncome
                              ? Icons.arrow_downward
                              : Icons.arrow_upward,
                          title: description,
                          date: date == null
                              ? 'Recently'
                              : date.toLocal().toString().substring(0, 16),
                          amount:
                              '${isIncome ? '+' : '-'} ₦${amount.toStringAsFixed(2)}',
                          isIncome: isIncome,
                        );
                      }).toList(),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// QUICK ACTION WIDGET
class ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;

  const ActionButton({super.key, required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),

          decoration: BoxDecoration(
            color: const Color(0xFFEDE5F8),
            borderRadius: BorderRadius.circular(18),
          ),

          child: Icon(icon, color: HomeScreen.purple, size: 25),
        ),

        const SizedBox(height: 8),

        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}

// TRANSACTION WIDGET
class TransactionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String date;
  final String amount;
  final bool isIncome;

  const TransactionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.date,
    required this.amount,
    required this.isIncome,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,

      leading: CircleAvatar(
        backgroundColor: const Color(0xFFEDE5F8),
        child: Icon(icon, color: HomeScreen.purple),
      ),

      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),

      subtitle: Text(date),

      trailing: Text(
        amount,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: isIncome ? Colors.green : Colors.red,
        ),
      ),
    );
  }
}
