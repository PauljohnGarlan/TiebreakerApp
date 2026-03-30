import 'package:flutter/material.dart';

class DecisionOption {
  String id;
  String title;
  List<String> pros;
  List<String> cons;

  DecisionOption({
    required this.id,
    required this.title,
    required this.pros,
    required this.cons,
  });

  // Ang logic para sa score: Pros minus Cons
  int get totalScore => pros.length - cons.length;

  // Verdict based sa score
  String get verdict {
    if (totalScore > 0) return "REKOMENDADO";
    if (totalScore < 0) return "HINDI REKOMENDADO";
    return "PAG-ISIPAN PA (TIE)";
  }
}