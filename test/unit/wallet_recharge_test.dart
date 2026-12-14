import 'package:flutter_test/flutter_test.dart';
import 'package:fanaticos360/features/predictions/domain/virtual_wallet.dart';

void main() {
  group('Virtual credit recharge', () {
    test('Adds credits correctly', () {
      final wallet = VirtualWallet().recharge(50000);
      expect(wallet.balance, 1050000);
    });

    test('Preserves original wallet', () {
      final original = VirtualWallet();
      original.recharge(50000);
      expect(original.balance, 1000000);
    });

    test('Rejects negative amount', () {
      expect(() => VirtualWallet().recharge(-1000), throwsArgumentError);
    });

    test('Rejects amount below minimum', () {
      expect(() => VirtualWallet().recharge(999), throwsArgumentError);
    });

    test('Rejects amount above maximum', () {
      expect(() => VirtualWallet().recharge(1000001), throwsArgumentError);
    });

    test('Rejects recharge above balance limit', () {
      final wallet = VirtualWallet(balance: 100000000);

      expect(() => wallet.recharge(1000), throwsStateError);
    });

    test('Preserves prediction history', () {
      final wallet = VirtualWallet();
      final updated = wallet.recharge(1000);
      expect(updated.history, wallet.history);
    });

    test('Recharge survives serialization', () {
      final wallet = VirtualWallet().recharge(50000);
      final restored = VirtualWallet.fromJson(wallet.toJson());
      expect(restored.balance, 1050000);
    });
  });
}
