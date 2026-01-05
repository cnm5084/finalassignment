class Inspection {
  int? id;
  String propertyName;
  String description;
  String rating;
  double latitude;
  double longitude;
  String dateCreated;
  List<String> photos; // store file paths as list

  Inspection({
    this.id,
    required this.propertyName,
    required this.description,
    required this.rating,
    required this.latitude,
    required this.longitude,
    required this.dateCreated,
    required this.photos,
  });

  /// Convert to Map for DB storage
  /// photos stored as comma-separated string in TEXT column
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'property_name': propertyName,
      'description': description,
      'rating': rating,
      'latitude': latitude,
      'longitude': longitude,
      'date_created': dateCreated,
      'photos': photos.join(','), // store as CSV
    };
  }

  /// Create object from DB Map
  factory Inspection.fromMap(Map<String, dynamic> map) {
    String photoString = map['photos'] ?? '';
    List<String> photoList =
        photoString.isEmpty ? [] : photoString.split(','); // parse CSV

    return Inspection(
      id: map['id'],
      propertyName: map['property_name'],
      description: map['description'],
      rating: map['rating'],
      latitude: map['latitude'],
      longitude: map['longitude'],
      dateCreated: map['date_created'],
      photos: photoList,
    );
  }
}
