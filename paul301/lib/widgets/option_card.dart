import 'package:flutter/material.dart';
import '../models/decision_option.dart';

class OptionCard extends StatelessWidget {
  final DecisionOption option;
  final VoidCallback onDelete;
  final Function(bool) onAddDetail;
  final String title;
  final List<String> pros;
  final List<String>? cons;

  const OptionCard({
    super.key,
    required this.option,
    required this.onDelete,
    required this.onAddDetail,
    required this.title,
    required this.pros,
    this.cons,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(option.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: onDelete),
              ],
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStat("Pros", option.pros.length, Colors.green),
                _buildStat("Score", option.totalScore, Colors.blue),
                _buildStat("Cons", option.cons.length, Colors.red),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => onAddDetail(true),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade50),
                    child: const Text("+ PRO", style: TextStyle(color: Colors.green)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => onAddDetail(false),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade50),
                    child: const Text("+ CON", style: TextStyle(color: Colors.red)),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildStat(String label, int val, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        Text("$val", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }
}