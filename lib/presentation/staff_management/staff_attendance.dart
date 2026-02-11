import 'package:flutter/material.dart';
import 'package:medixcellite/constants/Theme.dart';

import '../../constants/utils.dart';
import '../../l10n/app_localizations.dart';


class StaffAttendanceScreen extends StatefulWidget {
  const StaffAttendanceScreen({super.key});

  @override
  State<StaffAttendanceScreen> createState() => _StaffAttendanceScreenState();
}

class _StaffAttendanceScreenState extends State<StaffAttendanceScreen> {
  final List<Map<String, dynamic>> staffList = [
    {"name": "Deepak Kumar", "present": true},
    {"name": "Sumanlata Hansda", "present": true},
    {"name": "Kushal Kachhap", "present": true},
    {"name": "Dr. Abdul Mazid", "present": true},
    {"name": "Anila Kumari", "present": true},
    {"name": "Priya Kumari", "present": true},
  ];

  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: ArgonColors.primary,
        iconTheme: IconThemeData(color: ArgonColors.white,size: 30), // <-- makes drawer icon white
        title: Text(localText.staffAttendance,style: TextStyle(color: ArgonColors.white),),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             Text(
              localText.todaysAttendance,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ListView.separated(
                  itemCount: staffList.length,
                  separatorBuilder: (context, index) =>
                   Padding(
                     padding: const EdgeInsets.symmetric(horizontal: 16.0),
                     child: Divider(height: 0.5, color: ArgonColors.border),
                   ),
                  itemBuilder: (context, index) {
                    return StaffRow(
                      name: staffList[index]["name"],
                      isPresent: staffList[index]["present"],
                      onChanged: (value) {
                        setState(() {
                          staffList[index]["present"] = value!;
                        });
                      },
                    );
                  },
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomRight,
              child: Utils.buildButton(
                text:  localText.submit,
                prefixIcon: Icons.save,
                color: ArgonColors.primary,
                onPressed: () {

                },
              ),
            ),
          ],
        ),
      ),

    );
  }
}

/// Widget for each row inside the single card
class StaffRow extends StatelessWidget {
  final String name;
  final bool isPresent;
  final ValueChanged<bool?> onChanged;

  const StaffRow({
    super.key,
    required this.name,
    required this.isPresent,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(name),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            isPresent ? "Present" : "Absent",
            style: TextStyle(
              color: isPresent ? Colors.green : Colors.red,
              fontWeight: FontWeight.w500,
            ),
          ),
          Checkbox(
            activeColor: Colors.purple,
            value: isPresent,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
