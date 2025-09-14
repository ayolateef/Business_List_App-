import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme.dart';


class BusinessCard<T> extends StatelessWidget {
  final T item;
  final String Function(T) getName;
  final String Function(T) getLocation;
  final String Function(T) getContact;
  final VoidCallback? onTap;

  const BusinessCard({
    super.key,
    required this.item,
    required this.getName,
    required this.getLocation,
    required this.getContact,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      elevation: 1.5,
      color: CustomTheme.backgroundColor,
      child: ListTile(
        title: Text(
          getName(item),
          style: CustomTheme.headline2,
        ),
        subtitle: Text(
          '${getLocation(item)}\n${getContact(item)}',
          style: CustomTheme.bodyText2,
        ),
        onTap: onTap,
      ),
    );
  }
}