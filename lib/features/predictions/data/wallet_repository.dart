import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/virtual_wallet.dart';

class WalletRepository {
  static const _key = 'virtual_wallet_v1';
  Future<VirtualWallet> load() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_key);
    if (raw == null) {
      return VirtualWallet();
    }
    return VirtualWallet.fromJson(
      Map<String, dynamic>.from(jsonDecode(raw) as Map),
    );
  }

  Future<void> save(VirtualWallet wallet) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _key,
      jsonEncode(wallet.toJson()),
    );
    if (!saved) {
      throw StateError('No se pudo guardar la billetera');
    }
  }
}
