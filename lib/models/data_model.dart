abstract class DataModel {
  Map<String, dynamic> toMap();
  factory DataModel.fromMap(Map<String, dynamic> map) {
    throw UnimplementedError();
  }
}
