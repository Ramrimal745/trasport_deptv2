// import 'package:flutter/material.dart';
//
// void main() {
//   runApp(const MyApp());
// }
//
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return const MaterialApp(
//       debugShowCheckedModeBanner: false,
//       home: DashboardScreen(),
//     );
//   }
// }
//
// /// COLORS
// const primaryColor = Color(0xFFB7643A);
// const bgColor = Color(0xFFF4F6FA);
//
// class DashboardScreen extends StatelessWidget {
//   const DashboardScreen({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: bgColor,
//
//       /// ---------------- APP BAR ----------------
//       appBar: AppBar(
//         backgroundColor: primaryColor,
//         elevation: 0,
//         title: const Text("Dashboard"),
//         centerTitle: true,
//       ),
//
//       body: ListView(
//         padding: const EdgeInsets.all(16),
//         children: [
//
//           /// ---------------- PROFILE CARD ----------------
//           Container(
//             padding: const EdgeInsets.all(16),
//             decoration: BoxDecoration(
//               gradient: const LinearGradient(
//                 colors: [Color(0xFFB7643A), Color(0xFFD28A63)],
//               ),
//               borderRadius: BorderRadius.circular(18),
//             ),
//             child: Row(
//               children: [
//                 const CircleAvatar(
//                   radius: 30,
//                   backgroundImage: NetworkImage(
//                     "https://i.pravatar.cc/300",
//                   ),
//                 ),
//                 const SizedBox(width: 14),
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: const [
//                     Text(
//                       "Vijay Kumar",
//                       style: TextStyle(
//                           color: Colors.white,
//                           fontSize: 18,
//                           fontWeight: FontWeight.bold),
//                     ),
//                     SizedBox(height: 4),
//                     Text(
//                       "Vehicle Inspector",
//                       style: TextStyle(color: Colors.white70),
//                     ),
//                   ],
//                 )
//               ],
//             ),
//           ),
//
//           const SizedBox(height: 22),
//
//           /// ---------------- GRID MENU ----------------
//           GridView.count(
//             crossAxisCount: 2,
//             shrinkWrap: true,
//             physics: const NeverScrollableScrollPhysics(),
//             crossAxisSpacing: 14,
//             mainAxisSpacing: 14,
//             children: [
//
//               dashboardItem(Icons.event_available, "Apply Leave", Colors.green),
//               dashboardItem(Icons.history, "Leave History", Colors.orange),
//               dashboardItem(Icons.access_time, "Attendance", Colors.blue),
//               dashboardItem(Icons.calendar_month, "Schedule", Colors.purple),
//               dashboardItem(Icons.description, "Reports", Colors.red),
//               dashboardItem(Icons.settings, "Settings", Colors.teal),
//             ],
//           ),
//
//           const SizedBox(height: 24),
//
//           /// ---------------- RECENT ACTIVITY ----------------
//           const Text(
//             "Recent Activity",
//             style: TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.bold),
//           ),
//
//           const SizedBox(height: 12),
//
//           activityCard(
//               "Leave Approved",
//               "Your optional leave was approved",
//               Icons.check_circle,
//               Colors.green),
//
//           activityCard(
//               "Meeting Scheduled",
//               "CII Meeting at 10:10 AM",
//               Icons.calendar_today,
//               Colors.blue),
//         ],
//       ),
//     );
//   }
//
//   /// DASHBOARD ITEM
//   static Widget dashboardItem(
//       IconData icon, String title, Color color) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(18),
//         boxShadow: const [
//           BoxShadow(color: Colors.black12, blurRadius: 6)
//         ],
//       ),
//       child: InkWell(
//         borderRadius: BorderRadius.circular(18),
//         onTap: () {},
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             CircleAvatar(
//               radius: 26,
//               backgroundColor: color.withOpacity(.15),
//               child: Icon(icon, color: color, size: 28),
//             ),
//             const SizedBox(height: 10),
//             Text(
//               title,
//               style: const TextStyle(
//                   fontWeight: FontWeight.w600),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   /// ACTIVITY CARD
//   static Widget activityCard(
//       String title,
//       String subtitle,
//       IconData icon,
//       Color color) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 12),
//       padding: const EdgeInsets.all(14),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(14),
//         boxShadow: const [
//           BoxShadow(color: Colors.black12, blurRadius: 4)
//         ],
//       ),
//       child: Row(
//         children: [
//           CircleAvatar(
//             backgroundColor: color.withOpacity(.15),
//             child: Icon(icon, color: color),
//           ),
//           const SizedBox(width: 12),
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(title,
//                   style: const TextStyle(
//                       fontWeight: FontWeight.bold)),
//               const SizedBox(height: 4),
//               Text(subtitle,
//                   style:
//                   const TextStyle(color: Colors.grey)),
//             ],
//           )
//         ],
//       ),
//     );
//   }
// }