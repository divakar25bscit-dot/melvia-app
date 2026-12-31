import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/media_item.dart';
import '../themes/app_spacing.dart';

class MediaPlayerScreen extends StatefulWidget {
  const MediaPlayerScreen({super.key, this.initialType = MediaType.audio});

  final MediaType initialType;

  @override
  State<MediaPlayerScreen> createState() => _MediaPlayerScreenState();
}

class _MediaPlayerScreenState extends State<MediaPlayerScreen> {
  late MediaType _selectedType;
  late MediaItem _currentItem;
  bool _isPlaying = false;
  bool _isFullscreen = false;
  Duration _position = Duration.zero;
  double _volume = 0.8;
  double _lastNonZeroVolume = 0.8;
  Timer? _ticker;

  List<MediaItem> get _filteredItems =>
      MediaItem.samples.where((e) => e.type == _selectedType).toList();

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialType;
    _currentItem = _filteredItems.first;
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _selectType(MediaType type) {
    if (type == _selectedType) return;
    _stop();
    setState(() {
      _selectedType = type;
      _currentItem = _filteredItems.first;
      _isFullscreen = false;
    });
  }

  void _selectItem(MediaItem item) {
    _stop();
    setState(() => _currentItem = item);
  }

  void _togglePlayPause() {
    if (_isPlaying) {
      _pause();
    } else {
      _play();
    }
  }

  void _play() {
    if (_position >= _currentItem.duration) {
      _position = Duration.zero;
    }
    _ticker?.cancel();
    setState(() => _isPlaying = true);
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final next = _position + const Duration(seconds: 1);
      if (next >= _currentItem.duration) {
        _ticker?.cancel();
        setState(() {
          _position = _currentItem.duration;
          _isPlaying = false;
        });
      } else {
        setState(() => _position = next);
      }
    });
  }

  void _pause() {
    _ticker?.cancel();
    setState(() => _isPlaying = false);
  }

  void _stop() {
    _ticker?.cancel();
    setState(() {
      _isPlaying = false;
      _position = Duration.zero;
    });
  }

  void _seekTo(Duration value) {
    final maxMs = _currentItem.duration.inMilliseconds;
    final clampedMs = value.inMilliseconds.clamp(0, maxMs);
    setState(() => _position = Duration(milliseconds: clampedMs));
  }

  void _skipBy(Duration delta) => _seekTo(_position + delta);

  void _setVolume(double value) {
    final clamped = value.clamp(0.0, 1.0);
    setState(() {
      _volume = clamped;
      if (clamped > 0) _lastNonZeroVolume = clamped;
    });
  }

  void _toggleMute() {
    if (_volume > 0) {
      setState(() => _volume = 0);
    } else {
      setState(() => _volume = _lastNonZeroVolume > 0 ? _lastNonZeroVolume : 0.8);
    }
  }

  void _toggleFullscreen() {
    setState(() => _isFullscreen = !_isFullscreen);
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  IconData get _volumeIcon {
    if (_volume == 0) return Icons.volume_off_rounded;
    if (_volume < 0.5) return Icons.volume_down_rounded;
    return Icons.volume_up_rounded;
  }

  Widget _buildStage({required bool fullscreen}) {
    final isVideo = _currentItem.type == MediaType.video;
    final height = fullscreen ? double.infinity : (isVideo ? 220.0 : 210.0);

    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: isVideo
            ? Colors.black
            : _currentItem.accentColor.withValues(alpha: 0.12),
        borderRadius: fullscreen
            ? BorderRadius.zero
            : BorderRadius.circular(AppSpacing.radiusXl),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Padding(
            padding: EdgeInsets.all(isVideo ? AppSpacing.md : AppSpacing.xl),
            child: Image.asset(
              _currentItem.artworkPath,
              fit: BoxFit.contain,
            ),
          ),
          if (isVideo)
            Container(
              color: Colors.black.withValues(alpha: _isPlaying ? 0.18 : 0.35),
            ),
          if (_isPlaying && !isVideo)
            Positioned(
              left: 0,
              right: 0,
              bottom: AppSpacing.md,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  return Container(
                    width: 4,
                    height: 10.0 + ((i % 3) * 6),
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: _currentItem.accentColor,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                    ),
                  );
                }),
              ),
            ),
          if (isVideo)
            Positioned(
              top: AppSpacing.sm,
              right: AppSpacing.sm,
              child: IconButton.filledTonal(
                tooltip: fullscreen ? 'Exit fullscreen' : 'Fullscreen',
                onPressed: _toggleFullscreen,
                icon: Icon(
                  fullscreen
                      ? Icons.fullscreen_exit_rounded
                      : Icons.fullscreen_rounded,
                ),
              ),
            ),
          if (isVideo && !_isPlaying)
            Center(
              child: IconButton.filled(
                tooltip: 'Play',
                iconSize: 36,
                onPressed: _play,
                icon: const Icon(Icons.play_arrow_rounded),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildControls({required bool onDark}) {
    final textTheme = Theme.of(context).textTheme;
    final foreground = onDark ? Colors.white : null;
    final subtle = onDark
        ? Colors.white70
        : Theme.of(context).colorScheme.onSurfaceVariant;
    final maxSeconds = _currentItem.duration.inSeconds.toDouble();
    final currentSeconds =
        _position.inSeconds.toDouble().clamp(0.0, maxSeconds);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Seek slider + time labels
        Slider(
          value: currentSeconds,
          min: 0,
          max: maxSeconds > 0 ? maxSeconds : 1,
          activeColor: _currentItem.accentColor,
          onChanged: (value) => _seekTo(Duration(seconds: value.round())),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatDuration(_position),
                style: textTheme.labelSmall?.copyWith(color: subtle),
              ),
              Text(
                _formatDuration(_currentItem.duration),
                style: textTheme.labelSmall?.copyWith(color: subtle),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Transport controls: Stop, -10s, Play/Pause, +10s, Fullscreen (video)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              tooltip: 'Stop',
              onPressed: _stop,
              icon: Icon(Icons.stop_rounded, color: foreground),
            ),
            IconButton(
              tooltip: 'Back 10 seconds',
              onPressed: () => _skipBy(const Duration(seconds: -10)),
              icon: Icon(Icons.replay_10_rounded, color: foreground),
            ),
            const SizedBox(width: AppSpacing.sm),
            IconButton.filled(
              tooltip: _isPlaying ? 'Pause' : 'Play',
              iconSize: 32,
              style: IconButton.styleFrom(
                backgroundColor: _currentItem.accentColor,
                foregroundColor: Colors.white,
                minimumSize: const Size(64, 64),
              ),
              onPressed: _togglePlayPause,
              icon: Icon(
                _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            IconButton(
              tooltip: 'Forward 10 seconds',
              onPressed: () => _skipBy(const Duration(seconds: 10)),
              icon: Icon(Icons.forward_10_rounded, color: foreground),
            ),
            if (_currentItem.type == MediaType.video)
              IconButton(
                tooltip: _isFullscreen ? 'Exit fullscreen' : 'Fullscreen',
                onPressed: _toggleFullscreen,
                icon: Icon(
                  _isFullscreen
                      ? Icons.fullscreen_exit_rounded
                      : Icons.fullscreen_rounded,
                  color: foreground,
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),

        // Volume controls
        Row(
          children: [
            IconButton(
              tooltip: _volume == 0 ? 'Unmute' : 'Mute',
              onPressed: _toggleMute,
              icon: Icon(_volumeIcon, color: foreground),
            ),
            Expanded(
              child: Slider(
                value: _volume,
                min: 0,
                max: 1,
                activeColor: _currentItem.accentColor,
                onChanged: _setVolume,
              ),
            ),
            SizedBox(
              width: 40,
              child: Text(
                '${(_volume * 100).round()}%',
                textAlign: TextAlign.end,
                style: textTheme.labelSmall?.copyWith(color: subtle),
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    if (_isFullscreen && _currentItem.type == MediaType.video) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            Positioned.fill(child: _buildStage(fullscreen: true)),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                color: Colors.black87,
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: SafeArea(
                  top: false,
                  child: _buildControls(onDark: true),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Media Player')),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          SegmentedButton<MediaType>(
            segments: const [
              ButtonSegment(
                value: MediaType.audio,
                icon: Icon(Icons.headphones_rounded),
                label: Text('Audio'),
              ),
              ButtonSegment(
                value: MediaType.video,
                icon: Icon(Icons.videocam_outlined),
                label: Text('Video'),
              ),
            ],
            selected: {_selectedType},
            onSelectionChanged: (selection) => _selectType(selection.first),
          ),
          const SizedBox(height: AppSpacing.lg),
          _buildStage(fullscreen: false),
          const SizedBox(height: AppSpacing.lg),
          Text(
            _currentItem.title,
            textAlign: TextAlign.center,
            style: textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            _currentItem.subtitle,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: _buildControls(onDark: false),
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text(
            _selectedType == MediaType.audio ? 'Audio Tracks' : 'Video Library',
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          ..._filteredItems.map((item) {
            final isSelected = item.id == _currentItem.id;
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Card(
                color: isSelected
                    ? item.accentColor.withValues(alpha: 0.08)
                    : colorScheme.surface,
                child: ListTile(
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: item.accentColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    child: Icon(
                      item.type == MediaType.audio
                          ? Icons.music_note_rounded
                          : Icons.play_circle_outline_rounded,
                      color: item.accentColor,
                    ),
                  ),
                  title: Text(item.title, style: textTheme.titleSmall),
                  subtitle: Text(
                    _formatDuration(item.duration),
                    style: textTheme.bodySmall,
                  ),
                  trailing: isSelected
                      ? Icon(
                          _isPlaying
                              ? Icons.graphic_eq_rounded
                              : Icons.check_circle_rounded,
                          color: item.accentColor,
                        )
                      : null,
                  onTap: () => _selectItem(item),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
