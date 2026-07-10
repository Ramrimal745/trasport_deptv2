import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:intl/intl.dart';
import 'package:trasport_dept/api_services/api_Controllers.dart';
import 'package:trasport_dept/components/ConfirmationDialog.dart';
import 'package:trasport_dept/models/common_response.dart';
import 'package:trasport_dept/models/mis_resp_model.dart';
import 'package:trasport_dept/providers/AuthProvider.dart';
import 'package:trasport_dept/providers/leave_approval_provider.dart';
import 'package:provider/provider.dart';

class ItemInfinetScroll extends StatelessWidget {
  Color? color;
  MIS itemObject;
  int indexValue =0;

 final Function(MIS item,bool isAccept) onAcceptOrReject;

  ItemInfinetScroll({
     super.key,
     required this.indexValue,
     required this.itemObject,
     required this.color,
     required this.onAcceptOrReject,
   });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10,horizontal: 10),
      decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
                color: Colors.grey.shade50,
                spreadRadius: 2,
                blurRadius: 5,
                offset: const Offset(2, 3)
            )
          ]
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Container(
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(indexValue.toString(),style: TextTheme.of(context).titleMedium!.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700
                ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(top: 5,bottom: 5,right: 5),
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildRow(context,"Emp ID","${itemObject.employee_id}",1),
                  _buildRow(context,"No. of Days","${itemObject.no_of_days}",2),
                  _buildRow(context,"From Date","${itemObject.from_date}",5),
                  _buildRow(context,"To Date","${itemObject.to_date}",6),
                  _buildRow(context,"Reason",itemObject.reason??"N/A",7),
                ],
              ),
            ),
          ),
        ],
      )
    );
  }

  Widget _buildRow(
      BuildContext context,
      String key,
      String value,
      int index
      ){
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: index.isEven
            ? Colors.grey.shade300
            : Colors.white54,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 3,
            child: Text(key,style: TextTheme.of(context).titleSmall!.copyWith(
              color: Colors.black,
              fontWeight: FontWeight.w400
            ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(":",style: TextTheme.of(context).titleSmall!.copyWith(
                color: Colors.black,
                fontWeight: FontWeight.bold
            ),
            ),
          ),
          Expanded(
            flex: 6,
            child: Text(value,style: TextTheme.of(context).titleSmall!.copyWith(
                color: Colors.black,
                fontWeight: FontWeight.bold
            ),
            ),
          ),

        ],

      ),
    );
  }

  Widget _buttonsRow(){
    return Row(
      children: [
        ElevatedButton(
           style: ElevatedButton.styleFrom(
             backgroundColor: Colors.redAccent,
             foregroundColor: Colors.white,
             shape: RoundedRectangleBorder(
               borderRadius: BorderRadius.circular(10)
             )
           ),
            onPressed: () async{
              onAcceptOrReject(itemObject,false);
            },
            child: Text("Reject")),
        Spacer(),
        ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)
                )
            ),
            onPressed: () async{
              onAcceptOrReject(itemObject,true);
              },
            child: Text("Approve")
        ),
      ],

    );
  }







}
