int passwordStrength(String pwd) {
  int score = 0;
  if (pwd.length >= 6) score += 1;
  if (pwd.length >= 10) score += 1;
  if (RegExp(r'[A-Z]').hasMatch(pwd)) score += 1;
  if (RegExp(r'\d').hasMatch(pwd)) score += 1;
  if (RegExp(r'[^A-Za-z0-9]').hasMatch(pwd)) score += 1;
  return score; // 0..5
}

String strengthLabel(int score) {
  if (score <= 1) return 'Very Weak';
  if (score == 2) return 'Weak';
  if (score == 3) return 'Fair';
  if (score == 4) return 'Strong';
  return 'Excellent';
}
