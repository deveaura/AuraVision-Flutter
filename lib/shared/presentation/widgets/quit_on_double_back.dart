import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_theme.dart';

class QuitOnDoubleBack extends StatefulWidget {
  const QuitOnDoubleBack({super.key, required this.child});
  final Widget child;

  @override
  State<QuitOnDoubleBack> createState() {
    return _QuitOnDoubleBackState();
  }

  // final Widget child;
}

class _QuitOnDoubleBackState extends State<QuitOnDoubleBack> {
  DateTime? currentBackPressTime;
  bool canPopNow = false;
  int coolDownSeconds = 2;

  void onPopInvokedWithResult(bool didPop, result) {
    DateTime now = DateTime.now();
    if (currentBackPressTime == null ||
        now.difference(currentBackPressTime!) >
            Duration(seconds: coolDownSeconds)) {
      currentBackPressTime = now;
      Fluttertoast.showToast(
        msg: AppStrings.tabAgainToQuit.tr(),
        fontSize: 20.sp,
        fontAsset: AppTheme.assetPath,
        textColor: Theme.of(context).colorScheme.surface,
        backgroundColor: Theme.of(context).colorScheme.onSurface,
        gravity: ToastGravity.TOP,
        toastLength: Toast.LENGTH_LONG,
      );
      Future.delayed(Duration(seconds: coolDownSeconds), () {
        // Disable pop invoke and close the toast after 2s timeout
        setState(() {
          canPopNow = false;
        });
        Fluttertoast.cancel();
      });
      // Ok, let user exit app on the next back press
      setState(() {
        canPopNow = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: canPopNow,
      onPopInvokedWithResult: onPopInvokedWithResult,
      child: widget.child,
    );
  }
}
