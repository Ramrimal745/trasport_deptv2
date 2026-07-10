import 'package:flutter/material.dart';
import 'package:trasport_dept/api_services/api_Controllers.dart';
import 'package:trasport_dept/route_helper.dart';
import 'package:trasport_dept/utils/global_colors.dart';

class SplashScreenThree extends StatefulWidget {
  const SplashScreenThree({super.key});

  @override
  State<SplashScreenThree> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreenThree> {

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3),() async{
      if(mounted) {
        String mpin = await AppSettings.getData(AppSettings.USER_MPIN, SharedPreferenceIOType.STRING);
        if(mpin.isEmpty){
          Navigator.pushReplacementNamed(context, RouteHelper.verifyUser);
        }else{
          Navigator.pushReplacementNamed(context, RouteHelper.loginWithMPIN);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: AppColors.primaryColor,
      body: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  'assets/images/telangan.png',
                  fit: BoxFit.cover,
                ),
              ),

            ],
          )
        )
      );
        /*Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xffc26737),
                Color(0xffe58b58),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            image: DecorationImage(image: AssetImage("assets/images/telangan.png"),fit: BoxFit.cover),
          ),*/
         /* child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withOpacity(0.8),
                ],
              ),
              )
          ),*/
      /*),

    );*/
  }

}
