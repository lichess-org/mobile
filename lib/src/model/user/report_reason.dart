/// Reasons offered by the Lichess player report form.
enum ReportReason() {
  cheat,
  stall,
  boost,
  verbalAbuse,
  violence,
  harass,
  selfHarm,
  hate,
  spam,
  username,
  other;

  String get apiKey => name.toLowerCase();

  bool get requiresGameLink => this == cheat || this == stall;
}
