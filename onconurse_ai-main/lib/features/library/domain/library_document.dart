class LibraryDocument {
  const LibraryDocument({required this.id, required this.title, required this.path, required this.createdAt, this.summary});
  final String id, title, path; final DateTime createdAt; final String? summary;
  Map<String, dynamic> toJson() => {'id':id,'title':title,'path':path,'createdAt':createdAt.toIso8601String(),'summary':summary};
}

