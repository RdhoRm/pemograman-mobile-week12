class UserModel {
  String? title;
  String? description;
  String? id;

  UserModel({this.title, this.description, this.id});

  UserModel.fromJson(Map<String, dynamic> json) {
    title = json['title'];
    description = json['description'];
    id = json['id'];
  }

  Map<String, dynamic> toJson() {
    return {'title': title, 'description': description, 'id': id};
  }
}
