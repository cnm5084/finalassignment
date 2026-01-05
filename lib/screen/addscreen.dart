import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import '../dbservice/databasehelper.dart';
import '../dbservice/inspection.dart';

class AddInspection extends StatefulWidget {
  final Inspection? inspectionToEdit;
  const AddInspection({super.key, this.inspectionToEdit});

  @override
  State<AddInspection> createState() => _AddInspectionState();
}

class _AddInspectionState extends State<AddInspection> {
  @override
  void initState() {
    super.initState();
    if (widget.inspectionToEdit != null) {
      final insp = widget.inspectionToEdit!;
      propertyController.text = insp.propertyName;
      descriptionController.text = insp.description;
      rating = insp.rating;
      photos.addAll(insp.photos);
      latitude = insp.latitude;
      longitude = insp.longitude;
    }
  }

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController propertyController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  final ImagePicker picker = ImagePicker();
  final List<String> photos = [];

  String rating = "Good";
  double? latitude;
  double? longitude;

  final DatabaseHelper dbHelper = DatabaseHelper();

  // -----------------------------
  // TAKE PHOTO
  // -----------------------------
  Future<void> _takePhoto() async {
    final XFile? image = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 70,
    );
    if (image != null) {
      setState(() => photos.add(image.path));
    }
  }

  // -----------------------------
  // GET GPS LOCATION
  // -----------------------------
  Future<bool> _getLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showMessage("Location services are disabled");
        return false;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _showMessage("Location permission denied");
          return false;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        _showMessage(
          "Location permission permanently denied. Enable it in Settings.",
        );
        return false;
      }

      Position pos = await Geolocator.getCurrentPosition(
        // ignore: deprecated_member_use
        desiredAccuracy: LocationAccuracy.high,
      );

      latitude = pos.latitude;
      longitude = pos.longitude;
      return true;
    } catch (e) {
      _showMessage("Failed to get location: $e");
      return false;
    }
  }

  // SAVE INSPECTION TO DATABASE
  Future<void> _saveInspection() async {
    if (!_formKey.currentState!.validate()) return;

    if (photos.length < 3) {
      _showMessage("Minimum 3 photos required");
      return;
    }

    bool locationOk = await _getLocation();
    if (!locationOk) return;

    DateTime now = DateTime.now();
    String dateTime =
        "${now.day.toString().padLeft(2, '0')}/"
        "${now.month.toString().padLeft(2, '0')}/"
        "${now.year} "
        "${now.hour.toString().padLeft(2, '0')}:"
        "${now.minute.toString().padLeft(2, '0')}";

    if (widget.inspectionToEdit == null) {
      Inspection inspection = Inspection(
        propertyName: propertyController.text.trim(),
        description: descriptionController.text.trim(),
        rating: rating,
        latitude: latitude!,
        longitude: longitude!,
        dateCreated: dateTime,
        photos: photos,
      );
      await dbHelper.insertInspection(inspection);
    } else {
      Inspection inspection = Inspection(
        id: widget.inspectionToEdit!.id,
        propertyName: propertyController.text.trim(),
        description: descriptionController.text.trim(),
        rating: rating,
        latitude: latitude!,
        longitude: longitude!,
        dateCreated: widget.inspectionToEdit!.dateCreated,
        photos: photos,
      );
      await dbHelper.updateInspection(inspection);
    }
    _showMessage("Inspection saved successfully");
    // ignore: use_build_context_synchronously
    Navigator.pop(context);
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.inspectionToEdit == null
              ? "New Inspection"
              : "Update Inspection",
        ),
        backgroundColor: Color.fromARGB(255, 190, 166, 237),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Property Name
              TextFormField(
                controller: propertyController,
                decoration: const InputDecoration(
                  labelText: "Property Name / Address",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? "Required field" : null,
              ),
              const SizedBox(height: 12),

              // Description
              TextFormField(
                controller: descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: "Inspection Description",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? "Required field" : null,
              ),
              const SizedBox(height: 12),

              // Rating
              DropdownButtonFormField<String>(
                initialValue: rating,
                decoration: const InputDecoration(
                  labelText: "Overall Rating",
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: "Excellent",
                    child: Text("Excellent"),
                  ),
                  DropdownMenuItem(value: "Good", child: Text("Good")),
                  DropdownMenuItem(value: "Fair", child: Text("Fair")),
                  DropdownMenuItem(value: "Poor", child: Text("Poor")),
                ],
                onChanged: (value) => setState(() => rating = value!),
              ),
              const SizedBox(height: 16),

              // Photos
              const Text(
                "Inspection Photos (Minimum 3)",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  ...photos.map(
                    (path) => ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        File(path),
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.camera_alt, size: 36),
                    onPressed: _takePhoto,
                  ),
                ],
              ),
              
              const SizedBox(height: 20),

              // Date & Time
              Row(
                children: [
                  const Icon(Icons.calendar_today),
                  const SizedBox(width: 10),
                  Text(
                    "${DateTime.now().day.toString().padLeft(2, '0')}/"
                    "${DateTime.now().month.toString().padLeft(2, '0')}/"
                    "${DateTime.now().year} "
                    "${DateTime.now().hour.toString().padLeft(2, '0')}:"
                    "${DateTime.now().minute.toString().padLeft(2, '0')}",
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // GPS
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.location_on),
                title: const Text("GPS Coordinates"),
                subtitle: latitude != null && longitude != null
                    ? Text("Lat: $latitude\nLng: $longitude")
                    : const Text("Will be detected on save"),
              ),

              const SizedBox(height: 24),

              // Save Button
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 300,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _saveInspection,
                      icon: const Icon(Icons.save),
                      label: Text(
                        widget.inspectionToEdit == null
                            ? "Save Inspection"
                            : "Update Inspection",
                        style: TextStyle(fontSize: 18),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color.fromARGB(255, 215, 201, 244),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
