import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:upgrader/upgrader.dart';

class AppUpgradeAlert extends UpgradeAlert {
  AppUpgradeAlert({
    super.key,
    super.child,
    super.upgrader,
    super.showIgnore,
    super.dialogStyle,
    super.showLater,
    super.shouldPopScope,
  });

  @override
  UpgradeAlertState createState() => _MyUpgradeAlertState();
}

class _MyUpgradeAlertState extends UpgradeAlertState {
  @override
  Widget button({
    required BuildContext context,
    required bool cupertino,
    bool isDefaultAction = false,
    void Function()? onPressed,
    String? text,
  }) {
    return cupertino
        ? CupertinoDialogAction(
            textStyle: widget.cupertinoButtonTextStyle,
            onPressed: onPressed,
            child: Text(text ?? ''))
        : TextButton(
            onPressed: onPressed,
            child: Text(
              text ?? '',
              style: const TextStyle(
                color: Colors.black,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ));
  }
}
