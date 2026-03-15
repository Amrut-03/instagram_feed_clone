import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A horizontal list of story circles mimicking Instagram's story bar.
class StoryBarWidget extends StatelessWidget {
  const StoryBarWidget({super.key});

  static final List<Map<String, String>> _stories = List.generate(10, (i) {
    final users = [
      'your_story', 'alex.travels', 'mia.photo', 'john.doe',
      'sara.art', 'luke.videos', 'emily.j', 'tom.k', 'anna.m', 'chris.p',
    ];
    return {
      'username': users[i],
      'avatar': 'https://i.pravatar.cc/150?img=${i + 1}',
    };
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120.h,
      color: Colors.black,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 8.w),
        itemCount: _stories.length,
        itemBuilder: (context, index) {
          final story = _stories[index];
          final isFirst = index == 0;
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 6.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                        padding: EdgeInsets.all(3.w),
                        decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isFirst ? Colors.grey.shade700 : null,
                        gradient: !isFirst
                            ? const LinearGradient(
                                colors: [
                                  Color.fromARGB(255, 238, 255, 0),
                                  Color.fromARGB(255, 252, 240, 69),
                                  Color.fromARGB(255, 242, 114, 45),
                                  Color.fromARGB(255, 243, 40, 4),
                                  Color.fromARGB(255, 228, 12, 232),
                                  Color.fromARGB(255, 96, 15, 236),
                                ],
                                begin: Alignment.bottomLeft,
                                end: Alignment.topRight,
                              )
                            : null,
                        ),
                        child: 
                        Container(
                          width: 85.w,
                          height: 85.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.black, width: 3),
                          ),
                          child: ClipOval(
                            child: CachedNetworkImage(
                              imageUrl: story['avatar']!,
                              fit: BoxFit.cover,
                              // Grey circle while avatar loads
                              placeholder: (context, url) => Container(
                                color: const Color(0xFF2A2A2A),
                              ),
                              // Person icon if avatar URL fails
                              errorWidget: (context, url, error) => Container(
                                color: const Color(0xFF2A2A2A),
                                child: const Icon(
                                  Icons.person,
                                  color: Colors.white38,
                                  size: 24,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (isFirst)
                      Positioned(
                        bottom: 2,
                        right: 2,
                        child: Container(
                          width: 27,
                          height: 27,
                          decoration: BoxDecoration(
                            color:Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.black, width: 2),
                          ),
                          child: const Icon(Icons.add, color: Colors.black, size: 17),
                        ),
                      ),
                  ],
                ),
                Text(
                  isFirst ? 'Your story' : story['username']!,
                  style: TextStyle(
                    color:
                        isFirst ? Colors.grey.shade600 : Colors.grey.shade400,
                    fontSize: 10.sp,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
