import 'package:flutter/material.dart';

class SlideToStartTransport extends StatefulWidget {
  final String label;
  final VoidCallback onTriggered;
  const SlideToStartTransport({
    super.key,
    required this.label,
    required this.onTriggered,
  });
  @override
  State<SlideToStartTransport> createState() => _SlideToStartTransportState();
}

class _SlideToStartTransportState extends State<SlideToStartTransport> {
  double _dragPosition = 0.0;
  bool _triggered = false;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxDrag = constraints.maxWidth - 56;
        return Container(
          height: 56,
          decoration: BoxDecoration(
            color: const Color(0xFFD97706).withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: const Color(0xFFD97706).withValues(alpha: 0.3),
            ),
          ),
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              Center(
                child: Text(
                  '${widget.label} >>',
                  style: const TextStyle(
                    color: Color(0xFF92400E),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              Positioned(
                left: _dragPosition,
                child: GestureDetector(
                  onHorizontalDragUpdate: (details) {
                    if (_triggered) return;
                    setState(() {
                      _dragPosition += details.delta.dx;
                      if (_dragPosition < 0) _dragPosition = 0;
                      if (_dragPosition >= maxDrag) {
                        _dragPosition = maxDrag;
                        _triggered = true;
                        widget.onTriggered();
                      }
                    });
                  },
                  onHorizontalDragEnd: (details) {
                    if (!_triggered) setState(() => _dragPosition = 0.0);
                  },
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: const BoxDecoration(
                      color: Color(0xFFD97706),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.local_shipping,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ==========================================
// 5. DYNAMIC 48-HOUR CANVAS PAINTER
// ==========================================
