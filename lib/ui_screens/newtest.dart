import 'package:flutter/material.dart';

class LeaveHistoryScreen extends StatelessWidget {
  const LeaveHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Leave History"),
        centerTitle: true,
        backgroundColor: const Color(0xffb35a2d),
      ),
      body: Column(
        children: [

          /// FILTER CARD
          Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [

                Row(
                  children: [
                    Expanded(child: dateBox("10-Mar-2026")),
                    const SizedBox(width: 10),
                    Expanded(child: dateBox("28-Mar-2026")),
                  ],
                ),

                const SizedBox(height: 15),

                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.green,
                    minimumSize: const Size(double.infinity, 45),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {},
                  icon: const Icon(Icons.search),
                  label: const Text("Get Data"),
                )
              ],
            ),
          ),

          /// LIST
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: 5,
              itemBuilder: (context, index) {
                return leaveCard(index + 1);
              },
            ),
          ),
        ],
      ),
    );
  }

  /// DATE BOX
  Widget dateBox(String date) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(date, style: const TextStyle(fontSize: 15)),
          const Icon(Icons.calendar_today, size: 18),
        ],
      ),
    );
  }

  /// LEAVE CARD
  Widget leaveCard(int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300,
            blurRadius: 6,
            offset: const Offset(0, 3),
          )
        ],
      ),
      child: Row(
        children: [

          /// COLOR BAR
          Container(
            width: 6,
            height: 110,
            decoration: BoxDecoration(
              color: Colors.primaries[index],
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(14),
                bottomLeft: Radius.circular(14),
              ),
            ),
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Casual Leave",
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      CircleAvatar(
                        radius: 12,
                        child: Text("$index",
                            style: const TextStyle(fontSize: 12)),
                      )
                    ],
                  ),

                  const SizedBox(height: 8),

                  Row(
                    children: const [
                      Icon(Icons.calendar_month, size: 16),
                      SizedBox(width: 5),
                      Text("11/03/2026"),
                    ],
                  ),

                  const SizedBox(height: 5),

                  Row(
                    children: const [
                      Icon(Icons.timelapse, size: 16),
                      SizedBox(width: 5),
                      Text("1 Day"),
                    ],
                  ),

                  const SizedBox(height: 5),

                  const Text(
                    "Reason : Testing leave request",
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}