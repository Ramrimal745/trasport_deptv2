import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:local_auth/local_auth.dart';
import 'package:provider/provider.dart';
import 'package:trasport_dept/api_services/api_Controllers.dart';
import 'package:trasport_dept/components/ConfirmationDialog.dart';
import 'package:trasport_dept/main.dart';
import 'package:trasport_dept/providers/AuthProvider.dart';
import 'package:trasport_dept/providers/profile_image_provider.dart';
import 'package:trasport_dept/route_helper.dart';
import 'package:trasport_dept/utils/global_colors.dart';

import '../utils/LocalAuthApi.dart';

class SettigsScreen extends StatefulWidget {
  const SettigsScreen({super.key});

  @override
  State<SettigsScreen> createState() => _SettigsScreenState();
}

class _SettigsScreenState extends State<SettigsScreen> {
  late AuthProvider mAuthProvider;
  File? profileImageFile;
  late ProfileProvider profilePicProvider;

  static const int maxFileSizeMB = 5;
  static const List<String> allowedExtensions = ['pdf', 'jpg', 'jpeg', 'png'];

  bool isFileSizeValid(File file) {
    final int bytes = file.lengthSync();
    final double sizeMB = bytes / (1024 * 1024);
    return sizeMB <= maxFileSizeMB;
  }

  @override
  Widget build(BuildContext context) {
    profilePicProvider = context.read<ProfileProvider>();
    final LocalAuthentication biometricAuth = LocalAuthentication();
    mAuthProvider = Provider.of<AuthProvider>(context,listen: false);

    return SafeArea(
      bottom: true,
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0, // No
            title: Text("Settings",style: TextStyle(color: AppColors.primarySwatch),),
            centerTitle: true,
          ),
          body: Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  image: DecorationImage(
                      image: AssetImage("assets/images/bg_screen.jpg"),
                      fit: BoxFit.cover),
                ),
              ),
              Column(
                children: [
                  SizedBox(
                    height:
                    MediaQuery.of(context).padding.top + kToolbarHeight + 10,
                  ),
                  _profileDetails(),
                  const SizedBox(height: 40),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Column(children: [
                      _buildSettingsButton(
                        context,
                        "Biometric Auth",
                        Icons.fingerprint,
                        const Color(0xFFF06263),
                        () async {
                          bool isDeviceSupported = await biometricAuth.isDeviceSupported();
                          final isAvailable = await LocalAuthApi.hasBiometrics();
                          print("canCheckBiometrics: $isAvailable");
                          print("isDeviceSupported: $isDeviceSupported");
                          if(isDeviceSupported){
                            if(isAvailable){
                              Navigator.pushNamed(context, RouteHelper.biometric_screen);
                            }else{
                              showSnack("Biometric Authentication not available");
                            }
                          }else{
                            showSnack("Biometric Authentication not Supported by Device");
                          }
                        },
                      ),
                      const SizedBox(height: 20),
                      _buildSettingsButton(
                        context,
                        'Change MPIN',
                        Icons.fingerprint,
                        const Color(0xFF4AC4EE),
                            () async {
                          Navigator.pushReplacementNamed(context, RouteHelper.createMPIN);

                        },
                      ),
                      const SizedBox(height: 20),
                      _buildSettingsButton(
                        context,
                        'Logout',
                        Icons.logout,
                        const Color(0xFFF29B4F),
                            () async {
                          AppSettings.clearSharedPrefValue();
                          Navigator.pushNamedAndRemoveUntil(context, RouteHelper.verifyUser, (route) => false);
                        },
                      ),
                    ]
                    ),

                  ),

                  const Spacer(), // Pushes the bottom text to the bottom
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20.0),
                    child: RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.black54,
                        ),
                        children: [
                          const TextSpan(text: 'Designed & Developed By '),
                          TextSpan(
                            text: 'APTOnline',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color:
                              Colors.blue[800], // Darker blue for APTOnline
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                ],
              )

            ],
          ),


        )
    );
  }

  void showSnack(String msg, {bool error = true}) {
    scaffoldMessengerKey.currentState!.showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: error ? Colors.red.shade800 : Colors.green.shade800,
      ),
    );
  }



  Widget _profileDetails(){
    return Center(
      child: Column(
        children: [
          InkWell(
            // onTap: (){
            //   pickDocumentFile(context);
            // },
            child: Stack(
                children: [
                  Consumer<ProfileProvider>(
                    builder: (context,mProfileImageProvider,child) {
                      return CircleAvatar(
                        radius: 40,
                        backgroundImage: mProfileImageProvider.profileImage != null
                            ? FileImage(mProfileImageProvider.profileImage!) as ImageProvider
                            : AssetImage("assets/images/user.png"),
                      );
                    }
                  ),
                  Positioned(
                    bottom: 0,
                      right: 0,
                      child: Icon(Icons.edit,color: AppColors.primarySwatch,)
                  ),
                ]
            ),
          ),
          Text(mAuthProvider.loginResp!.employeeDetails!.employeename!
            ,style: Theme.of(context).textTheme.titleMedium!.copyWith(
            color: AppColors.primaryTextBlueColor
          ),),
          Text("Emp ID: "+mAuthProvider.loginResp!.employeeDetails!.loginid!,style: Theme.of(context).textTheme.titleMedium!.copyWith(
              color: AppColors.primarySwatch
          ),)
        ],

      ),
    );
  }

  Future<void> pickDocumentFile(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              /// 📸 Camera
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text("Camera"),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  await Future.delayed(const Duration(milliseconds: 200));
                  if (!mounted) return;

                  final XFile? image = await ImagePicker().pickImage(
                    source: ImageSource.camera,
                    imageQuality: 85,
                  );

                  if (image == null) {
                    // resetDocumentState();
                    return;
                  }

                  final file = File(image.path);
                  if (!isFileSizeValid(file)) {
                    AppSettings.displayLongErrorToast(
                        "Image size should not exceed 5 MB");
                    return;
                  }

                  setState(() {
                    profilePicProvider.setProfileImage(file);
                    // documentFile = file;
                    // selectedDocumentName = image.name;
                  });
                },
              ),

              /// 🖼 Gallery
              ListTile(
                leading: const Icon(Icons.photo),
                title: const Text("Gallery"),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  await Future.delayed(const Duration(milliseconds: 200));
                  if (!mounted) return;

                  final XFile? image =
                  await ImagePicker().pickImage(source: ImageSource.gallery);

                  if (image == null) {
                    // resetDocumentState();
                    return;
                  }

                  final file = File(image.path);
                  if (!isFileSizeValid(file)) {
                    AppSettings.displayLongErrorToast(
                        "Image size should not exceed 5 MB");
                    return;
                  }

                  setState(() {
                    profilePicProvider.setProfileImage(file);
                   // profileImageFile = file;
                    //documentFile = file;
                    // selectedDocumentName = image.name;
                  });
                },
              ),

              /// 📁 File Manager
              /*  ListTile(
              leading: const Icon(Icons.folder),
              title: const Text("File Manager"),
              onTap: () async {
                Navigator.pop(sheetContext);
                await Future.delayed(const Duration(milliseconds: 200));
                if (!mounted) return;

                FilePickerResult? result =
                await FilePicker.platform.pickFiles(
                  allowMultiple: false,
                  type: FileType.custom,
                  allowedExtensions: allowedExtensions,
                );

                if (result == null || result.files.first.path == null) {
                  resetDocumentState();
                  return;
                }

                final file = File(result.files.first.path!);

                if (!isFileSizeValid(file)) {
                  AppSettings.displayLongErrorToast(
                      "File size should not exceed 5 MB");
                  return;
                }

                setState(() {
                  documentFile = file;
                  selectedDocumentName = result.files.first.name;
                });
              },
            ),*/
            ],
          ),
        );
      },
    );
  }

  Widget _buildSettingsButton(
      BuildContext context,
      String text,
      IconData icon,
      Color color,
      GestureTapCallback onTap,
      ) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(25), // More rounded corners
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 3), // changes position of shadow
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () async {
            final isOK =
                await CustomConfirmationDialog.show(
                  context,
                  title: text,
                  content: 'Are you sure, you want to ' + text,
                  confirmText: 'Yes',
                  cancelText: 'No',
                ) ??
                    false;
            if (isOK) {
              onTap();
            }
          },
          borderRadius: BorderRadius.circular(25),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 15.0,
              horizontal: 20.0,
            ),
            child: Row(
              children: [
                Icon(icon, color: Colors.white, size: 28),
                const SizedBox(width: 20),
                Text(
                  text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                const Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.white,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}





class WavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Path path = Path();
    final Paint paint = Paint()..style = PaintingStyle.fill;

    // Top wave - Darker blue
    paint.color = const Color(0xFF003366); // Dark blue for the top wave
    path.moveTo(0, 0);
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height * 0.35); // Start of first curve
    path.quadraticBezierTo(
      size.width * 0.715,
      size.height * 0.45,
      size.width * 0.5,
      size.height * 0.35,
    );
    path.quadraticBezierTo(
      size.width * 0.25,
      size.height * 0.25,
      0,
      size.height * 0.35,
    );
    path.close();
    canvas.drawPath(path, paint);

    // Mid wave - Lighter blue
    final Path path2 = Path();
    paint.color = const Color(0xFF3366CC); // Lighter blue for the mid wave
    path2.moveTo(0, size.height * 0.25);
    path2.quadraticBezierTo(
      size.width * 0.25,
      size.height * 0.15,
      size.width * 0.5,
      size.height * 0.25,
    );
    path2.quadraticBezierTo(
      size.width * 0.75,
      size.height * 0.35,
      size.width,
      size.height * 0.25,
    );
    path2.lineTo(size.width, size.height * 0.6); // Extend downwards
    path2.quadraticBezierTo(
      size.width * 0.75,
      size.height * 0.7,
      size.width * 0.5,
      size.height * 0.6,
    );
    path2.quadraticBezierTo(
      size.width * 0.25,
      size.height * 0.5,
      0,
      size.height * 0.6,
    );
    path2.close();
    canvas.drawPath(path2, paint);

    // Bottom wave - Faint white lines (simulated with a very light color and thin lines)
    final Path path3 = Path();
    paint.color = Colors.white.withOpacity(0.4); // Faint white lines
    paint.style = PaintingStyle.stroke; // Set to stroke to draw lines
    paint.strokeWidth = 1.0; // Thin lines

    // First line
    path3.moveTo(size.width * 0.05, size.height * 0.7);
    path3.quadraticBezierTo(
      size.width * 0.2,
      size.height * 0.65,
      size.width * 0.4,
      size.height * 0.7,
    );
    path3.quadraticBezierTo(
      size.width * 0.6,
      size.height * 0.75,
      size.width * 0.95,
      size.height * 0.7,
    );
    canvas.drawPath(path3, paint);

    // Second line
    final Path path4 = Path();
    path4.moveTo(size.width * 0.0, size.height * 0.75);
    path4.quadraticBezierTo(
      size.width * 0.15,
      size.height * 0.7,
      size.width * 0.35,
      size.height * 0.75,
    );
    path4.quadraticBezierTo(
      size.width * 0.55,
      size.height * 0.8,
      size.width * 0.9,
      size.height * 0.75,
    );
    canvas.drawPath(path4, paint);

    // Third line
    final Path path5 = Path();
    path5.moveTo(size.width * 0.1, size.height * 0.8);
    path5.quadraticBezierTo(
      size.width * 0.25,
      size.height * 0.75,
      size.width * 0.45,
      size.height * 0.8,
    );
    path5.quadraticBezierTo(
      size.width * 0.65,
      size.height * 0.85,
      size.width * 1.0,
      size.height * 0.8,
    );
    canvas.drawPath(path5, paint);

    // Bottom main wave
    final Path path6 = Path();
    paint.color = Colors.white.withOpacity(
      0.9,
    ); // Mostly white for the very bottom wave
    paint.style = PaintingStyle.fill;
    path6.moveTo(0, size.height * 0.8);
    path6.quadraticBezierTo(
      size.width * 0.25,
      size.height * 0.9,
      size.width * 0.5,
      size.height * 0.8,
    );
    path6.quadraticBezierTo(
      size.width * 0.75,
      size.height * 0.7,
      size.width,
      size.height * 0.8,
    );
    path6.lineTo(size.width, size.height);
    path6.lineTo(0, size.height);
    path6.close();
    canvas.drawPath(path6, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
