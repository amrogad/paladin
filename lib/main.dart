import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const night = Color(0xFFF5D78E);
const card = Color(0xFFF9E6B8);
const light = Color(0xFF141B2D);
const soft = Color(0xFF4A5470);
const blue = Color(0xFF3B82F6);

const channel = MethodChannel('paladin');

void main() => runApp(const PaladinApp());

class PaladinApp extends StatelessWidget {
  const PaladinApp({super.key});

  @override
  Widget build(BuildContext context) {
    final base = ThemeData.light(useMaterial3: true);
    return MaterialApp(
      title: 'Paladin',
      debugShowCheckedModeBanner: false,
      theme: base.copyWith(
        scaffoldBackgroundColor: night,
        colorScheme: base.colorScheme.copyWith(primary: blue, surface: card, onSurface: light),
        textTheme: base.textTheme.apply(bodyColor: light, displayColor: light),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(backgroundColor: blue, foregroundColor: Colors.white),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, dynamic>? status;
  String? error;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    refresh();
    timer = Timer.periodic(const Duration(seconds: 30), (_) => refresh());
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> refresh() async {
    try {
      final s = await channel.invokeMapMethod<String, dynamic>('status');
      if (mounted) {
        setState(() {
          status = s;
          error = null;
        });
      }
    } on PlatformException catch (e) {
      if (mounted) setState(() => error = e.message ?? 'Paladin could not read its status.');
    }
  }

  Future<void> run(String method, Object arg, String Function(dynamic) done) async {
    try {
      final r = await channel.invokeMethod(method, arg);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(done(r))));
    } on PlatformException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message ?? 'That did not work.')));
    }
    await refresh();
  }

  @override
  Widget build(BuildContext context) {
    final s = status;
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: refresh,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Row(children: [Shield(), SizedBox(width: 10), Text('Paladin', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600))]),
              const SizedBox(height: 16),
              if (error != null) Section(children: [Text(error!, style: const TextStyle(color: soft))]),
              if (s != null) ...sections(s),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> sections(Map<String, dynamic> s) {
    final owner = s['owner'] == true;
    final dns = s['dns'] as String?;
    final blocked = (s['blocked'] as List).cast<Map>();
    final requests = (s['requests'] as List).cast<Map>();
    final waitingFor = {for (final r in requests) r['pkg']};
    return [
      Section(children: [
        Text(owner ? 'Protection is on.' : 'Paladin is not in charge of this phone yet.', style: const TextStyle(fontSize: 17)),
        const SizedBox(height: 6),
        Text(
          owner ? 'Adult sites are filtered through ${dns ?? 'the phone'}. New apps stay hidden until you ask for them.' : 'Set it up as device owner over USB first.',
          style: const TextStyle(color: soft),
        ),
      ]),
      Section(title: 'Protected', children: [
        Text('${(s['locked'] as List).join(' and ')} can\'t be cleared, stopped or removed.', style: const TextStyle(color: soft)),
      ]),
      Section(title: 'Blocked apps', children: [
        if (blocked.isEmpty) const Text('Nothing blocked.', style: TextStyle(color: soft)),
        for (final b in blocked)
          Row(children: [
            Expanded(child: Text(b['label'] as String)),
            if (!waitingFor.contains(b['pkg']))
              TextButton(
                onPressed: () => run('ask', b['pkg'] as String, (ready) => 'Ready ${whenText(ready as int)}.'),
                child: const Text('Ask'),
              ),
          ]),
      ]),
      Section(title: 'Waiting', children: [
        if (requests.isEmpty) const Text('Nothing is waiting.', style: TextStyle(color: soft)),
        for (final r in requests) requestRow(r),
      ]),
    ];
  }

  Widget requestRow(Map r) {
    final ready = r['ready'] as int;
    final isReady = ready <= DateTime.now().millisecondsSinceEpoch;
    return Row(children: [
      Expanded(
        child: Text('${r['label']}  ·  ${isReady ? 'ready' : whenText(ready)}', style: const TextStyle(color: soft)),
      ),
      if (isReady) FilledButton(onPressed: () => run('go', r['id'] as int, (m) => m as String), child: const Text('Allow')),
      TextButton(onPressed: () => run('cancel', r['id'] as int, (_) => 'Cancelled.'), child: const Text('Cancel')),
    ]);
  }
}

String whenText(int readyMs) {
  final left = Duration(milliseconds: readyMs - DateTime.now().millisecondsSinceEpoch);
  if (left.isNegative) return 'now';
  if (left.inDays > 0) return 'in ${left.inDays}d ${left.inHours % 24}h';
  return 'in ${left.inHours}h ${left.inMinutes % 60}m';
}

class Section extends StatelessWidget {
  const Section({super.key, this.title, required this.children});

  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[Text(title!, style: const TextStyle(fontWeight: FontWeight.w600)), const SizedBox(height: 8)],
          ...children,
        ],
      ),
    );
  }
}

class Shield extends StatelessWidget {
  const Shield({super.key});

  @override
  Widget build(BuildContext context) => CustomPaint(size: const Size(20, 23), painter: _ShieldPainter());
}

class _ShieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final path = Path()
      ..moveTo(w / 2, 0)
      ..lineTo(w, h * 0.18)
      ..lineTo(w, h * 0.5)
      ..quadraticBezierTo(w, h * 0.85, w / 2, h)
      ..quadraticBezierTo(0, h * 0.85, 0, h * 0.5)
      ..lineTo(0, h * 0.18)
      ..close();
    canvas.drawPath(path, Paint()..color = blue);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
