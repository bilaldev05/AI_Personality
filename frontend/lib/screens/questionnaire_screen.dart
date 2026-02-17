import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:frontend/models/questions.dart';
import 'result_screen.dart';

class QuestionnaireScreen extends StatefulWidget {
  const QuestionnaireScreen({super.key});

  @override
  State<QuestionnaireScreen> createState() => _QuestionnaireScreenState();
}

class _QuestionnaireScreenState extends State<QuestionnaireScreen> {
  Map<int, int> answers = {};
  bool isLoading = false;

  Map<String, int> calculateTraitScores() {
    Map<String, int> traitScores = {
      "openness": 0,
      "conscientiousness": 0,
      "extraversion": 0,
      "agreeableness": 0,
      "neuroticism": 0,
    };

    for (int i = 0; i < questions.length; i++) {
      int score = answers[i]!;
      if (questions[i].reverse) score = 6 - score;
      traitScores[questions[i].trait] =
          traitScores[questions[i].trait]! + score;
    }

    return traitScores;
  }

  Future<void> submitTest() async {
    if (answers.length != questions.length) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please answer all questions")));
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await http.post(
        Uri.parse("http://127.0.0.1:8000/predict"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"answers": calculateTraitScores()}),
      );

      final data = jsonDecode(response.body);

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            scores: Map<String, int>.from(data["scores"]),
            insightsText: data["insights_text"],
          ),
        ),
      );
    } catch (e) {
      print("Error fetching AI insights: $e");
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to fetch AI insights")));
    } finally {
      setState(() => isLoading = false);
    }
  }

  Widget buildQuestion(int index) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(questions[index].text,
                style: const TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(5, (i) {
                int value = i + 1;
                return ChoiceChip(
                  label: Text(value.toString()),
                  selected: answers[index] == value,
                  onSelected: (_) {
                    setState(() {
                      answers[index] = value;
                    });
                  },
                );
              }),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Personality Questionnaire")),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: questions.length,
              itemBuilder: (context, index) => buildQuestion(index),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: submitTest,
                    child: const Text("Analyze Personality"),
                  ),
          )
        ],
      ),
    );
  }
}
