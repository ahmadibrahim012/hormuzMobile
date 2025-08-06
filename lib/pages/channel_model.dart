class Channel {
  final String id;
  final String name;
  final String streamUrl;
  final String thumbnail;

  Channel({
    required this.id,
    required this.name,
    required this.streamUrl,
    required this.thumbnail,
  });

  factory Channel.fromJson(Map<String, dynamic> json) {
    return Channel(
      id: json['ChannelId'].toString(),
      name: json['ChannelName'] ?? '',
      streamUrl: json['ChannelURL'] ?? '',
      thumbnail: json['ChannelThumbnail'] ?? '',
    );
  }
}
