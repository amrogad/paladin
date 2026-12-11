import 'dart:convert';

import 'package:flutter/services.dart';

import 'models.dart';

/// Talks to the Kotlin side, which holds the rules and enforces them as device owner.
class Paladin {
  static const _channel = MethodChannel('paladin');

  /// This phone's state, or with [group], a child's phone managed from here.
  static Future<PaladinState> state({String? group}) async =>
      PaladinState(Map<String, dynamic>.from(await _channel.invokeMethod('state', group == null ? null : {'group': group}) as Map));

  static Future<List<App>> apps() async {
    final list = await _channel.invokeListMethod<Map<dynamic, dynamic>>('apps') ?? [];
    return [for (final a in list) App(a['pkg'] as String, a['label'] as String)];
  }

  /// Strong: the apps on this phone Paladin hides while the adult filter is on, browsers it can't set up and VPN apps.
  static Future<List<App>> bypassApps() async {
    final list = await _channel.invokeListMethod<Map<dynamic, dynamic>>('bypassApps') ?? [];
    return [for (final a in list) App(a['pkg'] as String, a['label'] as String, browser: a['vpn'] != true, vpn: a['vpn'] == true)];
  }

  /// Strong: the browsers on this phone that take Paladin's settings, and the one that opens links now, if it's one.
  static Future<(List<App>, String?)> browsers() async {
    final m = await _channel.invokeMapMethod<String, dynamic>('browsers') ?? const {};
    return ([for (final a in (m['apps'] as List? ?? const [])) App(a['pkg'] as String, a['label'] as String)], m['current'] as String?);
  }

  /// Phones showing a pairing code nearby, and what the last pairing came to while this phone showed one.
  static Future<(List<Offer>, String?)> offers() async {
    final text = await _channel.invokeMethod<String>('pairOffers') ?? '{}';
    final o = jsonDecode(text.isEmpty ? '{}' : text);
    final list = o is Map ? (o['offers'] as List? ?? const []) : (o as List);
    return (
      [for (final x in list) Offer(x['name'] as String, x['ip'] as String, x['port'] as int, x['role'] as String? ?? '')],
      o is Map ? o['news'] as String? : null,
    );
  }

  /// For the Standard setup screens: true when Android's own screen was accepted.
  static Future<bool> ask(String method) async => await _channel.invokeMethod<bool>(method) ?? false;

  static Future<String> call(String method, [Map<String, Object?> args = const {}]) async {
    final reply = await _channel.invokeMethod<String>(method, args);
    return reply ?? '';
  }
}
