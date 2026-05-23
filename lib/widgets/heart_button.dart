import 'package:flutter/material.dart';
import '../services/favorites_service.dart';

class HeartButton extends StatefulWidget {
  final String productId;
  final String productName;
  final double size;

  const HeartButton({
    super.key,
    required this.productId,
    required this.productName,
    this.size = 16,
  });

  @override
  State<HeartButton> createState() => _HeartButtonState();
}

class _HeartButtonState extends State<HeartButton>
    with SingleTickerProviderStateMixin {
  bool _isFav  = false;
  bool _loaded = false;
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
      lowerBound: 0.7,
      upperBound: 1.0,
      value: 1.0,
    );
    _loadState();
    FavoritesService.changeNotifier.addListener(_onFavChanged);
  }

  @override
  void dispose() {
    FavoritesService.changeNotifier.removeListener(_onFavChanged);
    _ctrl.dispose();
    super.dispose();
  }

  void _onFavChanged() => _loadState();

  Future<void> _loadState() async {
    final isFav = await FavoritesService.isFavorite(widget.productId);
    if (mounted) setState(() { _isFav = isFav; _loaded = true; });
  }

  Future<void> _toggle() async {
    if (!_loaded) return;

    // Animate
    _ctrl.reverse().then((_) => _ctrl.forward());

    // Optimistic update
    final optimistic = !_isFav;
    setState(() => _isFav = optimistic);

    // Write to DB
    final result = await FavoritesService.toggleFavorite(widget.productId);

    if (mounted) {
      setState(() => _isFav = result);
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(result
            ? '❤️ ${widget.productName} added to favorites!'
            : '${widget.productName} removed from favorites'),
        backgroundColor: result
            ? const Color(0xFFF5A623)
            : Colors.grey.shade700,
        duration: const Duration(seconds: 2),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggle,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) => Transform.scale(
          scale: _ctrl.value,
          child: Container(
            width: widget.size + 14,
            height: widget.size + 14,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(
                  color: Colors.black.withOpacity(0.1), blurRadius: 4)],
            ),
            child: _loaded
                ? Icon(
                    _isFav ? Icons.favorite : Icons.favorite_border,
                    size: widget.size,
                    color: _isFav ? Colors.red : Colors.grey,
                  )
                : Padding(
                    padding: const EdgeInsets.all(3),
                    child: CircularProgressIndicator(
                        strokeWidth: 1.5, color: Colors.grey.shade300),
                  ),
          ),
        ),
      ),
    );
  }
}