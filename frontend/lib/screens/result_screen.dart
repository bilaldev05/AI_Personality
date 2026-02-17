import 'package:flutter/material.dart';

class ResultScreen extends StatelessWidget {
  final Map<String, int> scores;
  final String insightsText;

  const ResultScreen({super.key, required this.scores, required this.insightsText});

  Map<String, List<String>> parseInsights(String text) {
    final sections = <String, List<String>>{};
    final lines = text.split('\n');

    String currentSection = "";
    for (var line in lines) {
      line = line.trim();
      if (line.isEmpty) continue;

      if (line.toLowerCase().contains("strength")) {
        currentSection = "Strengths";
        sections[currentSection] = [];
      } else if (line.toLowerCase().contains("weakness")) {
        currentSection = "Weaknesses";
        sections[currentSection] = [];
      } else if (line.toLowerCase().contains("career")) {
        currentSection = "Career Recommendations";
        sections[currentSection] = [];
      } else if (line.toLowerCase().contains("relationship")) {
        currentSection = "Relationship Advice";
        sections[currentSection] = [];
      } else if (line.toLowerCase().contains("self")) {
        currentSection = "Self Improvement";
        sections[currentSection] = [];
      } else if (currentSection.isNotEmpty) {
        if (line.startsWith("-") || line.startsWith("•")) {
          sections[currentSection]!.add(line.substring(1).trim());
        } else {
          sections[currentSection]!.add(line);
        }
      }
    }

    return sections;
  }

  @override
  Widget build(BuildContext context) {
    final insights = parseInsights(insightsText);

    return Scaffold(
      appBar: AppBar(title: const Text("Your Personality Report")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Big Five Overview",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            buildProgress("Openness", scores["openness"]),
            buildProgress("Conscientiousness", scores["conscientiousness"]),
            buildProgress("Extraversion", scores["extraversion"]),
            buildProgress("Agreeableness", scores["agreeableness"]),
            buildProgress("Neuroticism", scores["neuroticism"]),
            const SizedBox(height: 30),
            const Text("AI Insights",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ...insights.entries.map((entry) => buildCard(entry.key, entry.value)),
          ],
        ),
      ),
    );
  }

  Widget buildProgress(String title, dynamic value) {
    int safeValue = (value is int) ? value : 0;
    double normalized = (safeValue / 25).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("$title ($safeValue)", style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: normalized,
              minHeight: 10,
              backgroundColor: Colors.grey.shade300,
              color: Colors.blue,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildCard(String title, List<String> items) {
    IconData icon;
    switch (title) {
      case "Strengths": icon = Icons.star; break;
      case "Weaknesses": icon = Icons.warning; break;
      case "Career Recommendations": icon = Icons.work; break;
      case "Relationship Advice": icon = Icons.favorite; break;
      case "Self Improvement": icon = Icons.auto_fix_high; break;
      default: icon = Icons.info;
    }

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.blue),
                const SizedBox(width: 8),
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 10),
            if (items.isEmpty)
              const Text("No data available", style: TextStyle(color: Colors.grey)),
            ...items.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text("• $e"),
                )),
          ],
        ),
      ),
    );
  }
}
