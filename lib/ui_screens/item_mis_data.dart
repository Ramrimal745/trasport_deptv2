import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ItemMisData extends StatelessWidget {
  String reason,durationTime;
  String dateTimeInserted;
  Color? color;

   ItemMisData({
     super.key,
     required this.reason,
     required this.durationTime,
     required this.dateTimeInserted,
     required this.color
   });

  @override
  Widget build(BuildContext context) {
    String monthValue="N/A";
    String dayValue="N/A";
    String yearValue="N/A";
    DateTime insertdTime = DateTime.now();
    try {
      insertdTime = DateTime.parse(dateTimeInserted);
      //String insertedDate = DateFormat('yyyy-MM-dd hh:mm:ss').format(insertdTime);
      monthValue = DateFormat('MMM').format(insertdTime);
      dayValue = DateFormat('dd').format(insertdTime);
      yearValue = DateFormat('yyyy').format(insertdTime);
    }catch(e){
      print(e);
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10,horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white54
      ),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(10)
            ),
            child: Padding(
              padding: const EdgeInsets.all(15.0),
              child: Column(
                children: [
                  Text(dayValue??'',style: Theme.of(context).textTheme.titleMedium!.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700
                  ),
                  ),
                  const SizedBox(height: 5,),
                  Text(monthValue??'',style: Theme.of(context).textTheme.titleMedium!.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700
                  ),
                  ),
                  const SizedBox(height: 5,),
                  Text(yearValue??'',style: Theme.of(context).textTheme.titleMedium!.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700
                  ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10,),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(10),
                    bottomRight: Radius.circular(10)
                  ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.shade50,
                    spreadRadius: 2,
                    blurRadius: 5,
                    offset: const Offset(2, 3)
                  )
                ]

              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(reason??"",style: Theme.of(context).textTheme.titleMedium!.copyWith(
                    color: Colors.black,
                    fontWeight: FontWeight.w700
                  ),),
                  const SizedBox(height: 5,),
                  Text(durationTime??""),
                ],
              ),

            ),
          )
        ],
      )
    );
  }



}
