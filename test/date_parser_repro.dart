
void main() {
  testInput("8/8");
  testInput("08/08");
  testInput("8/25"); // length 3 (825)
  testInput("12/1"); // length 3 (121) => Should now be Dec 1st
}

void testInput(String input) {
  print("Testing input: '$input'");
  
  // New Logic from CustomDatePickerField
  final rawText = input;
  
  if (rawText.isEmpty) {
    print("  -> Empty");
    return;
  }

  int month = 1;
  int day = 1;
  bool parsed = false;

  // Try parsing as slash separated format "M/D" or "MM/DD"
  if (rawText.contains('/')) {
    final parts = rawText.split('/');
    if (parts.length == 2) {
      final m = int.tryParse(parts[0]);
      final d = int.tryParse(parts[1]);
      if (m != null && d != null) {
        month = m;
        day = d;
        parsed = true;
        print("  -> Slash Parse success: Month=$month, Day=$day");
      }
    }
  }

  // Fallback to existing digit-only parsing logic if not yet parsed
  if (!parsed) {
    final mdStr = rawText.replaceAll('/', '');
    if (mdStr.length >= 3) {
      if (mdStr.length == 3) {
        month = int.tryParse(mdStr.substring(0, 1)) ?? 1;
        day = int.tryParse(mdStr.substring(1)) ?? 1;
      } else {
        month = int.tryParse(mdStr.substring(0, 2)) ?? 1;
        day = int.tryParse(mdStr.substring(2, 4)) ?? 1;
      }
      parsed = true;
      print("  -> Digit Parse success: Month=$month, Day=$day");
    }
  }

  if (!parsed) {
    // Too short or invalid format to parse
    print("  -> IGNORED/FAIL");
    return;
  }
}
