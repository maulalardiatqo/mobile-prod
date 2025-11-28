import 'package:flutter/material.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';

class ImagePreviewPage extends StatelessWidget {
  final String url;

  ImagePreviewPage({required this.url});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Image Preview'),
        elevation: 0,
        backgroundColor: Color.fromRGBO(12, 23, 79, 1),
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: FutureBuilder(
          future: precacheImage(NetworkImage(url), context),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return CircularProgressIndicator(); // Show loading indicator
            } else if (snapshot.hasError) {
              return Text('Error loading image');
            } else {
              return PhotoView(
                imageProvider: NetworkImage(url),
                backgroundDecoration: BoxDecoration(
                  color: Colors.black,
                ),
                minScale: PhotoViewComputedScale.contained * 0.8,
                maxScale: PhotoViewComputedScale.covered * 2,
              ); // Show the loaded image
            }
          },
        ),
      ),
    );
  }
}
