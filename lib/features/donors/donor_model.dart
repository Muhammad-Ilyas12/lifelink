class DonorModel {
  final String id;
  final String name;
  final String? bloodGroup;
  final int? age;
  final String? gender;
  final String? phone;
  final String? imageUrl;
  final String? hospitalArea;
  final double latitude;
  final double longitude;
  final bool isDonor;

  DonorModel({
    required this.id,
    required this.name,
    this.bloodGroup,
    this.age,
    this.gender,
    this.phone,
    this.imageUrl,
    this.hospitalArea,
    this.latitude = 34.0151,
    this.longitude = 71.5249,
    this.isDonor = false,
  });

  factory DonorModel.fromMap(String id, Map<String, dynamic> map) {
    return DonorModel(
      id: id,
      name: map['fullName'] ?? 'Unknown User',
      bloodGroup: map['bloodGroup'],
      age: map['age'],
      gender: map['gender'],
      phone: map['phone'],
      imageUrl: map['imageUrl'],
      hospitalArea: map['hospitalArea'],
      latitude: (map['latitude'] ?? 34.0151).toDouble(),
      longitude: (map['longitude'] ?? 71.5249).toDouble(),
      isDonor: map['isDonor'] ?? false,
    );
  }
}