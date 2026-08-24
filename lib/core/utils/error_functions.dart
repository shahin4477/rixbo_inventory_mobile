import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../theme/theme_color.dart';

class ErrorFunctions {
  static void showErrorDialog(String message, BuildContext context) {
    final clr = ThemeColor.instance;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: clr.gradientBorderColor,
        title: const Text('An Error Occurred!'),
        content: Text(message, style: const TextStyle(color: Colors.red)),
        actions: <Widget>[
          MaterialButton(
            child: const Text('Okay'),
            onPressed: () {
              Navigator.of(ctx).pop();
            },
          ),
        ],
      ),
    );
  }

  static void showErrorToast(String message) {
    final clr = ThemeColor.instance;
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.TOP,
      timeInSecForIosWeb: 2,
      backgroundColor: clr.joinColor,
      textColor: clr.whiteColor,
      fontSize: 14.0,
    );
  }

  static void showSuccessToast(String message) {
    final clr = ThemeColor.instance;
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.TOP,
      timeInSecForIosWeb: 1,
      backgroundColor: clr.activeTextColor,
      textColor: clr.whiteColor,
      fontSize: 16.0,
    );
  }

  static void showWarningToast(String message) {
    final clr = ThemeColor.instance;
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 1,
      backgroundColor: clr.gradientBorderColor,
      textColor: clr.whiteColor,
      fontSize: 16.0,
    );
  }

  static void showLessWarningToast(String message) {
    final clr = ThemeColor.instance;
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 1,
      backgroundColor: const Color.fromARGB(255, 216, 196, 13),
      textColor: clr.whiteColor,
      fontSize: 16.0,
    );
  }
}
