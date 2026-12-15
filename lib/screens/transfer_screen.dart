import 'package:flutter/material.dart';

class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key});

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  final TextEditingController accountController = TextEditingController();
  final TextEditingController amountController = TextEditingController();

  final TextEditingController bankController = TextEditingController();
  final TextEditingController nameController = TextEditingController();

  static const Color purple = Color(0xFF7952B3);

  @override
  void dispose() {
    accountController.dispose();
    amountController.dispose();
    bankController.dispose();
    nameController.dispose();
    super.dispose();
  }

  void reviewTransfer() {
    if (accountController.text.trim().length != 10 ||
        amountController.text.trim().isEmpty ||
        bankController.text.trim().isEmpty ||
        nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete all fields correctly.')),
      );
      return;
    }

    final amount = double.tryParse(amountController.text.trim());

    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Enter a valid amount.')));
      return;
    }

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Review Transfer'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Recipient: ${nameController.text}'),
              Text('Bank: ${bankController.text}'),
              Text('Account: ${accountController.text}'),
              Text('Amount: ₦${amount.toStringAsFixed(2)}'),
              const SizedBox(height: 15),
              const Text(
                'Demo only: no money will be transferred.',
                style: TextStyle(color: Colors.orange),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Demo transfer completed! No money moved.'),
                  ),
                );

                accountController.clear();
                amountController.clear();
                bankController.clear();
                nameController.clear();
              },
              child: const Text('Confirm Demo'),
            ),
          ],
        );
      },
    );
  }

  Widget inputField({
    required String label,
    required String hint,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Transfer Money',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Send Money',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Enter the recipient details below.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 30),

            inputField(
              label: 'Recipient Name',
              hint: 'Enter recipient name',
              controller: nameController,
            ),

            inputField(
              label: 'Bank Name',
              hint: 'Enter bank name',
              controller: bankController,
            ),

            inputField(
              label: 'Account Number',
              hint: '10-digit account number',
              controller: accountController,
              keyboardType: TextInputType.number,
            ),

            inputField(
              label: 'Amount (₦)',
              hint: 'Enter amount',
              controller: amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: reviewTransfer,
                style: ElevatedButton.styleFrom(
                  backgroundColor: purple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Review Transfer',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
