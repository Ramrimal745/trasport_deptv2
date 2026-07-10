import 'package:flutter/material.dart';
import 'package:trasport_dept/api_services/api_Controllers.dart';
import 'package:trasport_dept/route_helper.dart';
import 'package:trasport_dept/utils/global_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3),() async{
      if(mounted) {
        String mpin = await AppSettings.getData(AppSettings.USER_MPIN, SharedPreferenceIOType.STRING);
        if(mpin.isEmpty){
          Navigator.pushNamed(context, RouteHelper.verifyUser);
        }else{
          Navigator.pushNamed(context, RouteHelper.loginWithMPIN);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryColor,
      body: Stack(
        children: [
          Container(
            alignment: Alignment.center,
            child: Image.asset("assets/images/telangan.png"),
          ),
          Container(
            alignment: Alignment.bottomCenter,
            child: Image.asset("assets/images/road_one.png",fit: BoxFit.cover,),
          ),
        ],
      ),
    );
  }

}
