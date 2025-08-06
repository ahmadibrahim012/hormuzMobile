import 'dart:convert';
import 'package:http/http.dart' as http;
import '../pages/video_model.dart';
import '../pages/channel_model.dart';

class ApiService {
  static const String baseUrl =
      "https://d2p4ou0is754xb.cloudfront.net"; //my base url

  static Future<List<Video>> fetchAmazingVideos(String lang) async {
    final url = Uri.parse("$baseUrl/av_getmobibasevideos?language=$lang");

    final response = await http.get(url);

    print("-------------fetchAmazingVideos response:");
    print(response.body);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      List<Video> allVideos = [];

      if (decoded['Content'] != null) {
        for (var contentItem in decoded['Content']) {
          final videos = contentItem['Videos'];
          if (videos != null) {
            for (var videoGroup in videos) {
              final categoryName = videoGroup['CategoryNameAr'] ?? 'Unknown';
              final innerContent = videoGroup['Content'];
              if (innerContent != null) {
                for (var videoJson in innerContent) {
                  // Inject category manually
                  videoJson['CategoryNameAr'] = categoryName;
                  allVideos.add(Video.fromJson(videoJson));
                }
              }
            }
          }
        }
      }

      return allVideos;
    } else {
      throw Exception("Failed to load videos");
    }
  }

  static Future<String> getVideoStreamUrl(String id) async {
    final url = Uri.parse("$baseUrl/av_getstreamvideo?id=$id");
    final response = await http.get(url);

    print("--------------getVideoStreamUrl response:");
    print(response.body);

    if (response.statusCode == 200) {
      final streamUrl = jsonDecode(response.body);
      return streamUrl;
    } else {
      throw Exception("Failed to get stream URL");
    }
  }

  static Future<List<Channel>> fetchLiveChannels() async {
    final url = Uri.parse("$baseUrl/av_tvchannels");
    final response = await http.get(url);

    print(" --------------fetchLiveChannels response: ${response.body}");

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      final List<dynamic> channelList = decoded['Channels'] ?? [];

      return channelList.map((e) => Channel.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load channels");
    }
  }
}
