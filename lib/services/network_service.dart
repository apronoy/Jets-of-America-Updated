import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class NetworkService {
  // Singleton pattern (optional)
  NetworkService._privateConstructor();
  static final NetworkService instance = NetworkService._privateConstructor();

  /// Returns a reusable Network Image Widget
  Widget loadImage({
    required String url,
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    Widget? placeholder,
    Widget? errorWidget,
    bool enableRetry = true,
  }) {
    return CachedNetworkImage(
      imageUrl: url,
      width: width,
      height: height,
      fit: fit,
      placeholder: (context, url) =>
          placeholder ??
          Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
          ),
      errorWidget: (context, url, error) {
        if (enableRetry) {
          return GestureDetector(
            onTap: () {
              // Force refresh
              CachedNetworkImage.evictFromCache(url);
            },
            child:
                errorWidget ??
                Container(
                  color: Colors.grey[300],
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.refresh, color: Colors.black54, size: 30),
                        SizedBox(height: 4),
                        Text(
                          'Tap to retry',
                          style: TextStyle(color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                ),
          );
        }
        return errorWidget ??
            Container(
              color: Colors.grey[300],
              child: const Icon(Icons.image_not_supported),
            );
      },
    );
  }
}
