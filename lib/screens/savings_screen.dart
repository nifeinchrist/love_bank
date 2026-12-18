import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SavingsScreen extends StatefulWidget {
  const SavingsScreen({super.key});

  @override
  State<SavingsScreen> createState() => _SavingsScreenState();
}

class _SavingsScreenState extends State<SavingsScreen> {
  final supabase = Supabase.instance.client;

  final goalController = TextEditingController();
  final amountController = TextEditingController();

  bool isLoading = false;

  late final Stream<List<Map<String, dynamic>>> goalsStream;

  @override
  void initState() {
    super.initState();

    final user = supabase.auth.currentUser;

    if (user != null) {
      goalsStream = supabase
          .from('savings_goals')
          .stream(primaryKey: ['id'])
          .eq('user_id', user.id)
          .order('created_at');
    } else {
      goalsStream = const Stream.empty();
    }
  }

  @override
  void dispose() {
    goalController.dispose();
    amountController.dispose();
    super.dispose();
  }

  Future<void> createGoal() async {
    final name = goalController.text.trim();
    final amount = double.tryParse(amountController.text.trim());

    if (name.length < 2 || amount == null || amount <= 0) {
      showMessage('Enter a valid goal and target amount.');
      return;
    }

    setState(() => isLoading = true);

    try {
      await supabase.rpc(
        'create_savings_goal',
        params: {'p_goal_name': name, 'p_target_amount': amount},
      );

      if (!mounted) return;

      goalController.clear();
      amountController.clear();

      showMessage('Savings goal created successfully!');
    } on PostgrestException catch (error) {
      showMessage(error.message);
    } catch (error) {
      showMessage('Unable to create savings goal.');
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _fundGoal(Map<String, dynamic> goal) async {
    final fundController = TextEditingController();
    final goalName = goal['goal_name']?.toString() ?? 'Savings Goal';
    final goalId = goal['id']?.toString();
    if (goalId == null) return;

    final amount = await showDialog<double>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Fund "$goalName"'),
        content: TextField(
          controller: fundController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Amount to move from wallet (NGN)',
            prefixText: '₦ ',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final parsed = double.tryParse(fundController.text.trim());
              if (parsed == null || parsed <= 0) {
                showMessage('Enter a valid amount.');
                return;
              }
              Navigator.pop(dialogContext, parsed);
            },
            child: const Text('Fund Goal'),
          ),
        ],
      ),
    );

    if (amount == null || !mounted) return;

    setState(() => isLoading = true);
    try {
      await supabase.rpc(
        'fund_savings_goal',
        params: {'p_goal_id': goalId, 'p_amount': amount},
      );
      if (!mounted) return;
      showMessage('Added ₦${amount.toStringAsFixed(2)} to $goalName!');
    } on PostgrestException catch (error) {
      if (!mounted) return;
      showMessage(error.message);
    } catch (_) {
      if (!mounted) return;
      showMessage('Unable to fund savings goal.');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Savings'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Save towards your dreams.',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: goalController,
              decoration: const InputDecoration(
                labelText: 'Savings Goal Name',
                prefixIcon: Icon(Icons.flag_outlined),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Target Amount (NGN)',
                prefixText: '₦ ',
                prefixIcon: Icon(Icons.savings_outlined),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: isLoading ? null : createGoal,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7952B3),
                  foregroundColor: Colors.white,
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Create Savings Goal'),
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              'Your Savings Goals',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 15),

            StreamBuilder<List<Map<String, dynamic>>>(
              stream: goalsStream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Text('Unable to load savings goals.');
                }

                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final goals = snapshot.data ?? [];

                if (goals.isEmpty) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(25),
                      child: Center(
                        child: Text('You have no savings goals yet.'),
                      ),
                    ),
                  );
                }

                return Column(
                  children: goals.map((goal) {
                    final target =
                        (goal['target_amount'] as num?)?.toDouble() ?? 0.0;

                    final saved =
                        (goal['saved_amount'] as num?)?.toDouble() ?? 0.0;

                    final progress = target > 0
                        ? (saved / target).clamp(0.0, 1.0)
                        : 0.0;

                    final goalName =
                        goal['goal_name']?.toString() ?? 'Savings Goal';

                    return Card(
                      margin: const EdgeInsets.only(bottom: 15),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    goalName,
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: isLoading
                                      ? null
                                      : () => _fundGoal(goal),
                                  icon: const Icon(Icons.add_circle_outline),
                                  label: const Text('Fund'),
                                ),
                              ],
                            ),

                            const SizedBox(height: 12),

                            LinearProgressIndicator(
                              value: progress,
                              minHeight: 9,
                              color: const Color(0xFF7952B3),
                            ),

                            const SizedBox(height: 12),

                            Text(
                              '₦${saved.toStringAsFixed(2)} saved '
                              'of ₦${target.toStringAsFixed(2)}',
                            ),

                            const SizedBox(height: 5),

                            Text(
                              '${(progress * 100).toStringAsFixed(1)}% completed',
                              style: const TextStyle(
                                color: Color(0xFF7952B3),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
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
