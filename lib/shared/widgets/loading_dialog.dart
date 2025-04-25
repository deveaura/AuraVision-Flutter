import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LoadingDialog extends StatelessWidget {
  const LoadingDialog({super.key});

  static Future<void> show(BuildContext context, {Color? color}) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        if (color == null) {
          return const LoadingDialog();
        } else {
          return Container(color: color, child: const LoadingDialog());
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CircularProgressIndicator(
        color: Theme.of(context).colorScheme.primary,
        constraints: BoxConstraints.tight(Size.square(50.r)),
        strokeWidth: 4.sp,
      ),
    );
  }
}
