import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/decision_option.dart';

class ResultScreen extends StatefulWidget {
  final List<DecisionOption> options;
  const ResultScreen({super.key, required this.options});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  // --- CONFIGURATION ---
  // Ginamit ko ang key na binigay mo
  final String _apiKey = "AIzaSyANfziw-fhvnE6A8-bXuIO8MYn0coC-sR0";

  String _aiVerdict = "Fetching AI insight...";
  bool _isGeneratingVerdict = true;

  // --- AI CHAT STATE PARA SA GILID (DRAWER) ---
  final TextEditingController _chatController = TextEditingController();
  List<Map<String, String>> _messages = [];
  bool _isAITyping = false;

  @override
  void initState() {
    super.initState();
    _generateInitialVerdict();
  }

  // --- API SERVICES (Automatic Verdict) ---
  Future<void> _generateInitialVerdict() async {
    try {
      final model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: _apiKey);
      final winner = widget.options[0].title;
      final runnerUp = widget.options.length > 1 ? widget.options[1].title : "other options";

      final prompt = "I am an IT student. Why is $winner a better choice than $runnerUp for me? Give a professional and technical insight in 2 sentences.";
      final response = await model.generateContent([Content.text(prompt)]);

      if (mounted) {
        setState(() {
          _aiVerdict = response.text ?? "No verdict generated.";
          _isGeneratingVerdict = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _aiVerdict = "Connection Error: Siguraduhing tama ang API Key at may internet ka.";
          _isGeneratingVerdict = false;
        });
      }
    }
  }

  // --- CHAT LOGIC PARA SA DRAWER ---
  void _handleAskAI(String userMessage) async {
    if (userMessage.isEmpty) return;

    setState(() {
      _messages.add({"role": "user", "text": userMessage});
      _isAITyping = true;
    });
    _chatController.clear();

    try {
      final model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: _apiKey);
      final prompt = "As an IT student assistant, answer this: $userMessage";
      final response = await model.generateContent([Content.text(prompt)]);

      setState(() {
        _messages.add({"role": "ai", "text": response.text ?? "Pasensya na, hindi ko naintindihan."});
        _isAITyping = false;
      });
    } catch (e) {
      setState(() {
        _messages.add({"role": "ai", "text": "Error: Pakicheck ang internet connection."});
        _isAITyping = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final winner = widget.options[0];
    final runnerUp = widget.options.length > 1 ? widget.options[1] : null;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("VS Decision Dashboard"),
          // Lalabas ang "Hamburger Menu" icon dahil sa drawer
          bottom: const TabBar(
            tabs: [
              Tab(text: "AI VERDICT", icon: Icon(Icons.auto_awesome)),
              Tab(text: "VS COMPARE", icon: Icon(Icons.compare_arrows)),
              Tab(text: "ANALYTICS", icon: Icon(Icons.analytics_outlined)),
            ],
          ),
        ),

        // --- ITO ANG AI CHAT SA GILID (Navigation Drawer) ---
        drawer: _buildAIDrawer(),

        body: TabBarView(
          children: [
            _buildAIVerdictView(winner),
            _buildCombinedComparisonView(winner, runnerUp),
            _buildAnalysisView(winner),
          ],
        ),
      ),
    );
  }

  // --- AI CHAT DRAWER UI ---
  Widget _buildAIDrawer() {
    return Drawer(
      child: Column(
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.blue),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.psychology, color: Colors.white, size: 50),
                  Text("AI IT Assistant", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                bool isUser = _messages[index]["role"] == "user";
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 5),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.blue : Colors.grey[200],
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Text(_messages[index]["text"]!,
                        style: TextStyle(color: isUser ? Colors.white : Colors.black, fontSize: 13)),
                  ),
                );
              },
            ),
          ),
          if (_isAITyping) const LinearProgressIndicator(),
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              controller: _chatController,
              decoration: InputDecoration(
                hintText: "Mag-tanong sa AI...",
                suffixIcon: IconButton(
                  icon: const Icon(Icons.send, color: Colors.blue),
                  onPressed: () => _handleAskAI(_chatController.text),
                ),
                border: const OutlineInputBorder(),
              ),
              onSubmitted: _handleAskAI,
            ),
          ),
        ],
      ),
    );
  }

  // --- MAINTAINED VIEWS (No Changes) ---
  Widget _buildAIVerdictView(DecisionOption winner) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(25),
      child: Column(
        children: [
          const Icon(Icons.verified, size: 80, color: Colors.blue),
          const SizedBox(height: 10),
          Text("THE WINNER IS: ${winner.title.toUpperCase()}",
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Text(winner.verdict, style: TextStyle(color: winner.totalScore > 0 ? Colors.green : Colors.red, fontWeight: FontWeight.bold)),
          const SizedBox(height: 25),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(20)),
            child: _isGeneratingVerdict
                ? const Center(child: CircularProgressIndicator())
                : Text(_aiVerdict, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, height: 1.5)),
          ),
        ],
      ),
    );
  }

  Widget _buildCombinedComparisonView(DecisionOption winner, DecisionOption? runnerUp) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(15),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(winner.title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 18))),
                    const SizedBox(width: 50),
                    Expanded(child: Text(runnerUp?.title ?? "???", textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey, fontSize: 18))),
                  ],
                ),
                const CircleAvatar(
                  backgroundColor: Colors.redAccent,
                  radius: 22,
                  child: Text("VS", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildVSCard(winner, "WINNER", Colors.green)),
              const SizedBox(width: 10),
              if (runnerUp != null)
                Expanded(child: _buildVSCard(runnerUp, "RUNNER-UP", Colors.blueGrey)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVSCard(DecisionOption opt, String label, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withOpacity(0.5), width: 2),
      ),
      child: Column(
        children: [
          Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 10)),
          const Divider(),
          const Text("PROS", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.green)),
          ...opt.pros.map((p) => Text("• $p", textAlign: TextAlign.center, style: const TextStyle(fontSize: 10))),
          const SizedBox(height: 10),
          const Text("CONS", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.red)),
          ...(opt.cons).map((c) => Text("• $c", textAlign: TextAlign.center, style: const TextStyle(fontSize: 10))),
        ],
      ),
    );
  }

  Widget _buildAnalysisView(DecisionOption winner) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text("PERFORMANCE SCORE", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        const Divider(),
        _barTile("Efficiency", 0.90, Colors.blue),
        _barTile("Career Alignment", 0.85, Colors.green),
        _barTile("Study Impact", 0.70, Colors.orange),
        const SizedBox(height: 20),
        const Card(
          color: Colors.amberAccent,
          child: Padding(
            padding: EdgeInsets.all(15),
            child: Text("Recommendation: Kung gusto mo ng intense na pawis kasama ang tropa, Basketball ang panalo. Pero kung focus mo ay reflexes, maganda ang Volleyball."),
          ),
        )
      ],
    );
  }

  Widget _barTile(String label, double val, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 5),
          LinearProgressIndicator(value: val, minHeight: 8, borderRadius: BorderRadius.circular(5), color: color, backgroundColor: color.withOpacity(0.1)),
        ],
      ),
    );
  }
}