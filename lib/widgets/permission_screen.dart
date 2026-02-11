 import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:permission_handler/permission_handler.dart';

import '../constants/Theme.dart';
import '../constants/utils.dart';
import '../presentation/login_screen/login_screen.dart';


class PermissionsScreen extends StatelessWidget {
  const PermissionsScreen({super.key});
  static Widget builder(BuildContext context) {
    return const PermissionsScreen();
  }

  Future<void> requestAllPermissions(BuildContext context) async {
    Map<Permission, PermissionStatus> statuses = await [
      // Permission.camera,
      // Permission.storage,
      Permission.microphone,
      Permission.location,
      // Permission.notification,
      // Permission.contacts,
      // Permission.audio,
      Permission.mediaLibrary,
    ].request();
    final List<String> deniedPermissions = [];

    statuses.forEach((permission, status) {
      if (status != PermissionStatus.granted) {
        deniedPermissions.add(permission.toString());
      }
    });



    // if (statuses[Permission.camera] == PermissionStatus.granted) {
    //   print('Camera permission granted');
    // } else {
    //   print('Camera permission NOT granted');
    // }

    // if (statuses[Permission.storage] == PermissionStatus.granted) {
    //   print('Storage permission granted');
    // } else {
    //   print('Storage permission NOT granted');
    // }
    if (statuses[Permission.microphone] == PermissionStatus.granted) {
      print('microphone permission granted');
    } else {
      print('microphone permission NOT granted');
    }
    if (statuses[Permission.location] == PermissionStatus.granted) {
      print('location permission granted');
    } else {
      print('location permission NOT granted');
    }
    // if (statuses[Permission.notification] == PermissionStatus.granted) {
    //   print('notification permission granted');
    // } else {
    //   print('notification permission NOT granted');
    // }
    // if (statuses[Permission.audio] == PermissionStatus.granted) {
    //   print('audio permission granted');
    // } else {
    //   print('audio permission NOT granted');
    // }
    if (statuses[Permission.mediaLibrary] == PermissionStatus.granted) {
      print('mediaLibrary permission granted');
    } else {
      print('mediaLibrary permission NOT granted');
    }
    final permanentlyDenied = statuses.entries
        .any((entry) => entry.value == PermissionStatus.permanentlyDenied);

    if (permanentlyDenied) {
      openAppSettings();
    }

    final box = GetStorage();
    box.write('permissions_granted', true);
    box.write('permissions_granted', deniedPermissions.isEmpty);
    box.write('denied_permissions', deniedPermissions);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => LoginScreen()),
    );
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: ArgonColors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black, size: 28),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),

        body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Permissions and privacy',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Please review the key points in our Privacy policy and Terms of service below',
                style: TextStyle(color: Colors.black, fontSize: 14),
              ),
              const SizedBox(height: 30),
              // _buildPermissionSection(
              //   icon: Icons.call,
              //   title: "Calls",
              //   description:
              //   "Call permissions are needed to enable phone number verification, incoming/outgoing calls, call history, and call management.",
              // ),
              // const SizedBox(height: 20),
              // _buildPermissionSection(
              //   icon: Icons.contacts,
              //   title: "Contacts",
              //   description:
              //   "Contacts permission helps show caller ID and manage commonly used or favorite contacts in the app.",
              // ),
              const SizedBox(height: 20),
              _buildPermissionSection(
                icon: Icons.message,
                title: "Messages",
                description:
                "Message permissions help organize messages, block spam, and send reminders.",
              ),
               SizedBox(height: 20),
              _buildPermissionSection(
                icon: Icons.mic,
                title: "Voice & Media",
                description:
                "Allows voice message recording and access to your media library for audio playback.",
              ),
              Spacer(),
              Align(
                alignment: Alignment.center,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.privacy_tip_outlined,
                        color: Colors.black54, size: 18),
                    const SizedBox(width: 6),
                    Expanded(
                      child: RichText(
                        textAlign: TextAlign.center,
                        text: const TextSpan(
                          style: TextStyle(
                              fontSize: 14, color: Colors.black),
                          children: [
                            TextSpan(
                                text:
                                'By clicking agree & continue you agree to our '),
                            TextSpan(
                                text: 'Privacy Policy',
                                style:
                                TextStyle(fontWeight: FontWeight.bold)),
                            TextSpan(text: ' and '),
                            TextSpan(
                                text: 'Terms of Service',
                                style:
                                TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Utils.buildButtonCurve(
                text: "Agree & continue",
                onPressed: () => requestAllPermissions(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPermissionSection({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.black, size: 28),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: TextStyle(
                      fontSize: 16,
                      color: Colors.black,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(description,
                  style: TextStyle(fontSize: 13, color: Colors.black)),
            ],
          ),
        )
      ],
    );
  }
}
