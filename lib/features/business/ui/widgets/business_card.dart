import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme.dart';


class AnimatedBusinessCard<T> extends StatefulWidget {
  final T item;
  final String Function(T) getName;
  final String Function(T) getLocation;
  final String Function(T) getContact;
  final VoidCallback onTap;

  const AnimatedBusinessCard({
    required this.item,
    required this.getName,
    required this.getLocation,
    required this.getContact,
    required this.onTap,
    super.key,
  });

  @override
  State<AnimatedBusinessCard<T>> createState() => _AnimatedBusinessCardState<T>();
}

class _AnimatedBusinessCardState<T> extends State<AnimatedBusinessCard<T>> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: CustomTheme.animationDuration,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.98).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap();
      },
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Card(
          margin: EdgeInsets.symmetric(vertical: 8.h),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [CustomTheme.cardColor, CustomTheme.cardColor.withOpacity(0.9)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: ListTile(
              contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              title: Text(
                widget.getName(widget.item),
                style: CustomTheme.headline2,
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 4.h),
                  Text(
                    widget.getLocation(widget.item),
                    style: CustomTheme.bodyText2,
                  ),
                  Text(
                    widget.getContact(widget.item),
                    style: CustomTheme.bodyText2,
                  ),
                ],
              ),
              trailing: Icon(
                Icons.arrow_forward_ios,
                color: CustomTheme.primaryColor,
                size: 20.sp,
              ),
            ),
          ),
        ),
      ),
    );
  }
}