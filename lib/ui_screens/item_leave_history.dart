import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:trasport_dept/utils/global_colors.dart';

class ItemLeavesHistoryData extends StatelessWidget {
  String leaveType,noofDays;
  String leaveAppliedDate;
  String? fromDate,toDate;
  String? reasonValue;
  Color? color;
  String? monthValue;
  int indexValue;
  String? leaveStatus;
  String? leaveStatusFlag;

  ItemLeavesHistoryData({
    super.key,
    required this.leaveType,
    required this.noofDays,
    required this.fromDate,
    required this.toDate,
    required this.reasonValue,
    required this.leaveAppliedDate,
    required this.leaveStatus,
    required this.leaveStatusFlag,
    required this.color,
    required this.indexValue
  });

  @override
  Widget build(BuildContext context) {
    return Container(
        margin: const EdgeInsets.symmetric(vertical: 10,horizontal: 10),
        decoration: BoxDecoration(
            color: Colors.white54,
            borderRadius: BorderRadius.circular(10),
          boxShadow: [ // List of shadows
            BoxShadow(
              color: Colors.grey.shade400, // Shadow color and transparency
              spreadRadius: 5,
              blurRadius: 7,
              offset: Offset(0, 3), // X, Y offset of the shadow
            ),
          ],
        ),
        child: IntrinsicHeight(
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.only(bottomLeft: Radius.circular(10),
                        topLeft: Radius.circular(10)),
                  gradient: LinearGradient(
                    colors: [
                      color!,
                      color!, // 30% opacity
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                ),
                alignment: Alignment.center,
                child: Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Text(indexValue.toString()??'',style: Theme.of(context).textTheme.titleMedium!.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700
                  ),
                  ),
                ),
              ),
              Expanded(
                child: Container(
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildRow(context, "Leave Type : ", leaveType ?? "", 1),
                        _buildRow(context,  "No of Days : ", noofDays ?? "", 2),
                        _buildRow(context,  "From Date: ", fromDate ?? "",3),
                        _buildRow(context, "To Date: ", toDate ?? "",4),

                        Visibility(
                          visible: reasonValue != null && reasonValue!.isNotEmpty,
                          child: _buildRow(context, "Reason : ",reasonValue ?? "",5),
                        ),
                        _buildStatusRow(context,leaveStatusFlag, "Status: ", leaveStatus ?? "",6),

                      ],
                    )

                ),
              )
            ],
          ),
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
      width: double.infinity,
      decoration: BoxDecoration(
        color: index.isEven
            ? Colors.grey.shade300
            : Colors.white54,
      ),
      child: RichText(
        text: TextSpan(
          text: key,
          style: Theme.of(context).textTheme.titleMedium!.copyWith(
            color: Colors.black,
            fontWeight: FontWeight.w700,
          ),
          children: [
            TextSpan(
              text: value,
              style: const TextStyle(
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusRow(
      BuildContext context,
      String? statusFlag,
      String key,
      String value,
      int index
      ){
    Color mStatusColor = Colors.black;
    switch(statusFlag){
      case "R":
        mStatusColor = AppColors.primaryColor;
        break;
      case "A":
        mStatusColor = AppColors.secondaryColor;
        break;
    }
    return Container(
      padding: const EdgeInsets.all(5),
      width: double.infinity,
      decoration: BoxDecoration(
        color: index.isEven
            ? Colors.grey.shade300
            : Colors.white54,
      ),
      child: Row(
        children: [
          Text("Status : ",style: Theme.of(context).textTheme.titleMedium!.copyWith(
            color: Colors.black,
            fontWeight: FontWeight.w700,
          )),
          Expanded( // This forces the child to take only the remaining space
            child: Text(
              value,
              style: Theme.of(context).textTheme.titleMedium!.copyWith(
                color: mStatusColor,
                fontWeight: FontWeight.w400,
              ),
              softWrap: true, // Allows text to move to the next line
            ),
          ),

        ],
      )
    );
  }
}
