import 'dart:convert';
import 'package:medixcellite/presentation/History/PatientVisitsScreen.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:material_dialogs/dialogs.dart';
import 'package:medixcellite/presentation/home_screen/home.dart';
import 'package:medixcellite/presentation/login_screen/login_screen.dart';
import 'package:medixcellite/presentation/staff_management/staff_management_screen.dart';
import 'package:provider/provider.dart';
import '../constants/Constant.dart';
import '../constants/Theme.dart';
import '../l10n/app_localizations.dart';
import '../presentation/History/History.dart';
import '../presentation/inventory_management/inventory_management_screen.dart';
import '../presentation/login_screen/models/login_response.dart';
import '../presentation/settings/settings.dart';
import 'button.dart';
import 'drawer_tile.dart';

class ArgonDrawer extends StatelessWidget {
  final String? currentPage;
  final box = GetStorage();
  ArgonDrawer({this.currentPage});


  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;
    LoginResponse? loginRes;
    try{
      var login_Res = box.read(Constant.loginRes);
      if (login_Res!=null&&loginRes!="")
        loginRes = LoginResponse.fromJson(login_Res);
      print("e");
    } catch(e){
      print(e);
    }

    return Drawer(
      child: Container(
        color: ArgonColors.white,
        child: Column(
          children: [
            // Scrollable content
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () {},
                      child: Container(
                        padding: const EdgeInsets.only(top: 70, bottom: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            const SizedBox(width: 40),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Image.asset(
                                  'asset/logo/logo.png',
                                  width: 200,
                                ),
                                const SizedBox(height: 10),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(
                        height: 4, thickness: 0, color: ArgonColors.muted),
                    const SizedBox(height: 30),

                    ListView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(left: 16, right: 16),
                      children: [
                        DrawerTile(
                          icon: Icons.home,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => HomeScreen(),
                              ),
                            );
                          },
                          iconColor: ArgonColors.black,
                          title: localText.homeTitle,
                          isSelected: currentPage == localText.homeTitle,
                        ),
                        DrawerTile(
                          icon: Icons.file_copy_rounded,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => PatientVisitsScreen(),
                              ),
                            );
                          },
                          iconColor: ArgonColors.black,
                          title: localText.history,
                          isSelected: currentPage == localText.history,
                        ),
                        DrawerTile(
                          icon: Icons.settings,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => SettingScreen(),
                              ),
                            );
                          },
                          iconColor: ArgonColors.black,
                          title: localText.settings,
                          isSelected: currentPage == localText.settings,
                        ),
                        DrawerTile(
                          icon: Icons.dashboard,
                          onTap: () async {
                            final url = Constant.webDashboardUrl;
                            if (await canLaunchUrl(Uri.parse(url))) {
                              await launchUrl(
                                Uri.parse(url),
                                mode: LaunchMode.externalApplication,
                              );
                            } else {
                              throw 'Could not launch $url';
                            }
                          },                       iconColor: ArgonColors.black,
                          title: localText.webDashboard,
                          isSelected: currentPage == localText.webDashboard,
                        ),
                        DrawerTile(
                          icon: Icons.people,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => StaffManagementScreen(),
                              ),
                            );
                          },
                          iconColor: ArgonColors.black,
                          title: localText.staffManagement,
                          isSelected: currentPage == localText.staffManagement,
                        ),
                        DrawerTile(
                          icon: Icons.people,
                          onTap: () {
                            Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => InventoryManagementScreen(),
                            ),
                          );
                            },
                          iconColor: ArgonColors.black,
                          title: localText.inventoryManagement,
                          isSelected: currentPage ==
                              localText.inventoryManagement,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Fixed bottom section
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              child: Column(
                children: [
                  const Divider(thickness: 0, color: ArgonColors.muted),
                  SizedBox(height: 10),
                  _buildInfoRow('Logged in as', (loginRes != null && loginRes.data != null && loginRes!.data!.isNotEmpty)
                      ? (loginRes?.data?[2] ?? '')
                      : '',),
                  const SizedBox(height: 5),
                  _buildInfoRow('Role', 'Doctor'),
                  const SizedBox(height: 5),
                  _buildInfoRow('Unit Name', 'Credit Access'),
                  const SizedBox(height: 5),
                  _buildInfoRow('Current Version', 'MEDLTP9122V36'),
                  const SizedBox(height: 5),
                  _buildInfoRow('Last Accessed On', '10:22'),
                  SizedBox(height: 10),
                  const Divider(thickness: 0, color: ArgonColors.muted),
                  GestureDetector(
                    onTap: () {
                      Dialogs.materialDialog(
                        msg: 'Are you sure?',
                        title: localText.logout,
                        color: Colors.white,
                        context: context,
                        actions: [
                          IconsOutlineButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            shape: btnShape,
                            text: 'Cancel',
                            iconData: Icons.cancel_outlined,
                            textStyle: const TextStyle(color: Colors.grey),
                            iconColor: Colors.grey,
                          ),
                          IconsOutlineButton(
                            onPressed: () {
                              final box = GetStorage();
                              box.erase();
                              Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(
                                    builder: (context) => LoginScreen()),
                                    (Route<dynamic> route) => false,
                              );
                            },
                            shape: btnShape,
                            text: localText.logout,
                            iconData: Icons.logout,
                            color: ArgonColors.orangeApp,
                            textStyle: const TextStyle(color: Colors.white),
                            iconColor: Colors.white,
                          ),
                        ],
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            localText.logout,
                            style: const TextStyle(
                              color: Color(0xFFF5A623),
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.logout,
                            color: Color(0xFFF5A623),
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: Colors.black)),
        Text(value, style: const TextStyle(fontSize: 13, color: Colors.black)),
      ],
    );
  }

}
///[btnShape] buttons shape
const RoundedRectangleBorder btnShape = const RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(4)));

class IconsButton extends StatelessWidget {
  IconsButton({
    required this.onPressed,
    required this.text,
    this.shape = btnShape,
    this.padding = const EdgeInsets.all(4),
    this.color,
    this.iconData,
    this.iconColor,
    this.textStyle,
  });

  /// [onPressed] Defines the button's click callback
  final Function onPressed;

  /// [shape] Defines the button's shape
  final ShapeBorder shape;

  /// [color] Defines the button's background color
  final Color? color;

  /// [iconData] Defines the button's icon
  final IconData? iconData;

  /// [iconColor] Defines the button's icon color
  final Color? iconColor;

  /// [text] Defines the button's text
  final String text;

  /// [textStyle] Defines the button's base text style
  final TextStyle? textStyle;

  /// [padding] Defines the button's padding
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return MaterialButton(
      onPressed: onPressed as void Function()?,
      shape: shape,
      color: color,
      padding: padding,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Visibility(
            visible: iconData != null,
            child: Icon(
              iconData,
              color: iconColor,
              size: 18,
            ),
          ),
          Visibility(
            visible: iconData != null,
            child: SizedBox(
              width: 4,
            ),
          ),
          Text(
            text,
            style: textStyle,
          ),
        ],
      ),
    );
  }
}
