class ArticleModel {
  String? auther;
  String? titel;
  String? description;
  String? image;
  String? data;
  String? con;
  String? url;

  String get heroTag => url?.isNotEmpty == true
      ? url!
      : '${titel ?? description ?? 'news'}-${data ?? ''}';

  ArticleModel({
    this.auther,
    this.data,
    this.description,
    this.image,
    this.titel,
    this.con,
    this.url,
  });
  ArticleModel.fromJson(Map<String, dynamic> json) {
    auther = json['author'];
    image = json['urlToImage'];
    titel = json['title'];
    description = json['description'];
    data = json['publishedAt'];
    con = json['content'];
    url = json['url'];
  }

  ArticleModel.fromMap(Map<String, dynamic> map)
    : auther = map['author'] as String?,
      titel = map['title'] as String?,
      description = map['description'] as String?,
      image = map['image'] as String?,
      data = map['date'] as String?,
      con = map['content'] as String?,
      url = map['url'] as String?;

  Map<String, dynamic> toMap() => {
    'author': auther,
    'title': titel,
    'description': description,
    'image': image,
    'date': data,
    'content': con,
    'url': url,
  };
}
