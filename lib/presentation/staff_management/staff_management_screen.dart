import 'package:flutter/material.dart';
import 'package:medixcellite/presentation/staff_management/LeaveRequest.dart';
import 'package:medixcellite/presentation/staff_management/staff_attendance.dart';

import '../../constants/Theme.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/drawer.dart';

class StaffManagementScreen extends StatefulWidget {
  const StaffManagementScreen({super.key});

  @override
  State<StaffManagementScreen> createState() => _StaffManagementScreenState();
}

class _StaffManagementScreenState extends State<StaffManagementScreen> {
  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;
    final items = [
      {'title': localText.staffAttendance, 'icon': 'asset/image/attendance.png'},
      {'title': localText.leavesRequests, 'icon': 'asset/image/leave-request.png'},
    ];
    return
      SafeArea(
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: ArgonColors.primary,
            iconTheme: IconThemeData(color: ArgonColors.white,size: 30), // <-- makes drawer icon white
            title: Text(localText.staffManagement,style: TextStyle(color: ArgonColors.white),),
          ),
          drawer: ArgonDrawer(currentPage: localText.staffManagement),
          body: Container(
            padding: const EdgeInsets.all(12),
            child: GridView.builder(
              itemCount: items.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.1,
              ),
              itemBuilder: (context, index) {
                final item = items[index];
                return Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      if (index == 0) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => StaffAttendanceScreen(),
                          ),
                        );
                      }   else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => LeaveRequestsScreen(),
                          ),
                        );
                      }
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          item['icon']!,
                          height: 48,
                          width: 48,
                          fit: BoxFit.contain,
                          color: ArgonColors.primary,
                        ),
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            item['title']!,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );
  }
}
