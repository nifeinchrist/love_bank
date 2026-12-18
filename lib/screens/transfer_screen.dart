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
  final recipientEmailController = TextEditingController();
  final noteController = TextEditingController();
  final amountController = TextEditingController();

  bool isLoading = false;
  bool isP2P = true;

  @override
  void dispose() {
    nameController.dispose();
    bankController.dispose();
    accountController.dispose();
    recipientEmailController.dispose();
    noteController.dispose();
    amountController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> transfer() async {
    final amount = double.tryParse(amountController.text.trim());
    if (amount == null || amount <= 0) {
      showMessage('Please enter a valid amount.');
      return;
    }
    if (amount > 1000000) {
      showMessage('Maximum transfer is ₦1,000,000.');
      return;
    }

    if (isP2P) {
      await _transferP2P(amount);
    } else {
      await _transferDemoBank(amount);
    }
  }

  Future<void> _transferP2P(double amount) async {
    final recipientEmail = recipientEmailController.text.trim().toLowerCase();
    final note = noteController.text.trim();

    if (recipientEmail.isEmpty || !recipientEmail.contains('@')) {
      showMessage('Enter a valid Love Bank recipient email.');
      return;
    }

    final currentEmail =
        Supabase.instance.client.auth.currentUser?.email?.toLowerCase();
    if (recipientEmail == currentEmail) {
      showMessage('You cannot transfer to your own account.');
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Love Bank P2P Transfer'),
        content: Text(
          'Recipient: $recipientEmail\n'
          'Amount: ₦${amount.toStringAsFixed(2)}\n'
          '${note.isNotEmpty ? 'Note: $note\n' : ''}\n'
          'Both wallets update in real time.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Send Now'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => isLoading = true);
    try {
      await Supabase.instance.client.rpc(
        'transfer_p2p',
        params: {
          'p_recipient_email': recipientEmail,
          'p_amount': amount,
          'p_note': note,
        },
      );

      if (!mounted) return;
      showMessage('Sent ₦${amount.toStringAsFixed(2)} to $recipientEmail!');
      recipientEmailController.clear();
      noteController.clear();
      amountController.clear();
    } on PostgrestException catch (error) {
      showMessage(error.message);
    } catch (_) {
      showMessage('P2P transfer failed. Please try again.');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _transferDemoBank(double amount) async {
    final name = nameController.text.trim();
    final bank = bankController.text.trim();
    final account = accountController.text.trim();

    if (name.isEmpty || bank.isEmpty || account.isEmpty) {
      showMessage('Please complete all fields correctly.');
      return;
    }

    if (!RegExp(r'^\d{10}$').hasMatch(account)) {
      showMessage('Enter a valid 10-digit account number.');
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

            Text(
              isP2P ? 'Instant Love Bank Transfer' : 'Make a Demo Bank Transfer',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            Text(
              isP2P
                  ? 'Send funds to another Love Bank user in real time.'
                  : 'Practice external bank transfers using your demo wallet.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 20),

            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('Love Bank P2P')),
                ButtonSegment(value: false, label: Text('External (Demo)')),
              ],
              selected: {isP2P},
              onSelectionChanged: (selection) {
                setState(() => isP2P = selection.first);
              },
            ),

            const SizedBox(height: 24),

            if (isP2P) ...[
              TextField(
                controller: recipientEmailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Recipient Love Bank Email',
                  prefixIcon: Icon(Icons.alternate_email),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: noteController,
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  prefixIcon: Icon(Icons.note_alt_outlined),
                  border: OutlineInputBorder(),
                ),
              ),
            ] else ...[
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
            ],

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
                    : Text(
                        isP2P ? 'Send Instantly' : 'Continue',
                        style: const TextStyle(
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
