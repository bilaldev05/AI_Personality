class Question {
  final String text;
  final String trait;
  final bool reverse; // reverse scoring

  Question(this.text, this.trait, {this.reverse = false});
}

final List<Question> questions = [
  // Openness
  Question("I enjoy trying new experiences.", "openness"),
  Question("I avoid abstract ideas.", "openness", reverse: true),
  Question("I like artistic activities.", "openness"),
  Question("I avoid thinking about abstract ideas.", "openness", reverse: true),
  // Conscientiousness
  Question("I pay attention to details.", "conscientiousness"),
  Question("I often forget to finish tasks.", "conscientiousness", reverse: true),
  Question("I like planning ahead.", "conscientiousness"),
  Question("I avoid schedules.", "conscientiousness", reverse: true),
  // Extraversion
  Question("I feel energized around people.", "extraversion"),
  Question("I prefer being alone.", "extraversion", reverse: true),
  Question("I make friends easily.", "extraversion"),
  Question("I avoid social gatherings.", "extraversion", reverse: true),
  // Agreeableness
  Question("I am compassionate to others.", "agreeableness"),
  Question("I avoid helping others.", "agreeableness", reverse: true),
  Question("I trust people easily.", "agreeableness"),
  Question("I am often skeptical of people.", "agreeableness", reverse: true),
  // Neuroticism
  Question("I often feel anxious.", "neuroticism"),
  Question("I rarely worry about things.", "neuroticism", reverse: true),
  Question("I get stressed easily.", "neuroticism"),
  Question("I am emotionally stable.", "neuroticism", reverse: true),
];
