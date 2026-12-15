import 'package:flutter/material.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  static const Color purple = Color(0xFF7952B3);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Wallet',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Balance card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF7952B3), Color(0xFFAC83E8)],
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Available Balance',
                    style: TextStyle(color: Colors.white70),
                  ),
                  SizedBox(height: 12),
                  Text(
                    '₦250,000.00',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 20),
                  Text(
                    'LOVE BANK WALLET',
                    style: TextStyle(color: Colors.white70, letterSpacing: 2),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              'Wallet Actions',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 18),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                walletAction(Icons.add, 'Add Money'),
                walletAction(Icons.send, 'Transfer'),
                walletAction(Icons.download, 'Withdraw'),
              ],
            ),

            const SizedBox(height: 35),

            const Text(
              'Recent Transactions',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 15),

            transactionTile(
              Icons.arrow_downward,
              'Money Received',
              '+₦20,000',
              Colors.green,
            ),

            transactionTile(
              Icons.shopping_bag_outlined,
              'Payment',
              '-₦5,000',
              Colors.red,
            ),

            transactionTile(
              Icons.arrow_downward,
              'Money Received',
              '+₦10,000',
              Colors.green,
            ),
          ],
        ),
      ),
    );
  }

  Widget walletAction(IconData icon, String title) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: purple.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, color: purple, size: 25),
        ),
        const SizedBox(height: 8),
        Text(title, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget transactionTile(
    IconData icon,
    String title,
    String amount,
    Color amountColor,
  ) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: purple.withValues(alpha: 0.12),
        child: Icon(icon, color: purple),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: Text(
        amount,
        style: TextStyle(color: amountColor, fontWeight: FontWeight.bold),
      ),
    );
  }
}
