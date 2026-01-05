import 'dart:io';

import 'package:finalassignment/screen/addscreen.dart';
import 'package:finalassignment/dbservice/databasehelper.dart';
import 'package:finalassignment/screen/detailscreen.dart';
import 'package:finalassignment/dbservice/inspection.dart';
import 'package:finalassignment/screen/loginscreen.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Mainscreen extends StatefulWidget {
  const Mainscreen({super.key});

  @override
  State<Mainscreen> createState() => _MainscreenState();
}

class _MainscreenState extends State<Mainscreen> {
  List<Inspection> inspections = [];
  final DatabaseHelper dbHelper = DatabaseHelper();

  void _loadInspections() async {
    final entries = await dbHelper.getAllInspections();
    setState(() {
      inspections = entries;
    });
  }

  @override
  void initState() {
    super.initState();
    _loadInspections();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Inspection List"),
        backgroundColor: const Color.fromARGB(255, 190, 166, 237),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => logout(context),
          ),
        ],
      ),
      // BODY
      body: inspections.isEmpty
          ? const Center(
              child: Text(
                "No inspections available.",
                style: TextStyle(fontSize: 18),
              ),
            )
          : ListView.builder(
              itemCount: inspections.length,
              itemBuilder: (context, index) {
                final inspection = inspections[index];
                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    leading: inspection.photos.isEmpty
                        ? Icon(Icons.home)
                        : Image.file(
                            File(inspection.photos.first),
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                          ), // thumbnail placeholder
                    title: Text(inspection.propertyName),
                    subtitle: Text(inspection.dateCreated),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              DetailScreen(inspection: inspection),
                        ),
                      ).then((_) => _loadInspections()); // Refresh on return
                    },
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Color.fromARGB(255, 190, 166, 237),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddInspection()),
          );
            _loadInspections();
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  // Logout
  Future<void> logout(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text("Logout"),
          content: const Text("Are you sure you want to logout?"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.clear();
                Navigator.pushAndRemoveUntil(
                  // ignore: use_build_context_synchronously
                  context,
                  MaterialPageRoute(builder: (context) => const Loginscreen()),
                  (route) => false,
                );
              },
              child: const Text("Logout"),
            ),
          ],
        );
      },
    );
  }
}
