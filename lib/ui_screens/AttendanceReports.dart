
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/attendance_report_provider.dart';
import '../utils/global_colors.dart';

class Attendancereports extends StatefulWidget {
  const Attendancereports({super.key});

  @override
  State<Attendancereports> createState() =>
      _AttendancereportsState();
}

class _AttendancereportsState
    extends State<Attendancereports> {
  final TextEditingController dateController =
  TextEditingController();
  final TextEditingController searchController =
  TextEditingController();
  DateTime selectedDate = DateTime.now();
  List filteredList = [];

  @override
  void initState() {
    super.initState();
    dateController.text =
        DateFormat("dd/MM/yyyy")
            .format(selectedDate);
    WidgetsBinding.instance
        .addPostFrameCallback((_) {
      getAttendanceReport();
    });
    searchController.addListener(() {
      filterEmployees();
    });
  }

  // Future<void> getAttendanceReport() async {
  //   final provider =
  //   context.read<AttendanceReportProvider>();
  //   await provider.getAttendanceReport(
  //     {
  //       "report_date":
  //       DateFormat("dd/MM/yyyy")
  //           .format(selectedDate),
  //     },
  //   );
  //   filteredList = provider.attendanceList;
  //   setState(() {});
  // }




  /// new :-



  Future<void> getAttendanceReport() async {
    final provider =
    context.read<AttendanceReportProvider>();

    await provider.getAttendanceReport(
      {
        "report_date":
        DateFormat("dd/MM/yyyy")
            .format(selectedDate),
      },
    );

    // ✅ Reset filtered list with new data
    filteredList = provider.attendanceList;

    setState(() {});
  }

  void filterEmployees() {
    final provider =
    context.read<AttendanceReportProvider>();
    String query =
    searchController.text
        .trim()
        .toLowerCase();

    if (query.isEmpty) {
      filteredList =
          provider.attendanceList;
    } else {
      filteredList =
          provider.attendanceList
              .where((item) {
            final name = item.employeeName?.toLowerCase() ?? "";
            final empId = item.employeeId?.toLowerCase() ?? "";
            return name.contains(query) || empId.contains(query);
          }).toList();
    }

    setState(() {});
  }

  // Future<void> pickDate() async {
  //   DateTime? picked =
  //   await showDatePicker(
  //     context: context,
  //     initialDate: selectedDate,
  //     firstDate: DateTime(2025),
  //     lastDate: DateTime(2030),
  //   );
  //
  //   if (picked != null) {
  //     setState(() {
  //       selectedDate = picked;
  //       dateController.text = DateFormat("dd/MM/yyyy").format(picked);
  //     });
  //     getAttendanceReport();
  //   }
  // }

/// change date :-
  Future<void> pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
        dateController.text =
            DateFormat("dd/MM/yyyy").format(picked);

        // ✅ Clear search text when date changes
        searchController.clear();
      });

      getAttendanceReport();
    }
  }






  Color getIndicatorColor(String? value) {
    switch (value) {
      case "Green":
        return Colors.green;
      case "Orange":
        return Colors.orange;
      case "Red":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Color getIndicatorBgColor(String? value) {
    switch (value) {
      case "Green":
        return Colors.green.shade50;
      case "Orange":
        return Colors.orange.shade50;
      case "Red":
        return Colors.red.shade50;
      default:
        return Colors.grey.shade100;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
      const Color(0xffF5F7FB),

      appBar: AppBar(
        backgroundColor:
        AppColors.primarySwatch,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Attendance Report",
          style: TextStyle(
            color: Colors.white,
          ),
        ),

        leading: InkWell(
          onTap: () {
            Navigator.pop(context);
          },

          child: const Icon(
            Icons.arrow_back,
            color: Colors.white,
          ),
        ),
      ),

      body:
      Consumer<AttendanceReportProvider>(
        builder:
            (context, provider, child) {

          return Column(
            children: [
              Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),

                child: Column(
                  children: [

                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller:
                            dateController,
                            readOnly: true,
                            onTap: pickDate,
                            decoration:
                            InputDecoration(
                              filled: true,
                              fillColor: Colors.grey.shade100,
                              hintText: "Select Date",
                              prefixIcon:
                              Icon(
                                Icons.calendar_month_rounded,
                                color: AppColors.primarySwatch,
                              ),

                              contentPadding:
                              const EdgeInsets.symmetric(
                                vertical: 12,
                              ),

                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 10),
                        InkWell(
                          onTap: getAttendanceReport,
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.all(13),
                            decoration: BoxDecoration(
                              color: AppColors.primarySwatch,
                              borderRadius: BorderRadius.circular(14),
                            ),

                            child:
                            const Icon(
                              Icons.search_rounded,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    TextFormField(
                      controller: searchController,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor:
                        Colors.grey.shade100,
                        hintText: "Search Employee Name / ID",
                        prefixIcon: const Icon(Icons.search,),

                        suffixIcon: searchController.text.isNotEmpty ?
                        IconButton(
                          onPressed: () {
                            searchController.clear();
                            filterEmployees();
                          },
                          icon: const Icon(Icons.close,),
                        )
                            : null,

                        contentPadding:
                        const EdgeInsets.symmetric(
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding:
                const EdgeInsets.symmetric(horizontal: 14),

                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration:
                      BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: Colors.orange.shade200,
                        ),
                      ),

                      child: Row(
                        children: [
                          Icon(
                            Icons.groups_rounded,
                            size: 16,
                            color: Colors.orange.shade700,
                          ),

                          const SizedBox(
                              width: 6),
                          Text(
                            "Total Count : ${filteredList.length}",
                            style: TextStyle(
                              color: Colors.orange.shade800,
                              fontWeight:
                              FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              if (provider.isLoading)
                const Expanded(
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                )

              else if (filteredList.isEmpty)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment:
                      MainAxisAlignment.center,

                      children: [
                        Icon(
                          Icons.groups_rounded,
                          size: 65,
                          color:
                          Colors.grey.shade400,
                        ),

                        const SizedBox(height: 10),

                        Text(
                          "No Data Found",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight:
                            FontWeight.w600,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                )

              else
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 18),
                    itemCount: filteredList.length,
                    itemBuilder: (context, index) {
                      final item = filteredList[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration:
                        BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              getIndicatorBgColor(item.indicator),
                              Colors.white,
                            ],
                          ),

                          borderRadius: BorderRadius.circular(16),

                          border: Border.all(color:
                          getIndicatorColor(item.indicator).withOpacity(0.20),
                            width: 1,
                          ),

                          boxShadow: [
                            BoxShadow(
                              color: getIndicatorColor(item.indicator).withOpacity(0.06),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),

                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),

                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    getIndicatorColor(item.indicator),
                                    getIndicatorColor(item.indicator).withOpacity(0.75),
                                  ],
                                ),

                                borderRadius: const BorderRadius.only(topLeft:
                                  Radius.circular(16),
                                  topRight: Radius.circular(16),
                                ),
                              ),

                              child: Row(
                                children: [
                                  Container(
                                    height: 34,
                                    width: 34,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.20),
                                      shape: BoxShape.circle,
                                    ),

                                    child: Text("${index + 1}",
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(width: 10),

                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.employeeName ?? "",
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),

                                        const SizedBox(height: 2),
                                        Text("ID : ${item.employeeId}",
                                          style: TextStyle(
                                            color: Colors.white.withOpacity(0.9),
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            Padding(
                              padding: const EdgeInsets.all(8),

                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: detailsWidget(
                                          Icons.login_rounded,
                                          "In Time",
                                          item.intimedate?.isEmpty == true ? "-" : item.intimedate ?? "-",
                                        ),
                                      ),

                                      Expanded(
                                        child:
                                        detailsWidget(
                                          Icons.logout_rounded,
                                          "Out Time",
                                          item.outtimedate?.isEmpty == true ? "-" : item.outtimedate ?? "-",
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 8),

                                  Row(
                                    children: [
                                      Expanded(
                                        child: detailsWidget(
                                          Icons.access_time_filled_rounded, "At Office(Hrs)",
                                          item.atoffice?.isEmpty == true ? "-" : item.atoffice ?? "-",
                                        ),
                                      ),

                                      Expanded(
                                        child:
                                        detailsWidget(
                                          Icons.coffee_rounded, "Break",
                                          item.atbreak?.isEmpty == true ? "-" : item.atbreak ?? "-",
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }


  Widget detailsWidget(
      IconData icon,
      String title,
      String value,
      ) {

    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),

        boxShadow: [BoxShadow(
          color: Colors.black.withOpacity(0.03),
          blurRadius: 4,
          offset: const Offset(0, 2),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: AppColors.primarySwatch.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(8),
                ),

                child: Icon(
                  icon,
                  size: 14,
                  color: AppColors.primarySwatch,
                ),
              ),

              const SizedBox(width: 6),

              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}