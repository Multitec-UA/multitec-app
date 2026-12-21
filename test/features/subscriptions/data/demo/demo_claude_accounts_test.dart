import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_claude_accounts.dart';

void main() {
  test('demo first charges follow claude-seats first_charge_plan', () {
    final today = DateTime(2026, 11, 29);
    expect(DemoClaudeAccounts.firstCharge(4500, today, 28).amountCents, 4350);
    expect(DemoClaudeAccounts.firstCharge(1000, today, 28).amountCents, 967);
    expect(DemoClaudeAccounts.firstCharge(4500, today, 26).amountCents, 4050);
    expect(DemoClaudeAccounts.firstCharge(1000, today, 26).amountCents, 900);
    expect(DemoClaudeAccounts.firstCharge(1000, today, 26).days, 27);
  });
}
