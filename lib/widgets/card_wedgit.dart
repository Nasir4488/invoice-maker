import 'package:flutter/material.dart';
class HoverCard extends StatefulWidget {
  final Widget child;
  final double? hoverScale;
  final Duration? duration;
  const HoverCard({super.key,required this.child,this.duration,this.hoverScale});

  @override
  State<HoverCard> createState() => _HoverCardState();
}

class _HoverCardState extends State<HoverCard> {
  bool isHovered = false;
  @override
  Widget build(BuildContext context) {

    return MouseRegion(
      onExit: (_)=>setState(()=>isHovered=false),
      onEnter: (_)=>setState(()=>isHovered=true),
      child: AnimatedContainer(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              offset: Offset(0, 6),
              blurRadius: 6,
              spreadRadius: 1,
            ),
          ]
        ),
        duration: widget.duration??Duration( milliseconds: 300),
        curve: Curves.easeInOut,
        transform: Matrix4.identity()
          ..scale(
            isHovered ? (widget.hoverScale ?? 1.05) : 1.0,
            isHovered ? (widget.hoverScale ?? 1.05) : 1.0,
            1.0,
          ),
        child: widget.child,

      ),
    );
  }
}
