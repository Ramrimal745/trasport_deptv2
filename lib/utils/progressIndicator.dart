import 'package:flutter/material.dart';

import 'package:flutter/material.dart';

void showCustomLoader(BuildContext context) {
  showGeneralDialog(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black26, // Dark background
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (context, animation, secondaryAnimation) {
      return WillPopScope(
        onWillPop: () async => false, // Back press block
        child: Scaffold(
          backgroundColor: Colors.transparent, // Transparent scaffold
          body: Center(
            child: CircularProgressIndicator()
            /*Lottie.asset(
              "assets/jsons/loadData.json",
              height: 180,
              width: 180,
            )*/,
          ),
        ),
      );
    },
  );
}



class LoaderScreen extends StatelessWidget {
  final double? height;

  const LoaderScreen({super.key, this.height});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return WillPopScope(
      onWillPop: () async => false, // Disable back button
      child: Center(
        child: SizedBox(
          height: height ?? 60,
         // width: height ?? 120,
          child:CircularProgressIndicator() /*Lottie.asset(
            "assets/jsons/loadData.json",
            fit: BoxFit.contain,
          ),*/
        ),
      ),
    );
  }
}
