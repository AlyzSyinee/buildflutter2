import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// Video dari folder media/. Jika file belum ada, [fallback] ditampilkan.
class MediaVideo extends StatefulWidget {
  const MediaVideo({
    super.key,
    required this.asset,
    this.loop = true,
    this.fit = BoxFit.cover,
    this.fallback,
    this.onEnded,
  });
  final String asset;
  final bool loop;
  final BoxFit fit;
  final Widget? fallback;
  final VoidCallback? onEnded;

  @override
  State<MediaVideo> createState() => _MediaVideoState();
}

class _MediaVideoState extends State<MediaVideo> {
  VideoPlayerController? _c;
  bool _ended = false;

  @override
  void initState() {
    super.initState();
    final VideoPlayerController c = VideoPlayerController.asset(widget.asset);
    _c = c;
    c.addListener(_tick);
    c.initialize().then((_) {
      if (!mounted) return;
      c.setLooping(widget.loop);
      c.play();
      setState(() {});
    }).catchError((Object _) {});
  }

  void _tick() {
    final VideoPlayerController? c = _c;
    if (c == null || !c.value.isInitialized || _ended || widget.loop) return;
    if (c.value.position >= c.value.duration) {
      _ended = true;
      widget.onEnded?.call();
    }
  }

  @override
  void dispose() {
    _c?.removeListener(_tick);
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final VideoPlayerController? c = _c;
    if (c == null || !c.value.isInitialized) {
      return widget.fallback ?? const SizedBox.expand();
    }
    return ClipRect(
      child: FittedBox(
        fit: widget.fit,
        clipBehavior: Clip.hardEdge,
        child: SizedBox(
          width: c.value.size.width,
          height: c.value.size.height,
          child: VideoPlayer(c),
        ),
      ),
    );
  }
}
