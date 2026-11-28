import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../design_system/tokens.dart';
import '../../l10n/gen/app_localizations.dart';

/// Injectable for deterministic tests.
final gateRandomProvider = Provider<Random>((_) => Random());

/// A multiplication question young children are unlikely to answer, adults easily can.
class ParentalGateScreen extends ConsumerStatefulWidget {
  const ParentalGateScreen({super.key});
  @override
  ConsumerState<ParentalGateScreen> createState() => _ParentalGateScreenState();
}

class _ParentalGateScreenState extends ConsumerState<ParentalGateScreen> {
  late int _a, _b;
  String _input = '';
  bool _wrong = false;

  @override
  void initState() {
    super.initState();
    _newQuestion();
  }

  void _newQuestion() {
    final r = ref.read(gateRandomProvider);
    _a = 3 + r.nextInt(7);
    _b = 3 + r.nextInt(7);
    _input = '';
  }

  void _tap(String d) {
    if (_input.length < 3) setState(() => _input += d);
  }

  void _submit() {
    if (int.tryParse(_input) == _a * _b) {
      context.pushReplacement(Routes.parents);
    } else {
      setState(() {
        _wrong = true;
        _newQuestion();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    Widget key(String label, {VoidCallback? onTap, Widget? child, String? semantic}) => Padding(
          padding: const EdgeInsets.all(6),
          child: SizedBox(
            width: 76,
            height: 64,
            child: FilledButton(
              key: Key('gate_$label'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(64, 64),
                padding: EdgeInsets.zero,
                backgroundColor: MkaColors.white,
                foregroundColor: MkaColors.text,
              ),
              onPressed: onTap ?? () => _tap(label),
              child: Semantics(label: semantic, child: child ?? Text(label, style: t.headlineSmall)),
            ),
          ),
        );
    return Scaffold(
      backgroundColor: MkaColors.sky,
      appBar: AppBar(backgroundColor: Colors.transparent, title: Text(l.parentsArea)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(MkaSpace.xl),
            child: Column(children: [
              const Icon(Icons.lock_rounded, size: 48, color: MkaColors.forest),
              const SizedBox(height: MkaSpace.s),
              Text(l.parentalGateTitle, style: t.headlineSmall),
              const SizedBox(height: MkaSpace.l),
              Text(l.parentalGateQuestion(_a, _b), key: const Key('gateQuestion'), style: t.headlineMedium),
              const SizedBox(height: MkaSpace.m),
              Container(
                width: 180,
                height: 64,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    color: MkaColors.white, borderRadius: BorderRadius.circular(MkaRadii.md)),
                child: Text(_input, style: t.headlineMedium),
              ),
              SizedBox(
                height: 32,
                child: _wrong
                    ? Text(l.parentalGateWrong, style: t.bodyMedium?.copyWith(color: MkaColors.forest))
                    : null,
              ),
              // Keypad stays LTR in every locale so digit positions are familiar.
              Directionality(
                textDirection: TextDirection.ltr,
                child: Column(children: [
                  for (final row in const [
                    ['1', '2', '3'],
                    ['4', '5', '6'],
                    ['7', '8', '9'],
                  ])
                    Row(mainAxisSize: MainAxisSize.min, children: [for (final d in row) key(d)]),
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    key('del',
                        semantic: MaterialLocalizations.of(context).deleteButtonTooltip,
                        onTap: () => setState(() =>
                            _input = _input.isEmpty ? '' : _input.substring(0, _input.length - 1)),
                        child: const Icon(Icons.backspace_rounded)),
                    key('0'),
                    key('ok',
                        semantic: l.parentalGateEnter,
                        onTap: _input.isEmpty ? null : _submit,
                        child: const Icon(Icons.check_rounded, color: MkaColors.emerald, size: 32)),
                  ]),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
