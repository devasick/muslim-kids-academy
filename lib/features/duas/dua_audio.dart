import 'package:audioplayers/audioplayers.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';

/// Plays or stops one bundled reading. Leaving the screen stops it.
class DuaAudioButton extends StatefulWidget {
  const DuaAudioButton({super.key, required this.asset});
  final String asset;
  @override
  State<DuaAudioButton> createState() => _DuaAudioButtonState();
}

class _DuaAudioButtonState extends State<DuaAudioButton> {
  AudioPlayer? _player; // made on the first tap
  bool _playing = false;

  Future<void> _toggle() async {
    final player = _player ??= AudioPlayer()
      ..onPlayerStateChanged.listen((s) {
        if (mounted) setState(() => _playing = s == PlayerState.playing);
      });
    await (_playing ? player.stop() : player.play(AssetSource(widget.asset)));
  }

  @override
  void dispose() {
    _player?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return FilledButton.icon(
      key: const Key('listenButton'),
      onPressed: _toggle,
      icon: Icon(_playing ? Icons.stop_rounded : Icons.volume_up_rounded),
      label: Text(_playing ? l.stopAudio : l.listen),
    );
  }
}
