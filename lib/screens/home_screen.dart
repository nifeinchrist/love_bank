import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const Color purple = Color(0xFF7952B3);
  static const Color background = Color(0xFFF8F7FC);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,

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

                      Text(
                        'Love Bank ❤️',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  CircleAvatar(
                    backgroundColor: purple.withValues(alpha: 0.12),
                    child: const Icon(Icons.person, color: purple),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // BALANCE CARD
              Container(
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
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      '₦ 250,000.00',
                      style: TextStyle(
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

                  Text(
                    'See all',
                    style: TextStyle(
                      color: purple,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              const TransactionTile(
                icon: Icons.arrow_downward,
                title: 'Money Received',
                date: 'Today, 10:30 AM',
                amount: '+ ₦50,000',
                isIncome: true,
              ),

              const TransactionTile(
                icon: Icons.shopping_bag,
                title: 'Shopping',
                date: 'Yesterday, 2:15 PM',
                amount: '- ₦15,000',
                isIncome: false,
              ),

              const TransactionTile(
                icon: Icons.send,
                title: 'Bank Transfer',
                date: 'Yesterday, 11:00 AM',
                amount: '- ₦10,000',
                isIncome: false,
              ),
            ],
          ),
        ),
      ),

      // BOTTOM NAVIGATION
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        selectedItemColor: purple,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,

        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),

          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet),
            label: 'Wallet',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.swap_horiz),
            label: 'Payments',
          ),

          BottomNavigationBarItem(icon: Icon(Icons.savings), label: 'Savings'),

          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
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
