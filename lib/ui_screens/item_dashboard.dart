import 'package:flutter/material.dart';
import 'package:trasport_dept/api_services/api_Controllers.dart';
import 'package:trasport_dept/utils/global_colors.dart';

class ItemDashboard extends StatelessWidget {
  String image,title;
   ItemDashboard({super.key,required this.image,required this.title});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: AppColors.primarySwatch.shade300,
              spreadRadius: 2,
              blurRadius: 4,
              offset: const Offset(2, 3)
            )
          ]
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.asset("assets/images/$image",width: 90,height: 90,),
            Text(title,style: Theme.of(context).textTheme.titleMedium!.copyWith(
              color: AppColors.primarySwatch
            ),)
          ],
        ),

      ),
    );
  }
}
