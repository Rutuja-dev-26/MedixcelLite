import 'package:flutter/material.dart';

import '../../constants/Theme.dart';
import '../../l10n/app_localizations.dart';

class LeaveRequestsScreen extends StatefulWidget {
  const LeaveRequestsScreen({super.key});

  @override
  State<LeaveRequestsScreen> createState() => _LeaveRequestsScreenState();
}

class _LeaveRequestsScreenState extends State<LeaveRequestsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _endDateController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  String? _leaveType;
  String? _selectedStaff;

  // Validation error messages
  String? _staffError;
  String? _startDateError;
  String? _endDateError;
  String? _leaveTypeError;
  String? _reasonError;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    final DateTime now = DateTime.now();
    _startDateController.text =
    "${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}";
  }

  @override
  void dispose() {
    _startDateController.dispose();
    _endDateController.dispose();
    _reasonController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  // ------------------ Validation ------------------
  bool _validateStaff() {
    if (_selectedStaff == null || _selectedStaff!.isEmpty) {
      setState(() => _staffError = "Please select a staff member");
      return false;
    }
    setState(() => _staffError = null);
    return true;
  }

  bool _validateStartDate() {
    final localText = AppLocalizations.of(context)!;

    if (_startDateController.text.isEmpty) {
      setState(() => _startDateError = localText.selectStartDate);
      return false;
    }
    setState(() => _startDateError = null);
    return true;
  }

  bool _validateEndDate() {
    final localText = AppLocalizations.of(context)!;

    if (_endDateController.text.isEmpty) {
      setState(() => _endDateError = localText.selectEndDate);
      return false;
    }

    try {
      final startDate = _parseDate(_startDateController.text);
      final endDate = _parseDate(_endDateController.text);

      if (endDate.isBefore(startDate)) {
        setState(() => _endDateError = localText.validationEndDate);
        return false;
      }
    } catch (_) {
      setState(() => _endDateError = localText.dateFormat);
      return false;
    }

    setState(() => _endDateError = null);
    return true;
  }

  bool _validateLeaveType() {
    final localText = AppLocalizations.of(context)!;

    if (_leaveType == null || _leaveType!.isEmpty) {
      setState(() => _leaveTypeError = localText.leaveType);
      return false;
    }
    setState(() => _leaveTypeError = null);
    return true;
  }

  bool _validateReason() {
    final localText = AppLocalizations.of(context)!;

    if (_reasonController.text.trim().isEmpty) {
      setState(() => _reasonError = localText.enterLeaveReason);
      return false;
    }
    if (_reasonController.text.trim().length < 10) {
      setState(() => _reasonError = localText.reasonValidation);
      return false;
    }
    setState(() => _reasonError = null);
    return true;
  }

  bool _validateForm() {
    bool isValid = true;
    isValid = _validateStaff() && isValid;
    isValid = _validateStartDate() && isValid;
    isValid = _validateEndDate() && isValid;
    isValid = _validateLeaveType() && isValid;
    isValid = _validateReason() && isValid;
    return isValid;
  }

  DateTime _parseDate(String dateString) {
    final localText = AppLocalizations.of(context)!;

    final parts = dateString.split('/');
    if (parts.length != 3) {
      throw FormatException(localText.dateFormat);
    }
    return DateTime(
      int.parse(parts[2]),
      int.parse(parts[1]),
      int.parse(parts[0]),
    );
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        controller.text =
        "${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}";
      });
    }
  }

  // ------------------ UI ------------------
  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: ArgonColors.primary,
        iconTheme: IconThemeData(color: ArgonColors.white, size: 30),
        title: Text(
          localText.leavesRequests,
          style: TextStyle(color: ArgonColors.white),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white.withOpacity(0.37),
          tabs:  [
            Tab(text: localText.leaveRequest),
            Tab(text: localText.leaveDetails),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: ListView(
                    children: [
                      // Staff Dropdown
                      DropdownButtonFormField<String>(
                        hint:  Text(localText.selectStaff),
                        value: _selectedStaff,
                        items:  [
                          DropdownMenuItem(
                              value: "staff1", child: Text("Deepak Kumar")),
                          DropdownMenuItem(
                              value: "staff2", child: Text("Anita Sharma")),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedStaff = value;
                            _staffError = null;
                          });
                        },
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          errorText: _staffError,
                        ),
                      ),
                      const Divider(height: 0.5, color: ArgonColors.border),
                      const SizedBox(height: 16),

                      // Start Date Picker
                      TextFormField(
                        controller: _startDateController,
                        readOnly: true,
                        onTap: () => _pickDate(_startDateController),
                        decoration: InputDecoration(
                          hintText: localText.leaveStartDate,
                          border: InputBorder.none,
                          suffixIcon: const Icon(Icons.calendar_today),
                          errorText: _startDateError,
                        ),
                      ),
                      const Divider(height: 0.5, color: ArgonColors.border),
                      const SizedBox(height: 16),

                      // End Date Picker
                      TextFormField(
                        controller: _endDateController,
                        readOnly: true,
                        onTap: () => _pickDate(_endDateController),
                        decoration: InputDecoration(
                          hintText: localText.leaveEndDate,
                          border: InputBorder.none,
                          suffixIcon: const Icon(Icons.calendar_today),
                          errorText: _endDateError,
                        ),
                      ),
                      const Divider(height: 0.5, color: ArgonColors.border),
                      const SizedBox(height: 16),

                      // Leave Type
                       Text(localText.leaveType),
                      Row(
                        children: [
                          Expanded(
                            child: RadioListTile<String>(
                              title:  Text(localText.privilege),
                              value: localText.privilege,
                              groupValue: _leaveType,
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              visualDensity: const VisualDensity(
                                  horizontal: -4, vertical: -4),
                              onChanged: (value) {
                                setState(() {
                                  _leaveType = value;
                                  _leaveTypeError = null;
                                });
                              },
                            ),
                          ),
                          Expanded(
                            child: RadioListTile<String>(
                              title:  Text(localText.medical),
                              value:localText.medical,
                              groupValue: _leaveType,
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              visualDensity: const VisualDensity(
                                  horizontal: -4, vertical: -4),
                              onChanged: (value) {
                                setState(() {
                                  _leaveType = value;
                                  _leaveTypeError = null;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                      if (_leaveTypeError != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            _leaveTypeError!,
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      const Divider(height: 0.5, color: ArgonColors.border),
                      const SizedBox(height: 16),

                      // Reason
                      TextFormField(
                        controller: _reasonController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText: localText.leaveReason,
                          border: InputBorder.none,
                          errorText: _reasonError,
                        ),
                      ),
                      const Divider(height: 0.5, color: ArgonColors.border),
                      const SizedBox(height: 20),

                      // Submit Button
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ArgonColors.primary,
                          minimumSize: const Size(double.infinity, 50),
                        ),
                        onPressed: () {
                          if (_validateForm()) {
                            ScaffoldMessenger.of(context).showSnackBar(
                               SnackBar(
                                content: Text(
                                    localText.leaveRequestSuccess),
                                backgroundColor: Colors.green,
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                               SnackBar(
                                content:
                                Text(localText.fixValidationErrors),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                        child:  Text(
                          localText.submit,
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ---------------- Leave Details ----------------
          Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 30.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children:  [
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan( text: "${localText.name}\n",),
                                TextSpan(
                                  text: "Deepak Kumar",
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan( text: "${localText.leaveType}\n",),
                                TextSpan(
                                  text: "Medical",
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 30.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children:  [
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan( text: "${localText.startDate}\n",),
                                TextSpan(
                                  text: "2025-08-07",
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan( text: "${localText.endDate}\n",),
                                TextSpan(
                                  text: "2025-08-07",
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                     Padding(
                      padding: EdgeInsets.symmetric(horizontal: 30.0),
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan( text: "${localText.reason}\n",),
                            TextSpan(
                              text: "Fever and rest needed",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
