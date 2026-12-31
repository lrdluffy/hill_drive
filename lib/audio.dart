import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'profile.dart';
import 'strings.dart';

/// Audio failures are logged and never stop the game.
class Sound {
  static bool enabled = false; // stays false in tests
  static late final _music = AudioPlayer();
  static late final _fx = AudioPlayer();
  static double _fxVolume = 0;

  static Future<void> _safe(Future<void> Function() action) async {
    if (!enabled) return;
    try {
      await action();
    } catch (e) {
      debugPrint('audio: $e');
    }
  }

  static Future<void> apply(Profile p) => _safe(() async {
        _fxVolume = p.muted ? 0 : p.sfx;
        await AudioPlayer.global.setAudioContext(
            AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build());
        await _music.setReleaseMode(ReleaseMode.loop);
        final volume = p.muted ? 0.0 : p.music;
        if (_music.state == PlayerState.playing) {
          await _music.setVolume(volume);
        } else {
          await _music.play(AssetSource('music.wav'), volume: volume);
        }
      });

  static Future<void> pause() => _safe(() => _music.pause());

  static Future<void> effect(String name) => _safe(() async {
        if (_fxVolume > 0) {
          await _fx.play(AssetSource('$name.wav'), volume: _fxVolume);
        }
      });
}

class SoundSettings extends StatefulWidget {
  final Profile profile;
  final Future<void> Function() save;
  const SoundSettings(this.profile, this.save, {super.key});
  @override
  State<SoundSettings> createState() => _SoundSettingsState();
}

class _SoundSettingsState extends State<SoundSettings> {
  void change(VoidCallback edit) {
    setState(edit);
    Sound.apply(widget.profile);
    widget.save();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.profile;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      SwitchListTile(
          title: Text(tr('قطع صدا')),
          value: p.muted,
          onChanged: (v) => change(() => p.muted = v)),
      Text(tr('موسیقی')),
      Slider(value: p.music, onChanged: (v) => change(() => p.music = v)),
      Text(tr('افکت‌ها')),
      Slider(value: p.sfx, onChanged: (v) => change(() => p.sfx = v)),
    ]);
  }
}
