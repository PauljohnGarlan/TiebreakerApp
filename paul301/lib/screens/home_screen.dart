import 'package:flutter/material.dart';
import '../models/decision_option.dart';
import '../services/ai_services.dart';
import 'result_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _aiController = TextEditingController();
  final AIService _aiService = AIService();
  String _aiResponse = "";
  bool _isTyping = false;

  void _handleAskAI() async {
    if (_aiController.text.isEmpty) return;

    setState(() {
      _isTyping = true;
      _aiResponse = "Nag-iisip ang AI...";
    });

    final response = await _aiService.askAI(_aiController.text);

    setState(() {
      _aiResponse = response;
      _isTyping = false;
    });
    _aiController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tiebreaker Pro", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text("ANO ANG GUSTO MONG I-RANDOM?",
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey)),
            const SizedBox(height: 20),

            // 1. SPORTS (Basketball vs Volleyball)
            _buildCategoryButton(
              context,
              title: "SPORTS",
              color: Colors.orange,
              icon: Icons.sports_basketball,
              options: [
                DecisionOption(
                  id: 's1', title: 'Basketball',
                  pros: ['Good cardio', 'Teamwork'],
                  cons: ['Physical fatigue'],
                ),
                DecisionOption(
                  id: 's2', title: 'Volleyball', // Ito ang papalit sa "???"
                  pros: ['Better reflexes', 'Agility'],
                  cons: ['Arm soreness'],
                ),
              ],
            ),

            // 2. PC UPGRADE (SSD vs HDD)
            _buildCategoryButton(
              context,
              title: "PC UPGRADE",
              color: Colors.purple,
              icon: Icons.memory,
              options: [
                DecisionOption(
                  id: 'p1', title: 'SSD',
                  pros: ['Fast boot', 'Reliable'],
                  cons: ['More expensive'],
                ),
                DecisionOption(
                  id: 'p2', title: 'HDD', // Ito ang papalit sa "???"
                  pros: ['Cheap storage', 'High capacity'],
                  cons: ['Very slow'],
                ),
              ],
            ),

            // 3. GAMING (PC Games vs Mobile Games)
            _buildCategoryButton(
              context,
              title: "GAMING",
              color: Colors.blue,
              icon: Icons.videogame_asset,
              options: [
                DecisionOption(
                  id: 'g1', title: 'PC Games',
                  pros: ['High-end graphics', 'Immersive'],
                  cons: ['Expensive setup'],
                ),
                DecisionOption(
                  id: 'g2', title: 'Mobile Games', // Ito ang papalit sa "???"
                  pros: ['Portable', 'Play anywhere'],
                  cons: ['Small screen'],
                ),
              ],
            ),

            const Divider(height: 40),

            // --- AI ASK SECTION ---
            const Text("MAY TANONG KA BA SA AI?",
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
            const SizedBox(height: 10),
            TextField(
              controller: _aiController,
              decoration: InputDecoration(
                hintText: "Hal: Ano ang mas maganda para sa gawin?",
                suffixIcon: IconButton(
                  icon: const Icon(Icons.send, color: Colors.blue),
                  onPressed: _handleAskAI,
                ),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                filled: true,
                fillColor: Colors.blue.withOpacity(0.05),
              ),
            ),

            if (_aiResponse.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(top: 15),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.blue.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("AI Response:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                    const SizedBox(height: 5),
                    _isTyping ? const LinearProgressIndicator() : Text(_aiResponse),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryButton(BuildContext context, {
    required String title, required Color color, required IconData icon, required List<DecisionOption> options,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: color,
          side: BorderSide(color: color, width: 2),
          padding: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
        onPressed: () {
          // Ipasa ang listahan na may 2 options
          Navigator.push(context, MaterialPageRoute(builder: (context) => ResultScreen(options: options)));
        },
        child: Row(
          children: [
            Icon(icon),
            const SizedBox(width: 20),
            Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold))),
            const Icon(Icons.casino_outlined, size: 20),
          ],
        ),
      ),
    );
  }
}