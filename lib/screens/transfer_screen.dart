import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key});

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  final nameController = TextEditingController();
  final bankController = TextEditingController();
  final accountController = TextEditingController();
  final amountController = TextEditingController();

  bool isLoading = false;

  @override
  void dispose() {
    nameController.dispose();
    bankController.dispose();
    accountController.dispose();
    amountController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> transfer() async {
    final name = nameController.text.trim();
    final bank = bankController.text.trim();
    final account = accountController.text.trim();
    final amount = double.tryParse(amountController.text.trim());

    if (name.isEmpty ||
        bank.isEmpty ||
        account.isEmpty ||
        amount == null ||
        amount <= 0) {
      showMessage('Please complete all fields correctly.');
      return;
    }

    if (!RegExp(r'^\d{10}$').hasMatch(account)) {
      showMessage('Enter a valid 10-digit account number.');
      return;
    }

    if (amount > 1000000) {
      showMessage('Maximum demo transfer is ₦1,000,000.');
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Demo Transfer'),
        content: Text(
          'Recipient: $name\n'
          'Bank: $bank\n'
          'Account: $account\n'
          'Amount: ₦${amount.toStringAsFixed(2)}\n\n'
          'This is a simulation. No real money will be sent.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => isLoading = true);

    try {
      final description = 'Demo transfer to $name ($bank, $account)';

      await Supabase.instance.client.rpc(
        'record_demo_transaction',
        params: {
          'p_amount': amount,
          'p_description': description,
          'p_type': 'demo_debit',
        },
      );

      if (!mounted) return;

      showMessage('Demo transaction recorded successfully!');

      nameController.clear();
      bankController.clear();
      accountController.clear();
      amountController.clear();
    } on PostgrestException catch (error) {
      showMessage(error.message);
    } catch (error) {
      showMessage('Transaction failed. Please try again.');
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transfer Money'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.send_rounded, size: 65, color: Color(0xFF7952B3)),

            const SizedBox(height: 15),

            const Text(
              'Make a Demo Transfer',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            const Text(
              'Practice sending money using your demo wallet.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 30),

            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Recipient Name',
                prefixIcon: Icon(Icons.person_outline),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 18),

            TextField(
              controller: bankController,
              decoration: const InputDecoration(
                labelText: 'Bank Name',
                prefixIcon: Icon(Icons.account_balance),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 18),

            TextField(
              controller: accountController,
              keyboardType: TextInputType.number,
              maxLength: 10,
              decoration: const InputDecoration(
                labelText: 'Account Number',
                prefixIcon: Icon(Icons.numbers),
                border: OutlineInputBorder(),
                counterText: '',
              ),
            ),

            const SizedBox(height: 18),

            TextField(
              controller: amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Amount (NGN)',
                prefixText: '₦ ',
                prefixIcon: Icon(Icons.money),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              height: 55,
              child: ElevatedButton(
                onPressed: isLoading ? null : transfer,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7952B3),
                  foregroundColor: Colors.white,
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Continue',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 15),

            const Text(
              'DEMO ONLY: No real bank transfer takes place.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
