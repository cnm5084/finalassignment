// ignore_for_file: use_build_context_synchronously

import 'dart:io';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart';
import '../dbservice/inspection.dart';
import '../dbservice/databasehelper.dart';

import 'addscreen.dart'; // for update functionality

class DetailScreen extends StatefulWidget {
  final Inspection inspection;

  const DetailScreen({super.key, required this.inspection});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final DatabaseHelper dbHelper = DatabaseHelper();

  // -------------------------------
  // DELETE INSPECTION
  // -------------------------------
  Future<void> _deleteInspection() async {
    bool confirmed = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          "Delete Inspection",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        icon: const Icon(Icons.delete_forever, color: Colors.red, size: 50),
        content: const Text(
          "Are you sure you want to delete this record?",
          style: TextStyle(fontSize: 18),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed) {
      await dbHelper.deleteInspection(widget.inspection.id!);
      Navigator.pop(context, true); // return to previous screen
    }
  }

  // -------------------------------
  // OPEN LOCATION IN MAP
  // -------------------------------
  Future<void> _openMap() async {
    final lat = widget.inspection.latitude;
    final lng = widget.inspection.longitude;
    final url = Uri.parse(
      "https://www.google.com/maps/search/?api=1&query=$lat,$lng",
    );

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Could not open map")));
    }
  }

  // -------------------------------
  // UPDATE INSPECTION
  // -------------------------------
  Future<void> _updateInspection() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            AddInspection(inspectionToEdit: widget.inspection),
      ),
    );

    if (result == true) {
      // reload updated data
      final updatedInspection = await dbHelper.getInspectionById(
        widget.inspection.id!,
      );
      if (updatedInspection != null) {
        setState(() {
          widget.inspection.propertyName = updatedInspection.propertyName;
          widget.inspection.description = updatedInspection.description;
          widget.inspection.rating = updatedInspection.rating;
          widget.inspection.latitude = updatedInspection.latitude;
          widget.inspection.longitude = updatedInspection.longitude;
          widget.inspection.dateCreated = updatedInspection.dateCreated;
          widget.inspection.photos = updatedInspection.photos;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final inspection = widget.inspection;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Inspection Details"),
        backgroundColor: Color.fromARGB(255, 190, 166, 237),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Property Name
            Row(
              children: [
                SizedBox(
                  width: MediaQuery.of(context).size.width - 130,
                  child: Text(
                    inspection.propertyName,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                //update button
                IconButton(
                  onPressed: _updateInspection,
                  icon: const Icon(Icons.edit),
                ),
                //delete button
                IconButton(
                  onPressed: _deleteInspection,
                  icon: const Icon(Icons.delete_forever, color: Colors.red),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Rating
            Row(
              children: [
                const Text(
                  "Rating: ",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(inspection.rating),
              ],
            ),
            const SizedBox(height: 8),

            // Date & Time
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 18),
                const SizedBox(width: 6),
                Text(inspection.dateCreated),
              ],
            ),
            const SizedBox(height: 8),

            // GPS
            Row(
              children: [
                const Icon(Icons.location_on, size: 18),
                const SizedBox(width: 6),
                Text(
                  "Lat: ${inspection.latitude}, Lng: ${inspection.longitude}",
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Description
            const Text(
              "Description:",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(inspection.description),
            const SizedBox(height: 16),

            // Photos Gallery
            const Text(
              "Photos:",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            inspection.photos.isEmpty
                ? const Text("No photos available.")
                : SizedBox(
                    height: 120,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: inspection.photos.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              File(inspection.photos[index]),
                              width: 120,
                              height: 120,
                              fit: BoxFit.cover,
                            ),
                          ),
                        );
                      },
                    ),
                  ),

            const SizedBox(height: 24),

            // Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 350,
                  child: ElevatedButton.icon(
                    onPressed: _openMap,
                    icon: const Icon(Icons.map),
                    label: const Text("Show Location"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(197, 196, 206, 255),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
