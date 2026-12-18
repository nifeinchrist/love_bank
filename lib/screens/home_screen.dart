import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int>? onSelectTab;

  const HomeScreen({super.key, this.onSelectTab});

  static const Color purple = Color(0xFF7952B3);
  static const Color background = Color(0xFFF8F7FC);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final supabase = Supabase.instance.client;

  late final Stream<List<Map<String, dynamic>>> _walletStream;
  late final Stream<List<Map<String, dynamic>>> _transactionsStream;
  late final Stream<List<Map<String, dynamic>>> _profileStream;

  @override
  void initState() {
    super.initState();
    final user = supabase.auth.currentUser;
    if (user != null) {
      _walletStream = supabase
          .from('wallets')
          .stream(primaryKey: ['id'])
          .eq('user_id', user.id);
      _transactionsStream = supabase
          .from('transactions')
          .stream(primaryKey: ['id'])
          .eq('user_id', user.id)
          .order('created_at', ascending: false);
      _profileStream = supabase
          .from('profiles')
          .stream(primaryKey: ['id'])
          .eq('id', user.id);
    } else {
      _walletStream = const Stream.empty();
      _transactionsStream = const Stream.empty();
      _profileStream = const Stream.empty();
    }
  }

  Future<void> _showBalanceSheet({required bool isCredit}) async {
    final amountController = TextEditingController();
    final noteController = TextEditingController();
    bool submitting = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            Future<void> submit() async {
              final amount = double.tryParse(amountController.text.trim());
              if (amount == null || amount <= 0 || amount > 1000000) {
                ScaffoldMessenger.of(this.context).showSnackBar(
                  const SnackBar(
                    content: Text('Enter an amount between ₦1 and ₦1,000,000.'),
                  ),
                );
                return;
              }

              setModalState(() => submitting = true);
              try {
                final note = noteController.text.trim();
                final description = note.isNotEmpty
                    ? note
                    : (isCredit
                          ? 'Wallet top-up (Demo)'
                          : 'Wallet withdrawal (Demo)');

                await supabase.rpc(
                  'record_demo_transaction',
                  params: {
                    'p_amount': amount,
                    'p_description': description,
                    'p_type': isCredit ? 'demo_credit' : 'demo_debit',
                  },
                );

                if (!mounted || !sheetContext.mounted) return;
                Navigator.of(sheetContext).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isCredit
                          ? 'Added ₦${amount.toStringAsFixed(2)} to wallet!'
                          : 'Withdrew ₦${amount.toStringAsFixed(2)} from wallet!',
                    ),
                  ),
                );
              } on PostgrestException catch (error) {
                if (mounted) {
                  ScaffoldMessenger.of(
                    this.context,
                  ).showSnackBar(SnackBar(content: Text(error.message)));
                }
              } catch (_) {
                if (mounted) {
                  ScaffoldMessenger.of(this.context).showSnackBar(
                    const SnackBar(
                      content: Text('Action failed. Please try again.'),
                    ),
                  );
                }
              } finally {
                if (sheetContext.mounted) {
                  setModalState(() => submitting = false);
                }
              }
            }

            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    isCredit
                        ? 'Add Money (Demo Top-Up)'
                        : 'Withdraw Funds (Demo)',
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [1000, 5000, 10000].map((preset) {
                      return ActionChip(
                        label: Text('₦$preset'),
                        onPressed: submitting
                            ? null
                            : () => amountController.text = preset.toString(),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Amount (NGN)',
                      prefixText: '₦ ',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: noteController,
                    decoration: InputDecoration(
                      labelText: 'Note (optional)',
                      hintText: isCredit
                          ? 'e.g. Salary top-up'
                          : 'e.g. Cash out',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: submitting ? null : submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: HomeScreen.purple,
                        foregroundColor: Colors.white,
                      ),
                      child: submitting
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(isCredit ? 'Add Money' : 'Withdraw'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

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
                  StreamBuilder<List<Map<String, dynamic>>>(
                    stream: _profileStream,
                    builder: (context, snapshot) {
                      final profile = snapshot.data?.isNotEmpty == true
                          ? snapshot.data!.first
                          : null;
                      final displayName =
                          profile?['full_name']?.toString().trim().isNotEmpty ==
                              true
                          ? profile!['full_name'].toString()
                          : (user?.userMetadata?['full_name']?.toString() ??
                                'Welcome');

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hello, $displayName 👋',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Live wallet & activity',
                            style: TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                        ],
                      );
                    },
                  ),

                  InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () => widget.onSelectTab?.call(4),
                    child: CircleAvatar(
                      backgroundColor: HomeScreen.purple.withValues(
                        alpha: 0.12,
                      ),
                      child: const Icon(Icons.person, color: HomeScreen.purple),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              // BALANCE CARD
              if (user == null)
                const Text('Please log in to view your balance.')
              else
                StreamBuilder<List<Map<String, dynamic>>>(
                  stream: _walletStream,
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
                children: [
                  ActionButton(
                    icon: Icons.add,
                    label: 'Add Money',
                    onTap: () => _showBalanceSheet(isCredit: true),
                  ),

                  ActionButton(
                    icon: Icons.send,
                    label: 'Transfer',
                    onTap: () => widget.onSelectTab?.call(2),
                  ),

                  ActionButton(
                    icon: Icons.account_balance,
                    label: 'Withdraw',
                    onTap: () => _showBalanceSheet(isCredit: false),
                  ),

                  ActionButton(
                    icon: Icons.savings_outlined,
                    label: 'Savings',
                    onTap: () => widget.onSelectTab?.call(3),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // TRANSACTIONS
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Recent Transactions',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                  ),
                  TextButton(
                    onPressed: () => widget.onSelectTab?.call(1),
                    child: const Text('See all'),
                  ),
                ],
              ),

              const SizedBox(height: 15),
              if (user == null)
                const Text('Please log in to view transactions.')
              else
                StreamBuilder<List<Map<String, dynamic>>>(
                  stream: _transactionsStream,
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
                        final type =
                            transaction['transaction_type']?.toString() ?? '';
                        final isIncome =
                            type.endsWith('_credit') ||
                            type == 'credit' ||
                            type == 'savings_withdrawal';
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
  final VoidCallback? onTap;

  const ActionButton({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Column(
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
      ),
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
