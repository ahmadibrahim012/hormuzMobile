import 'package:flutter/material.dart';
import 'package:secondapp/api/api_service.dart';
import 'package:secondapp/pages/channel_model.dart';
import 'package:secondapp/pages/video_player_screen.dart';

class LiveChannelsScreen extends StatelessWidget {
  const LiveChannelsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Channel>>(
      future: ApiService.fetchLiveChannels(),

      ///wait the response of the API (fetchLiveChannels OBJECT)
      builder: (context, snapshot) {
        // snapshot represent the current state of the future object
        if (snapshot.connectionState == ConnectionState.waiting)
          return const Center(
            child: CircularProgressIndicator(),
          ); //in waiting to show a load icon
        if (snapshot.hasError)
          return Center(child: Text("Error: ${snapshot.error}"));

        final channels = snapshot.data ?? []; //data is ready to be show

        return ListView.builder(
          itemCount: channels.length,
          itemBuilder: (context, index) {
            final channel = channels[index];
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 50),
              child: ListTile(
                leading: Image.network(
                  channel.thumbnail,
                  width: 150,
                  fit: BoxFit.cover,
                ),
                title: Text(channel.name),

                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => VideoPlayerScreen(url: channel.streamUrl),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}
