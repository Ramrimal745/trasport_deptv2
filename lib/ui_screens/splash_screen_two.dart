import 'package:flutter/material.dart';
import 'package:trasport_dept/api_services/api_Controllers.dart';
import 'package:trasport_dept/route_helper.dart';

class SplashScreenTwo extends StatefulWidget {
  const SplashScreenTwo({super.key});

  @override
  State<SplashScreenTwo> createState() => _SplashScreenTwoState();
}

class _SplashScreenTwoState extends State<SplashScreenTwo> {
  double? _deviceWidth, _deviceHeight;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () async {
      if (mounted) {
        String mpin = await AppSettings.getData(
            AppSettings.USER_MPIN, SharedPreferenceIOType.STRING);
        if (mpin.isEmpty) {
          Navigator.pushReplacementNamed(context, RouteHelper.verifyUser);
        } else {
          Navigator.pushReplacementNamed(context, RouteHelper.loginWithMPIN);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    _deviceWidth = MediaQuery.of(context).size.width;
    _deviceHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
              child: Image.asset("assets/images/splash_bg.png",fit: BoxFit.fill,)
          )
        ],
       )
      );
  }
}
