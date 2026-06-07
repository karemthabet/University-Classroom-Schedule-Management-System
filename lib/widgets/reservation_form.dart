import 'dart:convert';
import 'package:flutter/material.dart';

class ReservationForm extends StatefulWidget {
  const ReservationForm({Key? key}) : super(key: key);

  @override
  State<ReservationForm> createState() => _ReservationFormState();
}

class _ReservationFormState extends State<ReservationForm> {
  final _formKey = GlobalKey<FormState>();

  // required general fields
  int? hallId;
  int? dayId;
  int? startTimeSlotId;
  int slotCount = 1;
  int reservationType = 1; // default Lecture

  // academic fields (optional depending on type)
  int? courseId;
  int? instructorId;
  int? levelId;
  List<int>? groupIds;
  List<int>? departmentIds;
  int? enrolledStudentsCount;

  // helpers to parse comma separated lists
  List<int>? _parseIds(String? text) {
    if (text == null) return null;
    final cleaned = text.trim();
    if (cleaned.isEmpty) return null;
    final parts = cleaned.split(RegExp(r'[,\s]+'));
    final nums = <int>[];
    for (var p in parts) {
      final n = int.tryParse(p);
      if (n != null) nums.add(n);
    }
    return nums.isEmpty ? null : nums;
  }

  void _applyTypeRules() {
    // Keep only allowed fields per reservationType
    final t = reservationType;
    if (t == 0 || t == 1) {
      // Lab/Lecture -> keep academic fields
    } else if (t == 2 || t == 4 || t == 3) {
      // AcademicAdvising / OfficeHours / Quality
      courseId = null;
      levelId = null;
      groupIds = null;
      enrolledStudentsCount = null;
      // instructorId and departmentIds allowed
    } else {
      // 5,6 -> Free / Other: clear all academic fields
      courseId = null;
      instructorId = null;
      levelId = null;
      groupIds = null;
      departmentIds = null;
      enrolledStudentsCount = null;
    }
  }

  Map<String, dynamic> buildReservationRequest() {
    List<int>? normList(List<int>? l) => (l == null || l.isEmpty) ? null : l;
    int? normInt(int? v) => (v == null) ? null : v;

    final payload = <String, dynamic>{
      'hallId': hallId,
      'dayId': dayId,
      'startTimeSlotId': startTimeSlotId,
      'slotCount': slotCount,
      'reservationType': reservationType,
      'courseId': null,
      'instructorId': null,
      'levelId': null,
      'groupIds': null,
      'departmentIds': null,
      'enrolledStudentsCount': null,
    };

    if (reservationType == 0 || reservationType == 1) {
      payload['courseId'] = normInt(courseId);
      payload['instructorId'] = normInt(instructorId);
      payload['levelId'] = normInt(levelId);
      payload['groupIds'] = normList(groupIds);
      payload['departmentIds'] = normList(departmentIds);
      payload['enrolledStudentsCount'] = normInt(enrolledStudentsCount);
    } else if (reservationType == 2 || reservationType == 4 || reservationType == 3) {
      payload['instructorId'] = normInt(instructorId);
      payload['departmentIds'] = normList(departmentIds);
    } else {
      // 5,6 remain null for academic fields
    }

    return payload;
  }

  void _onSubmit() {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    _applyTypeRules();
    final payload = buildReservationRequest();
    final pretty = const JsonEncoder.withIndent('  ').convert(payload);

    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Payload'),
        content: SingleChildScrollView(child: Text(pretty)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          )
        ],
      ),
    );

    // Replace this with actual API call using your networking layer
    // print(payload);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reservation Form')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // General fields
              TextFormField(
                decoration: const InputDecoration(labelText: 'hallId (int)'),
                keyboardType: TextInputType.number,
                validator: (v) => (v == null || v.isEmpty) ? 'required' : null,
                onSaved: (v) => hallId = int.tryParse(v ?? ''),
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'dayId (int)'),
                keyboardType: TextInputType.number,
                validator: (v) => (v == null || v.isEmpty) ? 'required' : null,
                onSaved: (v) => dayId = int.tryParse(v ?? ''),
              ),
              TextFormField(
                decoration:
                    const InputDecoration(labelText: 'startTimeSlotId (int)'),
                keyboardType: TextInputType.number,
                validator: (v) => (v == null || v.isEmpty) ? 'required' : null,
                onSaved: (v) => startTimeSlotId = int.tryParse(v ?? ''),
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'slotCount (int)'),
                initialValue: '1',
                keyboardType: TextInputType.number,
                validator: (v) => (v == null || v.isEmpty) ? 'required' : null,
                onSaved: (v) => slotCount = int.tryParse(v ?? '1') ?? 1,
              ),

              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                value: reservationType,
                decoration: const InputDecoration(labelText: 'reservationType'),
                items: const [
                  DropdownMenuItem(value: 0, child: Text('0 - Lab')),
                  DropdownMenuItem(value: 1, child: Text('1 - Lecture')),
                  DropdownMenuItem(value: 2, child: Text('2 - AcademicAdvising')),
                  DropdownMenuItem(value: 3, child: Text('3 - Quality')),
                  DropdownMenuItem(value: 4, child: Text('4 - OfficeHours')),
                  DropdownMenuItem(value: 5, child: Text('5 - Free')),
                  DropdownMenuItem(value: 6, child: Text('6 - Other')),
                ],
                onChanged: (v) {
                  setState(() {
                    reservationType = v ?? reservationType;
                    _applyTypeRules();
                  });
                },
              ),

              const Divider(),

              // Conditional fields
              if (reservationType == 0 || reservationType == 1) ...[
                TextFormField(
                  decoration: const InputDecoration(labelText: 'courseId (int)'),
                  keyboardType: TextInputType.number,
                  onSaved: (v) => courseId = int.tryParse(v ?? ''),
                ),
                TextFormField(
                  decoration:
                      const InputDecoration(labelText: 'instructorId (int)'),
                  keyboardType: TextInputType.number,
                  onSaved: (v) => instructorId = int.tryParse(v ?? ''),
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'levelId (int)'),
                  keyboardType: TextInputType.number,
                  onSaved: (v) => levelId = int.tryParse(v ?? ''),
                ),
                TextFormField(
                  decoration: const InputDecoration(
                      labelText: 'groupIds (comma separated ints)'),
                  onSaved: (v) => groupIds = _parseIds(v),
                ),
                TextFormField(
                  decoration: const InputDecoration(
                      labelText: 'departmentIds (comma separated ints)'),
                  onSaved: (v) => departmentIds = _parseIds(v),
                ),
                TextFormField(
                  decoration:
                      const InputDecoration(labelText: 'enrolledStudentsCount'),
                  keyboardType: TextInputType.number,
                  onSaved: (v) => enrolledStudentsCount = int.tryParse(v ?? ''),
                ),
              ] else if (reservationType == 2 || reservationType == 4 || reservationType == 3) ...[
                TextFormField(
                  decoration:
                      const InputDecoration(labelText: 'instructorId (int)'),
                  keyboardType: TextInputType.number,
                  onSaved: (v) => instructorId = int.tryParse(v ?? ''),
                ),
                TextFormField(
                  decoration: const InputDecoration(
                      labelText: 'departmentIds (comma separated ints) - optional'),
                  onSaved: (v) => departmentIds = _parseIds(v),
                ),
              ] else ...[
                // 3,5,6 -> no academic fields shown
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.0),
                  child: Text('No academic fields required for this type.'),
                ),
              ],

              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _onSubmit,
                child: const Text('Build & Show Payload'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
