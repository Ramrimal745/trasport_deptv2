import 'package:flutter/material.dart';
import 'package:flutter_searchable_dropdown/flutter_searchable_dropdown.dart';
import 'package:http/http.dart';
import 'package:intl/intl.dart';
import 'package:trasport_dept/api_services/api_Controllers.dart';
import 'package:trasport_dept/components/ConfirmationDialog.dart';
import 'package:trasport_dept/components/CustomDropdown.dart';
import 'package:trasport_dept/models/common_response.dart';
import 'package:trasport_dept/models/incharge_resp.dart';

import 'package:trasport_dept/models/mis_resp_model.dart';
import 'package:trasport_dept/providers/AuthProvider.dart';
import 'package:trasport_dept/providers/leave_approval_provider.dart';
import 'package:provider/provider.dart';
import 'package:trasport_dept/utils/styles.dart' as AppTextStyle;

class ItemLeaveApproval extends StatefulWidget {
  Color? color;
  LeaveObject itemObject;
  int indexValue = 0;
  final Function(LeaveObject item, bool isAccept) onAcceptOrReject;

  ItemLeaveApproval({
    super.key,
    required this.indexValue,
    required this.itemObject,
    required this.color,
    required this.onAcceptOrReject,
  });

  @override
  State<ItemLeaveApproval> createState() => _ItemLeaveApprovalState();
}

class _ItemLeaveApprovalState extends State<ItemLeaveApproval> {
  late AuthProvider authProvider;

  // List<InchargeEmployee>? inchargeEMPList=[
  //   InchargeEmployee(employeeId:"0", employeeName: "Select In Charge Employee"),
  //   InchargeEmployee(employeeId:"1", employeeName: "Employee 1"),
  //   InchargeEmployee(employeeId:"2", employeeName: "Employee 2"),
  // ];

  List<InchargeEmployee> inchargeEMPList = [];

  String selectedInchargeEmployee = "Select In Charge Employee";
  String selectedInchargeEmployeeID = "0";

  @override
  Widget build(BuildContext context) {
    authProvider = Provider.of<AuthProvider>(context, listen: false);
    //inchargeEMPList = List.from(authProvider.inchargeEmpList!);

    inchargeEMPList = [
      InchargeEmployee(
        employeeId: "0",
        employeeName: "Select In Charge Employee",
      ),
      ...authProvider.inchargeEmpList!
          .where((e) => e.employeeId != widget.itemObject.employeeID)
          .toList(),
    ];

    // set default selected value
    // if (widget.itemObject.selectedInchargeEmployee == null ||
    //     widget.itemObject.selectedInchargeEmployee!.isEmpty) {
    //
    //   widget.itemObject.selectedInchargeEmployee =
    //   "Select In Charge Employee";
    //
    //   widget.itemObject.selectedInchargeEmployeeID = "0";
    // }

    return Container(
        margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        decoration: BoxDecoration(
            color: widget.color,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                  color: Colors.grey.shade50,
                  spreadRadius: 2,
                  blurRadius: 5,
                  offset: const Offset(2, 3))
            ]),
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
                  child: Text(
                    widget.indexValue.toString(),
                    style: TextTheme.of(context).titleMedium!.copyWith(
                        color: Colors.white, fontWeight: FontWeight.w700),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Container(
                margin: const EdgeInsets.only(top: 5, bottom: 5, right: 5),
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildRow(context, "Emp ID",
                        "${widget.itemObject.employeeID}", 1),
                    _buildRow(context, "Emp Name",
                        "${widget.itemObject.employeeName}", 2),
                    _buildRow(context, "Leave Type",
                        "${widget.itemObject.leaveType}", 3),
                    _buildRow(context, "No. of Days",
                        "${widget.itemObject.noOfDays}", 4),
                    _buildRow(context, "From Date",
                        "${widget.itemObject.fromDate}", 5),
                    _buildRow(
                        context, "To Date", "${widget.itemObject.toDate}", 6),
                    _buildRow(context, "Reason",
                        widget.itemObject.reason ?? "N/A", 7),
                    _buildRow(context, "Status",
                        "${widget.itemObject.leaveStatus}", 8),
                    const SizedBox(
                      height: 5,
                    ),
                    _inchargeEmpDropDown(),
                    const SizedBox(
                      height: 5,
                    ),
                    Visibility(
                        visible:
                            (widget.itemObject.leaveStatusFlag!.isNotEmpty &&
                                    widget.itemObject.leaveStatusFlag == "P")
                                ? true
                                : false,
                        child: _buttonsRow())
                  ],
                ),
              ),
            ),
          ],
        ));
  }

  Widget _inchargeEmpDropDown() {
    return _buildDropdownField<String>(
      value: (widget.itemObject.selectedInchargeEmployee == null ||
              widget.itemObject.selectedInchargeEmployee!.isEmpty)
          ? null
          : widget.itemObject.selectedInchargeEmployee,
      hint: 'Select In Charge Employee',
      labelText: 'Select In Charge Employee',
      icon: Icons.person,
      items: authProvider.inchargeEmpList!
          .where(
        (e) => e.employeeId != widget.itemObject.employeeID,
      )
          .map<DropdownMenuItem<String>>((employee) {
        return DropdownMenuItem<String>(
          value: employee.employeeName,
          child: Text(employee.employeeName ?? ""),
        );
      }).toList(),
      onChanged: (String? newValue) {
        setState(() {
          if (newValue == null || newValue.isEmpty) {
            widget.itemObject.selectedInchargeEmployee = "";

            widget.itemObject.selectedInchargeEmployeeID = "";

            return;
          }

          final selectedEmployee = authProvider.inchargeEmpList!.firstWhere(
            (employee) => employee.employeeName == newValue,
            orElse: () => InchargeEmployee(
              employeeId: "",
              employeeName: "",
            ),
          );

          widget.itemObject.selectedInchargeEmployee =
              selectedEmployee.employeeName ?? "";

          widget.itemObject.selectedInchargeEmployeeID =
              selectedEmployee.employeeId ?? "";
        });
      },
    );
  }

  Widget _buildDropdownField<T>({
    required T? value,
    required String hint,
    required String labelText,
    required IconData icon,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
    String? Function(T?)? validator,
  }) {
    return FormField<T>(
      validator: validator,
      initialValue: value,
      builder: (FormFieldState<T> state) {
        return Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              hint,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.indigo.shade900,
              ),
            ),
            const SizedBox(height: 6),
            InputDecorator(
              decoration: InputDecoration(
                prefixIcon: Icon(icon),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
                errorText: state.errorText,
                contentPadding: const EdgeInsets.all(4),
              ),
              isEmpty: state.value == null,
              child: SearchableDropdown.single(
                hint: Text(
                  "Select In Charge Employee",
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                  ),
                ),
                value: value,
                items: items,
                isExpanded: true,
                onChanged: (T? newValue) {
                  state.didChange(newValue);

                  onChanged(newValue);
                },
                icon: Icon(
                  Icons.arrow_drop_down,
                  color: Colors.indigo.shade700,
                ),
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.black87,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildRow(BuildContext context, String key, String value, int index) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: index.isEven ? Colors.grey.shade300 : Colors.white54,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 3,
            child: Text(
              key,
              style: TextTheme.of(context)
                  .titleSmall!
                  .copyWith(color: Colors.black, fontWeight: FontWeight.w400),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              ":",
              style: TextTheme.of(context)
                  .titleSmall!
                  .copyWith(color: Colors.black, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            flex: 6,
            child: Text(
              value,
              style: TextTheme.of(context)
                  .titleSmall!
                  .copyWith(color: Colors.black, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buttonsRow() {
    return Row(
      children: [
        ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            // onPressed: () async{
            //   widget.onAcceptOrReject(widget.itemObject,false);
            // },

            onPressed: () async {
              widget.onAcceptOrReject(
                widget.itemObject,
                false,
              );
            },
            child: Text("Reject")),
        Spacer(),
        ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),

            onPressed: () async {
              if (widget.itemObject.selectedInchargeEmployeeID == null ||
                  widget.itemObject.selectedInchargeEmployeeID!.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Please Select In Charge Employee"),
                  ),
                );

                return;
              }

              widget.onAcceptOrReject(
                widget.itemObject,
                true,
              );
            },
            child: Text("Approve")),
      ],
    );
  }
}
