import 'package:flutter/material.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.orange.shade100,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: const Row(
        children: [
          Icon(Icons.wifi_off, size: 18),
          SizedBox(width: 8),
          Expanded(
            child: Text('Offline режим: показано кешовані дані'),
          ),
        ],
      ),
    );
  }
}