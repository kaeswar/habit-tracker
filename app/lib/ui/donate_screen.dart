import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class DonateScreen extends StatelessWidget {
  const DonateScreen({super.key});

  static const upiId = 'kaeswar@okicici';
  static final upiLink = Uri.parse('upi://pay?pa=$upiId&pn=kaeswar&cu=INR&tn=Habit%20Tracker');

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const DonateScreen()));

  Future<void> _pay(BuildContext context) async {
    final opened = await launchUrl(upiLink, mode: LaunchMode.externalApplication).catchError((_) => false);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No UPI app found. Copy the UPI ID and pay from any UPI app.')),
      );
    }
  }

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(const ClipboardData(text: upiId));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('UPI ID copied')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Buy me a coffee', style: theme.textTheme.headlineMedium),
          const SizedBox(height: 12),
          Text(
            'This app is free to use, with no ads.\n\n'
            'If it helps you, you can buy me a coffee. Give any amount you like, or nothing at all.',
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 24),
          Text('UPI ID', style: theme.textTheme.labelLarge),
          SelectableText(upiId,
              style: theme.textTheme.titleLarge!.copyWith(color: theme.colorScheme.primary)),
          const SizedBox(height: 24),
          FilledButton.icon(
            icon: const Icon(Icons.coffee_outlined),
            label: const Text('Pay with a UPI app'),
            onPressed: () => _pay(context),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.copy_rounded),
            label: const Text('Copy UPI ID'),
            onPressed: () => _copy(context),
          ),
          const SizedBox(height: 16),
          Text(
            'If your UPI app refuses the payment, copy the ID and pay to it directly.',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
