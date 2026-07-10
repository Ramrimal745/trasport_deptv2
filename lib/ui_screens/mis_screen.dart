import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:trasport_dept/components/CustomMISDateField.dart';
import 'package:trasport_dept/main.dart';
import 'package:trasport_dept/models/mis_resp_model.dart';
import 'package:trasport_dept/providers/AuthProvider.dart';
import 'package:trasport_dept/providers/mis_provider.dart';
import 'package:trasport_dept/ui_screens/item_leave_history.dart';
import 'package:trasport_dept/ui_screens/item_mis_data.dart';
import 'package:trasport_dept/utils/global_colors.dart';


class MisScreen extends StatefulWidget {
  static const String routeName = "/mis";
  const MisScreen({super.key});

  @override
  State<MisScreen> createState() => _MisScreenState();
}

class _MisScreenState extends State<MisScreen> {
  String label = "Select Date";
  TextEditingController fromDateController = TextEditingController();
  TextEditingController toDateController = TextEditingController();
  DateTime? selectedFromDate,selectedToDate;
  late MISProvider provider;
  List<LeaveObject>? list;
  String userId = "";

  @override
  void initState() {
    super.initState();
    fromDateController.text = DateFormat('dd-MMM-yyyy').format(DateTime.now());
    toDateController.text = DateFormat('dd-MMM-yyyy').format(DateTime.now());
    String fromDateValue = convertDateFormat(fromDateController.text);
    String toDateValue = convertDateFormat(toDateController.text);

   userId = context.read<AuthProvider>().loginResp!.employeeDetails!.loginid ?? "";
   print(userId);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Map<String,dynamic> data = {
        "employeeid": userId,
        "fromdate": fromDateValue,
        "todate": toDateValue,
      };
      context.read<MISProvider>().getMISReport(data);
    });

  }

  Future<void> _getMISData() async{
    final inputFormat = DateFormat('dd-MMM-yyyy');
    DateTime fromDateTime = inputFormat.parse(fromDateController.text);
    DateTime toDatetimeObj  = inputFormat.parse(toDateController.text);
    if(fromDateTime.isBefore(toDatetimeObj)
      || fromDateTime.isAtSameMomentAs(toDatetimeObj)
    ){
      String fromDateValue = convertDateFormat(fromDateController.text);
      String toDateValue = convertDateFormat(toDateController.text);
      Map<String,dynamic> data = {
        "employeeid": userId,
        "fromdate": fromDateValue,
        "todate": toDateValue,
      };
      context.read<MISProvider>().getMISReport(data);
    }else{
      showSnack("From date should not be grater than To date");
    }

  }

  void showSnack(String msg, {bool error = true}) {
    scaffoldMessengerKey.currentState!.showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: error ? Colors.red.shade800 : Colors.green.shade800,
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
     provider = context.watch<MISProvider>();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primarySwatch,
        title: Text("Leave History",style: TextStyle(color: Colors.white),),
        centerTitle: true,
        leading: InkWell(
          onTap: (){
            Navigator.pop(context);
          },
            child: Icon(Icons.arrow_back,color: Colors.white,)
        ),
      ),

      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/bg_screen.jpg',
              fit: BoxFit
                  .fill, // makes sure the image fills the entire background
            ),
          ),
          Column(
            children: [
              _dateLayout(),
              Expanded(
                  child: _misListView()
              )

            ],
          )
        ],
      ),
    );
  }

  Widget _misListView() {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    // 2. Check if the list is null or empty safely
    if (provider.misList == null || provider.misList!.isEmpty) {
      return Center(
        child: Text(
          "No Data Found",
          style: Theme.of(context).textTheme.titleMedium!.copyWith(
                color: Colors.brown,
                fontWeight: FontWeight.w700,
              ),
        ),
      );
    }

    return ListView.builder(
        itemCount: provider.misList!.length,
        itemBuilder: (context, index) {
          LeaveObject mData = provider.misList![index];
          print(mData.reason);
          return ItemLeavesHistoryData(
              leaveType: mData.leaveType!,
              noofDays: mData.noOfDays!,
              fromDate: mData.fromDate!,
              toDate: mData.toDate,
              reasonValue: mData.reason,
              leaveAppliedDate: mData.leaveAppliedDate!,
              leaveStatus: mData.leaveStatus,
              leaveStatusFlag: mData.leaveStatusFlag,
              color: pastel(index),
              indexValue: (index + 1)
          );

        });
  }

  Color generateSoftColor(int index) {
    return Color((index * 0xFFFFFF ~/ 10) & 0xFFFFFF).withOpacity(1.0);
  }

  Color pastel(int index) {
    final baseColor = Colors.primaries[index % Colors.primaries.length];
    return baseColor.shade700;
  }


  Widget _dateLayout(){
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10,horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.brown.shade600,
        borderRadius: BorderRadius.circular(10)
      ),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.green, // Your desired background color
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ), // Optional: rounds the corners
            ),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  Expanded(
                    child: Text("From Date",style: Theme.of(context).textTheme.titleMedium!.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w300
                    ),textAlign: TextAlign.center,
                    ),
                  ),
                  // The Vertical Line
                  const VerticalDivider(
                    color: Colors.white, // Line color
                    thickness: 1,        // Line thickness
                    indent: 0,           // Space at the top
                    endIndent: 0,        // Space at the bottom
                  ),
                  Expanded(
                    child: Text("To Date",style: Theme.of(context).textTheme.titleMedium!.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w300
                    ),textAlign: TextAlign.center,),
                  )
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: CustomMISDateField(
                      controller: fromDateController,
                      onTap: ()=>_pickDate(context, fromDateController)
                  ),
                ),
                const SizedBox(width: 10,),
                Expanded(
                  child: CustomMISDateField(
                      controller: toDateController,
                      onTap: ()=>_pickDate(context, toDateController)
                  ),
                )

              ],
            ),
          ),
          const SizedBox(height: 5,),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.green, // Your desired background color
              borderRadius: BorderRadius.only(
                bottomRight: Radius.circular(10),
                bottomLeft: Radius.circular(10),
              ), // Optional: rounds the corners
            ),
            child: TextButton(
                onPressed: (){
                  _getMISData();
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                children: [
                      Text("Get Data",style: Theme.of(context).textTheme.titleMedium!.copyWith(
                        color: Colors.white
                      ),),
                      const SizedBox(width: 5,),
                      Icon(Icons.touch_app,color: Colors.white,)
                    ]
                  )
                ),
          ),
        ],
      ),


    );
  }

  @override
  void dispose(){
    fromDateController.dispose();
    toDateController.dispose();
    super.dispose();
  }



  String convertDateFormat(String inputDateString) {
    // 1. Define the input format
    final inputFormat = DateFormat('dd-MMM-yyyy');
    // 2. Parse the input string into a DateTime object
    DateTime dateTime = inputFormat.parse(inputDateString);
    // 3. Define the output format
    final outputFormat = DateFormat('yyyy-MM-dd');
    // 4. Format the DateTime object into the desired output string
    String outputDateString = outputFormat.format(dateTime);

    return outputDateString;
  }





  Future<void> _pickDate(BuildContext context,TextEditingController dateController) async {
    final DateTime today = DateTime.now();

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: today,
      firstDate: DateTime(2026, 1, 1),
      lastDate: DateTime(2027,12,31),
    );

    if (picked != null) {
      final dateConverted = DateFormat('dd-MMM-yyyy').format(picked);
      dateController.text = dateConverted;
    }
  }
}
