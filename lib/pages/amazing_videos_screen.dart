import 'package:flutter/material.dart';
import 'package:secondapp/api/api_service.dart';
import 'package:secondapp/pages/video_model.dart';
import 'package:secondapp/pages/video_player_screen.dart';

class AmazingVideosScreen extends StatefulWidget {
  const AmazingVideosScreen({super.key});

  @override
  State<AmazingVideosScreen> createState() => _AmazingVideosScreenState();
}

class _AmazingVideosScreenState extends State<AmazingVideosScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<String> categories = const [
    "Chef Eric's Culinary Classroom",
    "Frag TV",
    "Extreme Movies",
  ];

  @override
  void initState() {
    _tabController = TabController(length: categories.length, vsync: this);
    super.initState();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Video>>(
      future: ApiService.fetchAmazingVideos("en"),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Colors.white,
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            body: Center(child: Text("Error: ${snapshot.error}")),
          );
        }

        final allVideos = snapshot.data ?? [];

        final Map<String, List<Video>> groupedVideos = {
          for (var category in categories) category: [],
        };

        for (var video in allVideos) {
          if (groupedVideos.containsKey(video.categoryNameAr)) {
            groupedVideos[video.categoryNameAr]!.add(video);
          }
        }

        return Scaffold(
          body: Column(
            children: [
              // The TabBar (moved outside AppBar)
              Container(
                color: Colors.deepOrangeAccent,
                child: TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  indicatorColor: Colors.white,
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white70,
                  labelStyle: const TextStyle(fontWeight: FontWeight.bold),
                  tabs: categories.map((name) => Tab(text: name)).toList(),
                ),
              ),

              // The TabBarView
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: categories.map((category) {
                    final videos = groupedVideos[category] ?? [];

                    if (videos.isEmpty) {
                      return const Center(child: Text("No videos found"));
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: videos.length,
                      itemBuilder: (context, index) {
                        final video = videos[index];
                        return Card(
                          elevation: 3,
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          child: ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Image.network(
                                video.thumbnail,
                                width: 100,
                                height: 60,
                                fit: BoxFit.cover,
                              ),
                            ),
                            title: Text(video.title),
                            onTap: () async {
                              final url = await ApiService.getVideoStreamUrl(
                                video.id.toString(),
                              );
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => VideoPlayerScreen(url: url),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
