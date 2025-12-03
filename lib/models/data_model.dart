abstract class DataModel {
  Map<String, dynamic> toMap();
  DataModel fromMap(Map<String, dynamic> map) {
    throw UnimplementedError();
  }
}
