import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/words.dart';
import '../platform/models.dart';
import '../platform/paladin.dart';
import '../widgets/widgets.dart';
import 'standard.dart';

/// The adult filter's DNS: the recommended one, or one the person types. [onChanged] gets the host to use, or null
/// while what's typed isn't a DNS address yet.
class DnsPicker extends StatefulWidget {
  const DnsPicker({super.key, required this.host, required this.onChanged});

  final String host;
  final ValueChanged<String?> onChanged;

  @override
  State<DnsPicker> createState() => _DnsPickerState();
}

class _DnsPickerState extends State<DnsPicker> {
  late bool own = widget.host != recommendedDns;
  late final typed = TextEditingController(text: widget.host != recommendedDns ? widget.host : '');

  @override
  void dispose() {
    typed.dispose();
    super.dispose();
  }

  String? get typedHost {
    final t = typed.text.trim().toLowerCase();
    return validDns(t) ? t : null;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final pal = Pal.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Choices<bool>(
          values: const [false, true],
          selected: own,
          label: (v) => v ? l.dnsOwn : l.dnsRecommended,
          onPick: (v) {
            setState(() => own = v);
            widget.onChanged(v ? typedHost : recommendedDns);
          },
        ),
        const SizedBox(height: 16),
        if (!own) ...[
          Text(recommendedDns, textDirection: TextDirection.ltr, style: ink(context, 16, FontWeight.w600)),
          const SizedBox(height: 4),
          Text(l.dnsRecommendedNote, style: soft(context, 14)),
        ] else ...[
          TextField(
            controller: typed,
            autocorrect: false,
            keyboardType: TextInputType.url,
            textDirection: TextDirection.ltr,
            style: ink(context, 16),
            onChanged: (_) => widget.onChanged(typedHost),
            decoration: InputDecoration(
              hintText: 'dns.example.com',
              hintTextDirection: TextDirection.ltr,
              hintStyle: soft(context, 15),
              filled: true,
              fillColor: pal.chip,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 8),
          Text(l.dnsOwnNote, style: soft(context, 14)),
        ],
      ],
    );
  }
}

/// The filter's address with a button that copies it, for pasting into Android's Private DNS.
class CopyRow extends StatefulWidget {
  const CopyRow(this.host, {super.key});

  final String host;

  @override
  State<CopyRow> createState() => _CopyRowState();
}

class _CopyRowState extends State<CopyRow> {
  String? copied;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 6, 6),
    decoration: BoxDecoration(color: Pal.of(context).chip, borderRadius: BorderRadius.circular(12)),
    child: Row(
      children: [
        Expanded(
          child: Text(widget.host, textDirection: TextDirection.ltr, style: ink(context, 16, FontWeight.w600)),
        ),
        const SizedBox(width: 8),
        PButton(
          copied == widget.host ? context.l.copied : context.l.copy,
          look: Look.secondary,
          height: 40,
          wide: false,
          radius: 10,
          size: 15,
          onTap: () async {
            await Clipboard.setData(ClipboardData(text: widget.host));
            if (mounted) setState(() => copied = widget.host);
          },
        ),
      ],
    ),
  );
}

/// Standard: Paladin can't set Private DNS without device owner, so this page has the person set it: pick the
/// filter, copy it, open Android's settings. Back from there, it checks what Android really uses.
class DnsStep extends StatefulWidget {
  const DnsStep({super.key, required this.host, required this.onHost, required this.onDone});

  final String host;

  /// The filter picked, each time it changes to a real address.
  final ValueChanged<String> onHost;
  final VoidCallback onDone;

  @override
  State<DnsStep> createState() => _DnsStepState();
}

class _DnsStepState extends State<DnsStep> with WidgetsBindingObserver {
  late String? host = widget.host;

  /// The Private DNS name Android uses right now; empty when it's off or there's no network.
  String active = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Back from Android's settings: see whether it took.
  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) check();
  }

  Future<void> check() async {
    try {
      final a = await Paladin.call('dnsActive');
      if (mounted) setState(() => active = a);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final h = host;
    final set = h != null && active == h;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              stepTitle(context, l.adultFilter),
              stepBody(context, l.dnsStandardBody),
              const SizedBox(height: 20),
              DnsPicker(
                host: widget.host,
                onChanged: (next) {
                  setState(() => host = next);
                  if (next != null) widget.onHost(next);
                },
              ),
              if (h != null) ...[const SizedBox(height: 20), CopyRow(h), const SizedBox(height: 10), Text(l.dnsHowTo, style: soft(context, 15))],
              if (h != null && set) doneRow(context, l.dnsIsSet(h)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (set)
          PButton(l.continueButton, onTap: widget.onDone)
        else ...[
          PButton(l.openSettings, onTap: h == null ? null : () => Paladin.ask('openDnsSettings')),
          const SizedBox(height: 4),
          PButton(l.notNow, look: Look.plain, onTap: widget.onDone),
        ],
      ],
    );
  }
}

/// Standard, once set up: how to point Android's Private DNS at [host], from Home or Standard or Strong.
Future<void> showDnsHelp(BuildContext context, String host) => showModalBottomSheet<void>(
  context: context,
  backgroundColor: Pal.of(context).card,
  showDragHandle: true,
  isScrollControlled: true,
  useSafeArea: true,
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
  builder: (c) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(20, 0, 20, 24 + bottomInset(c)),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(c.l.setPrivateDns, style: ink(c, 22, FontWeight.w600)),
        const SizedBox(height: 16),
        CopyRow(host),
        const SizedBox(height: 10),
        Text(c.l.dnsHowTo, style: soft(c, 15)),
        const SizedBox(height: 24),
        PButton(
          c.l.openSettings,
          onTap: () {
            Navigator.pop(c);
            Paladin.ask('openDnsSettings');
          },
        ),
        const SizedBox(height: 4),
        PButton(c.l.notNow, look: Look.plain, onTap: () => Navigator.pop(c)),
      ],
    ),
  ),
);

/// Another DNS for the adult filter, from Rules. Null when closed or nothing changed.
Future<String?> pickDns(BuildContext context, String host) => editSheet<String>(context, context.l.dnsFilterRow, (done) => _DnsEdit(host: host, onSave: done));

class _DnsEdit extends StatefulWidget {
  const _DnsEdit({required this.host, required this.onSave});

  final String host;
  final ValueChanged<String> onSave;

  @override
  State<_DnsEdit> createState() => _DnsEditState();
}

class _DnsEditState extends State<_DnsEdit> {
  late String? picked = widget.host;

  @override
  Widget build(BuildContext context) {
    final p = picked;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DnsPicker(host: widget.host, onChanged: (h) => setState(() => picked = h)),
        const SizedBox(height: 24),
        PButton(context.l.save, onTap: p == null || p == widget.host ? null : () => widget.onSave(p)),
      ],
    );
  }
}
