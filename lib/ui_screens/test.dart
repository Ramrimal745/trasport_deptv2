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
//       home: LeaveHistoryScreen(),
//     );
//   }
// }
//
// /// COLORS
// const primaryColor = Color(0xFF2E7D32);
// const bgColor = Color(0xFFF5F7FA);
// const titleText = Color(0xFF212121);
// const subtitleText = Color(0xFF757575);
//
// class LeaveHistoryScreen extends StatelessWidget {
//   const LeaveHistoryScreen({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: bgColor,
//
//       appBar: AppBar(
//         title: const Text("Leave History"),
//         centerTitle: true,
//         backgroundColor: primaryColor,
//       ),
//
//       body: ListView(
//         children: [
//
//           /// FILTER CARD
//           Container(
//             margin: const EdgeInsets.all(16),
//             padding: const EdgeInsets.all(16),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(16),
//               boxShadow: const [
//                 BoxShadow(
//                   blurRadius: 6,
//                   color: Colors.black12,
//                 )
//               ],
//             ),
//             child: Column(
//               children: [
//                 Row(
//                   children: const [
//                     Expanded(child: DateField(label: "From Date")),
//                     SizedBox(width: 12),
//                     Expanded(child: DateField(label: "To Date")),
//                   ],
//                 ),
//                 const SizedBox(height: 16),
//
//                 SizedBox(
//                   width: double.infinity,
//                   child: ElevatedButton(
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: primaryColor,
//                       padding:
//                       const EdgeInsets.symmetric(vertical: 14),
//                       shape: RoundedRectangleBorder(
//                         borderRadius:
//                         BorderRadius.circular(12),
//                       ),
//                     ),
//                     onPressed: () {},
//                     child: const Text("Get Data"),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//
//           /// LEAVE LIST
//           leaveCard(
//             color: Colors.green,
//             date: "26\nFeb\n2026",
//             title: "Optional Leave",
//             subtitle: "26-Feb-2026 - 26-Feb-2026",
//           ),
//
//           leaveCard(
//             color: Colors.pink,
//             date: "26\nFeb\n2026",
//             title: "Optional Leave",
//             subtitle: "26-Feb-2026 - 26-Feb-2026",
//           ),
//
//           leaveCard(
//             color: Colors.purple,
//             date: "26\nFeb\n2026",
//             title: "Going Out On Personal Work",
//             subtitle: "15:23 - 16:23",
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// /// DATE FIELD
// class DateField extends StatelessWidget {
//   final String label;
//
//   const DateField({super.key, required this.label});
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(
//           horizontal: 12, vertical: 14),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.grey.shade300),
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(label),
//           const Icon(Icons.calendar_today, size: 18),
//         ],
//       ),
//     );
//   }
// }
//
// /// LEAVE CARD WIDGET
// Widget leaveCard({
//   required Color color,
//   required String date,
//   required String title,
//   required String subtitle,
// }) {
//   return Container(
//     margin:
//     const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//     decoration: BoxDecoration(
//       color: Colors.white,
//       borderRadius: BorderRadius.circular(16),
//       boxShadow: const [
//         BoxShadow(
//           blurRadius: 6,
//           color: Colors.black12,
//         )
//       ],
//     ),
//     child: Row(
//       children: [
//
//         /// DATE BOX
//         Container(
//           width: 80,
//           padding: const EdgeInsets.all(12),
//           decoration: BoxDecoration(
//             gradient: LinearGradient(
//               colors: [
//                 color,
//                 color.withOpacity(0.7),
//               ],
//               begin: Alignment.topCenter,
//               end: Alignment.bottomCenter,
//             ),
//             borderRadius: const BorderRadius.only(
//               topLeft: Radius.circular(16),
//               bottomLeft: Radius.circular(16),
//             ),
//           ),
//           child: Text(
//             date,
//             textAlign: TextAlign.center,
//             style: const TextStyle(
//               color: Colors.white,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//         ),
//
//         /// DETAILS
//         Expanded(
//           child: Padding(
//             padding: const EdgeInsets.all(14),
//             child: Column(
//               crossAxisAlignment:
//               CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   title,
//                   style: const TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.w600,
//                     color: titleText,
//                   ),
//                 ),
//                 const SizedBox(height: 6),
//                 Text(
//                   subtitle,
//                   style: const TextStyle(
//                     color: subtitleText,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ],
//     ),
//   );
// }