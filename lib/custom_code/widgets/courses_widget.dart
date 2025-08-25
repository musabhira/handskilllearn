// Automatic FlutterFlow imports
import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'index.dart'; // Imports other custom widgets
import 'package:flutter/material.dart';
// Begin custom widget code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

// Set your widget name, define your parameter, and then add the
// boilerplate code using the green button on the right!
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'index.dart';

import 'package:cached_network_image/cached_network_image.dart';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:handskilllearn/flutter_flow/flutter_flow_video_player.dart';

class CoursesWidget extends StatefulWidget {
  const CoursesWidget({
    super.key,
    this.width,
    this.height,
  });

  final double? width;
  final double? height;

  @override
  State<CoursesWidget> createState() => _CoursesWidgetState();
}

final supabase = SupaFlow.client;

class _CoursesWidgetState extends State<CoursesWidget> {
  final supabase = SupaFlow.client;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  List<Map<String, dynamic>> courses = [];
  List<Map<String, dynamic>> filteredCourses = [];
  bool isLoading = true;
  bool isSearching = false;
  String? error;
  String searchQuery = '';

  void _navigateToCourseDetail(
      BuildContext context, Map<String, dynamic> course) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            CourseDetailPage(courseId: course['course_id'] ?? ''),
      ),
    );
  }

  Future<void> loadCourses() async {
    try {
      safeSetState(() {
        isLoading = true;
        error = null;
      });

      final response = await supabase.from('allcourses').select();

      if (mounted) {
        final allCourses = List<Map<String, dynamic>>.from(response);
        final uniqueTitles = <String>{};
        final uniqueCourses = <Map<String, dynamic>>[];

        for (final course in allCourses) {
          final title = course['course_title'] as String;
          if (!uniqueTitles.contains(title)) {
            uniqueTitles.add(title);
            uniqueCourses.add(course);
          }
        }

        safeSetState(() {
          courses = uniqueCourses;
          filteredCourses = uniqueCourses;
          isLoading = false;
        });
      }
    } catch (e) {
      print(e);
      if (mounted) {
        safeSetState(() {
          error = 'Error fetching courses: $e';
          isLoading = false;
        });
      }
    }
  }

  void _searchCourses(String query) {
    setState(() {
      searchQuery = query;
      if (query.isEmpty) {
        filteredCourses = courses;
      } else {
        filteredCourses = courses.where((course) {
          final title = course['course_title']?.toString().toLowerCase() ?? '';
          final description =
              course['course_description']?.toString().toLowerCase() ?? '';
          final language =
              course['course_language']?.toString().toLowerCase() ?? '';
          final searchLower = query.toLowerCase();

          return title.contains(searchLower) ||
              description.contains(searchLower) ||
              language.contains(searchLower);
        }).toList();
      }
    });
  }

  void _toggleSearch() {
    setState(() {
      isSearching = !isSearching;
      if (!isSearching) {
        _searchController.clear();
        searchQuery = '';
        filteredCourses = courses;
      }
    });

    if (isSearching) {
      Future.delayed(const Duration(milliseconds: 300), () {
        _searchFocusNode.requestFocus();
      });
    }
  }

  @override
  void initState() {
    super.initState();
    loadCourses();
    _searchController.addListener(() {
      _searchCourses(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Widget _buildSearchBar() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.8),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(
            color: Colors.yellow.withOpacity(0.4),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.yellow.withOpacity(0.1),
              blurRadius: 15,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: TextField(
          controller: _searchController,
          focusNode: _searchFocusNode,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
          ),
          decoration: InputDecoration(
            hintText: 'Search courses, topics, language...',
            hintStyle: TextStyle(
              color: Colors.grey.shade400,
              fontSize: 16,
            ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 16,
            ),
            prefixIcon: Container(
              padding: const EdgeInsets.all(12),
              child: Icon(
                Icons.search_rounded,
                color: Colors.yellow.shade300,
                size: 22,
              ),
            ),
            suffixIcon: searchQuery.isNotEmpty
                ? GestureDetector(
                    onTap: () {
                      _searchController.clear();
                      _searchCourses('');
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      child: Icon(
                        Icons.clear_rounded,
                        color: Colors.grey.shade400,
                        size: 20,
                      ),
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    if (searchQuery.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Row(
          children: [
            Icon(
              Icons.filter_list_rounded,
              color: Colors.yellow.shade300,
              size: 18,
            ),
            const SizedBox(width: 8),
            Text(
              '${filteredCourses.length} result${filteredCourses.length == 1 ? '' : 's'} found',
              style: TextStyle(
                color: Colors.yellow.shade200,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (searchQuery.isNotEmpty) ...[
              const SizedBox(width: 8),
              Text(
                'for "$searchQuery"',
                style: TextStyle(
                  color: Colors.grey.shade400,
                  fontSize: 14,
                ),
              ),
            ],
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.black87,
              Color.fromARGB(255, 0, 0, 0),
              Colors.black87,
            ],
          ),
        ),
        child: CustomScrollView(
          slivers: [
            // App Bar with Welcome Section
            SliverAppBar(
              expandedHeight: isSearching ? 250 : 200,
              floating: false,
              pinned: true,
              backgroundColor: Colors.transparent,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color.fromARGB(255, 30, 30, 30),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.yellow.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Colors.yellow.withOpacity(0.3),
                                    width: 1,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.school_rounded,
                                  color: Colors.yellow,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Welcome Back!',
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.yellow.shade200,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const Text(
                                      'Continue Learning',
                                      style: TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        height: 1.2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          if (!isSearching)
                            GestureDetector(
                              onTap: _toggleSearch,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 12),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.3),
                                  borderRadius: BorderRadius.circular(25),
                                  border: Border.all(
                                    color: Colors.yellow.withOpacity(0.2),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.search_rounded,
                                      color: Colors.yellow.shade300,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      'Search courses...',
                                      style: TextStyle(
                                        color: Colors.grey.shade400,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          if (isSearching)
                            Column(
                              children: [
                                const SizedBox(height: 8),
                                _buildSearchBar(),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Search Results Info
            if (isSearching)
              SliverToBoxAdapter(
                child: _buildSearchResults(),
              ),

            // Courses Section Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          searchQuery.isNotEmpty
                              ? 'Search Results'
                              : 'Featured Courses',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          height: 3,
                          width: 60,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.yellow, Colors.yellow.shade700],
                            ),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ],
                    ),
                    if (!isLoading && filteredCourses.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.yellow.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.yellow.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          '${filteredCourses.length} courses',
                          style: TextStyle(
                            color: Colors.yellow.shade200,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Courses List
            SliverToBoxAdapter(
              child: RefreshIndicator(
                onRefresh: loadCourses,
                color: Colors.yellow,
                backgroundColor: Colors.black87,
                child: isLoading
                    ? Container(
                        height: 300,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircularProgressIndicator(
                                color: Colors.yellow,
                                strokeWidth: 3,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Loading amazing courses...',
                                style: TextStyle(
                                  color: Colors.yellow.shade200,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : error != null
                        ? Container(
                            height: 300,
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: Colors.red.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: Colors.red.withOpacity(0.3),
                                        width: 1,
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.error_outline_rounded,
                                      color: Colors.red.shade300,
                                      size: 32,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Oops! Something went wrong',
                                    style: TextStyle(
                                      color: Colors.red.shade300,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    error!,
                                    style: TextStyle(
                                      color: Colors.grey.shade400,
                                      fontSize: 14,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          )
                        : filteredCourses.isEmpty
                            ? Container(
                                height: 300,
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(20),
                                        decoration: BoxDecoration(
                                          color: Colors.yellow.withOpacity(0.1),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          border: Border.all(
                                            color:
                                                Colors.yellow.withOpacity(0.3),
                                            width: 1,
                                          ),
                                        ),
                                        child: Icon(
                                          searchQuery.isNotEmpty
                                              ? Icons.search_off_rounded
                                              : Icons.school_outlined,
                                          color: Colors.yellow.shade300,
                                          size: 48,
                                        ),
                                      ),
                                      const SizedBox(height: 20),
                                      Text(
                                        searchQuery.isNotEmpty
                                            ? 'No courses found'
                                            : 'No courses available',
                                        style: TextStyle(
                                          color: Colors.yellow.shade200,
                                          fontSize: 20,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        searchQuery.isNotEmpty
                                            ? 'Try adjusting your search terms'
                                            : 'Check back later for new courses',
                                        style: TextStyle(
                                          color: Colors.grey.shade400,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                itemCount: filteredCourses.length,
                                itemBuilder: (context, index) {
                                  final course = filteredCourses[index];
                                  final courseId = course['course_id'];

                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 16),
                                    child: GestureDetector(
                                      onTap: () => _navigateToCourseDetail(
                                          context, course),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: Colors.black,
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          border: Border.all(
                                            color:
                                                Colors.yellow.withOpacity(0.1),
                                            width: 1,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color:
                                                  Colors.black.withOpacity(0.5),
                                              blurRadius: 15,
                                              offset: const Offset(0, 8),
                                            ),
                                            BoxShadow(
                                              color: Colors.yellow
                                                  .withOpacity(0.05),
                                              blurRadius: 20,
                                              offset: const Offset(0, -2),
                                            ),
                                          ],
                                        ),
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          child: Column(
                                            children: [
                                              Container(
                                                height: 120,
                                                child: Row(
                                                  children: [
                                                    // Image Section
                                                    Container(
                                                      width: 180,
                                                      child: Stack(
                                                        children: [
                                                          Container(
                                                            width:
                                                                double.infinity,
                                                            height:
                                                                double.infinity,
                                                            child: ClipRRect(
                                                              borderRadius:
                                                                  const BorderRadius
                                                                      .only(
                                                                topLeft: Radius
                                                                    .circular(
                                                                        16),
                                                                bottomLeft: Radius
                                                                    .circular(
                                                                        16),
                                                              ),
                                                              child:
                                                                  CachedNetworkImage(
                                                                imageUrl: course[
                                                                        'course_thumbnail'] ??
                                                                    '',
                                                                fit: BoxFit
                                                                    .cover,
                                                                placeholder:
                                                                    (context,
                                                                            url) =>
                                                                        Container(
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    gradient:
                                                                        LinearGradient(
                                                                      begin: Alignment
                                                                          .topLeft,
                                                                      end: Alignment
                                                                          .bottomRight,
                                                                      colors: [
                                                                        Colors
                                                                            .grey
                                                                            .shade800,
                                                                        Colors
                                                                            .grey
                                                                            .shade900,
                                                                      ],
                                                                    ),
                                                                  ),
                                                                  child:
                                                                      const Column(
                                                                    mainAxisAlignment:
                                                                        MainAxisAlignment
                                                                            .center,
                                                                    children: [
                                                                      Icon(
                                                                        Icons
                                                                            .image_outlined,
                                                                        color: Colors
                                                                            .yellow,
                                                                        size:
                                                                            40,
                                                                      ),
                                                                      SizedBox(
                                                                          height:
                                                                              8),
                                                                      Text(
                                                                        'Loading...',
                                                                        style:
                                                                            TextStyle(
                                                                          color:
                                                                              Colors.white,
                                                                          fontSize:
                                                                              12,
                                                                          fontWeight:
                                                                              FontWeight.w500,
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                                errorWidget: (context,
                                                                        url,
                                                                        error) =>
                                                                    Container(
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    gradient:
                                                                        LinearGradient(
                                                                      begin: Alignment
                                                                          .topLeft,
                                                                      end: Alignment
                                                                          .bottomRight,
                                                                      colors: [
                                                                        Colors
                                                                            .grey
                                                                            .shade800,
                                                                        Colors
                                                                            .grey
                                                                            .shade900,
                                                                      ],
                                                                    ),
                                                                  ),
                                                                  child:
                                                                      const Column(
                                                                    mainAxisAlignment:
                                                                        MainAxisAlignment
                                                                            .center,
                                                                    children: [
                                                                      Icon(
                                                                        Icons
                                                                            .broken_image_outlined,
                                                                        color: Colors
                                                                            .yellow,
                                                                        size:
                                                                            40,
                                                                      ),
                                                                      SizedBox(
                                                                          height:
                                                                              8),
                                                                      Text(
                                                                        'No Image',
                                                                        style:
                                                                            TextStyle(
                                                                          color:
                                                                              Colors.white,
                                                                          fontSize:
                                                                              12,
                                                                          fontWeight:
                                                                              FontWeight.w500,
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                          // Gradient Overlay
                                                          Container(
                                                            decoration:
                                                                BoxDecoration(
                                                              gradient:
                                                                  LinearGradient(
                                                                begin: Alignment
                                                                    .topRight,
                                                                end: Alignment
                                                                    .bottomLeft,
                                                                colors: [
                                                                  Colors
                                                                      .transparent,
                                                                  Colors.black
                                                                      .withOpacity(
                                                                          0.1),
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                          // Favorite Button
                                                          Positioned(
                                                            top: 12,
                                                            right: 12,
                                                            child: Container(
                                                              decoration:
                                                                  BoxDecoration(
                                                                color: Colors
                                                                    .black
                                                                    .withOpacity(
                                                                        0.8),
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            12),
                                                                border:
                                                                    Border.all(
                                                                  color: Colors
                                                                      .yellow
                                                                      .withOpacity(
                                                                          0.3),
                                                                  width: 1,
                                                                ),
                                                              ),
                                                              child: FavoriteButton(
                                                                  courseId:
                                                                      courseId ??
                                                                          ''),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    // Content Section
                                                    Expanded(
                                                      child: Container(
                                                        padding:
                                                            const EdgeInsets
                                                                .all(16),
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .spaceBetween,
                                                          children: [
                                                            Column(
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .start,
                                                              children: [
                                                                // Course Title
                                                                Text(
                                                                  course['course_title'] ??
                                                                      'Untitled Course',
                                                                  style:
                                                                      const TextStyle(
                                                                    fontSize:
                                                                        16,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .bold,
                                                                    color: Colors
                                                                        .white,
                                                                    height: 1.3,
                                                                  ),
                                                                  maxLines: 2,
                                                                  overflow:
                                                                      TextOverflow
                                                                          .ellipsis,
                                                                ),
                                                                const SizedBox(
                                                                    height: 8),
                                                                // Price Row
                                                                Row(
                                                                  children: [
                                                                    Container(
                                                                      padding: const EdgeInsets
                                                                          .symmetric(
                                                                          horizontal:
                                                                              8,
                                                                          vertical:
                                                                              4),
                                                                      decoration:
                                                                          BoxDecoration(
                                                                        gradient:
                                                                            LinearGradient(
                                                                          colors: [
                                                                            Colors.yellow,
                                                                            Colors.yellow.shade700
                                                                          ],
                                                                        ),
                                                                        borderRadius:
                                                                            BorderRadius.circular(8),
                                                                      ),
                                                                      child:
                                                                          Row(
                                                                        mainAxisSize:
                                                                            MainAxisSize.min,
                                                                        children: [
                                                                          const Icon(
                                                                            Icons.currency_rupee,
                                                                            color:
                                                                                Colors.black,
                                                                            size:
                                                                                14,
                                                                          ),
                                                                          Text(
                                                                            '${course['course_price'] ?? 'Free'}',
                                                                            style:
                                                                                const TextStyle(
                                                                              color: Colors.black,
                                                                              fontWeight: FontWeight.bold,
                                                                              fontSize: 12,
                                                                            ),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ),
                                                                    if (course['course_retail_price'] !=
                                                                            null &&
                                                                        course['course_retail_price']
                                                                            .toString()
                                                                            .isNotEmpty) ...[
                                                                      const SizedBox(
                                                                          width:
                                                                              8),
                                                                      Text(
                                                                        '₹${course['course_retail_price']}',
                                                                        style:
                                                                            const TextStyle(
                                                                          color: Color.fromARGB(
                                                                              255,
                                                                              176,
                                                                              176,
                                                                              176),
                                                                          fontSize:
                                                                              11,
                                                                          decoration:
                                                                              TextDecoration.lineThrough,
                                                                          decorationColor:
                                                                              Colors.yellow,
                                                                          decorationThickness:
                                                                              2,
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  ],
                                                                ),
                                                              ],
                                                            ),
                                                            // Language
                                                            if (course['course_language'] !=
                                                                    null &&
                                                                course['course_language']
                                                                    .toString()
                                                                    .isNotEmpty)
                                                              Container(
                                                                padding: const EdgeInsets
                                                                    .symmetric(
                                                                    horizontal:
                                                                        8,
                                                                    vertical:
                                                                        4),
                                                                decoration:
                                                                    BoxDecoration(
                                                                  color: Colors
                                                                      .yellow
                                                                      .withOpacity(
                                                                          0.1),
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              6),
                                                                  border: Border
                                                                      .all(
                                                                    color: Colors
                                                                        .yellow
                                                                        .withOpacity(
                                                                            0.3),
                                                                    width: 1,
                                                                  ),
                                                                ),
                                                                child: Row(
                                                                  mainAxisSize:
                                                                      MainAxisSize
                                                                          .min,
                                                                  children: [
                                                                    Icon(
                                                                      Icons
                                                                          .language,
                                                                      color: Colors
                                                                          .yellow
                                                                          .shade300,
                                                                      size: 12,
                                                                    ),
                                                                    const SizedBox(
                                                                        width:
                                                                            4),
                                                                    Text(
                                                                      course['course_language'] ??
                                                                          '',
                                                                      style:
                                                                          TextStyle(
                                                                        color: Colors
                                                                            .yellow
                                                                            .shade200,
                                                                        fontSize:
                                                                            11,
                                                                        fontWeight:
                                                                            FontWeight.w500,
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              // Description
                                              if (course['course_description'] !=
                                                      null &&
                                                  course['course_description']
                                                      .toString()
                                                      .isNotEmpty)
                                                Container(
                                                  width: double.infinity,
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 16,
                                                      vertical: 12),
                                                  decoration: BoxDecoration(
                                                    color: Colors.black
                                                        .withOpacity(0.3),
                                                    border: Border(
                                                      top: BorderSide(
                                                        color: Colors.yellow
                                                            .withOpacity(0.1),
                                                        width: 1,
                                                      ),
                                                    ),
                                                  ),
                                                  child: Text(
                                                    course['course_description'] ??
                                                        'No description available',
                                                    style: TextStyle(
                                                      color:
                                                          Colors.grey.shade300,
                                                      fontSize: 13,
                                                      height: 1.4,
                                                    ),
                                                    maxLines: 2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              // Start Learning Button
                                              Container(
                                                padding:
                                                    const EdgeInsets.all(16),
                                                child: Container(
                                                  width: double.infinity,
                                                  height: 44,
                                                  decoration: BoxDecoration(
                                                    gradient: LinearGradient(
                                                      colors: [
                                                        Colors.yellow,
                                                        Colors.yellow.shade600
                                                      ],
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12),
                                                    boxShadow: [
                                                      BoxShadow(
                                                        color: Colors.yellow
                                                            .withOpacity(0.3),
                                                        blurRadius: 8,
                                                        offset:
                                                            const Offset(0, 4),
                                                      ),
                                                    ],
                                                  ),
                                                  child: Material(
                                                    color: Colors.transparent,
                                                    child: InkWell(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              12),
                                                      onTap: () =>
                                                          _navigateToCourseDetail(
                                                              context, course),
                                                      child: Container(
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                horizontal: 16),
                                                        child: const Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          children: [
                                                            Icon(
                                                              Icons
                                                                  .play_arrow_rounded,
                                                              color:
                                                                  Colors.black,
                                                              size: 22,
                                                            ),
                                                            SizedBox(width: 12),
                                                            Text(
                                                              'Start Learning',
                                                              style: TextStyle(
                                                                color: Colors
                                                                    .black,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                fontSize: 16,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
              ),
            ),

            // Bottom Spacing
            const SliverToBoxAdapter(
              child: SizedBox(height: 40),
            ),
          ],
        ),
      ),
      // Floating Action Button for Search
      floatingActionButton: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        child: FloatingActionButton(
          onPressed: _toggleSearch,
          backgroundColor: Colors.yellow,
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (Widget child, Animation<double> animation) {
              return RotationTransition(
                turns: animation,
                child: ScaleTransition(
                  scale: animation,
                  child: child,
                ),
              );
            },
            child: Icon(
              isSearching ? Icons.close_rounded : Icons.search_rounded,
              key: ValueKey<bool>(isSearching),
              color: Colors.black,
              size: 28,
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}

class FavoriteButton extends StatefulWidget {
  final String courseId;
  const FavoriteButton({super.key, required this.courseId});

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton> {
  bool? isFavorite;
  final supabase = SupaFlow.client;

  @override
  void initState() {
    super.initState();
    _checkFavoriteStatus();
  }

  Future<void> _checkFavoriteStatus() async {
    try {
      final userId = supabase.auth.currentUser?.id;
      if (userId == null) return;

      final response = await supabase
          .from('favorite_courses')
          .select()
          .eq('user_id', userId)
          .eq('course_id', widget.courseId)
          .single();

      if (mounted) {
        safeSetState(() {
          isFavorite = response != null;
        });
      }
    } catch (e) {
      print('Error checking favorite status: $e');
    }
  }

  Future<void> _toggleFavorite() async {
    try {
      final userId = supabase.auth.currentUser?.id;
      if (userId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please log in to add favorites')));
        return;
      }

      safeSetState(() {
        // Optimistically update UI
        isFavorite = !(isFavorite ?? false);
      });

      if (isFavorite!) {
        await supabase
            .from('favorite_courses')
            .insert({'user_id': userId, 'course_id': widget.courseId});
      } else {
        await supabase
            .from('favorite_courses')
            .delete()
            .eq('user_id', userId)
            .eq('course_id', widget.courseId);
      }
    } catch (e) {
      // Revert state if operation failed
      safeSetState(() {
        isFavorite = !(isFavorite ?? false);
      });
      print('Error toggling favorite: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(
        isFavorite ?? false ? Icons.favorite : Icons.favorite_border,
        color: isFavorite ?? false ? Colors.red : Colors.white,
      ),
      onPressed: _toggleFavorite,
    );
  }
}

class CourseDetailPage extends StatefulWidget {
  final String courseId;

  const CourseDetailPage({super.key, required this.courseId});

  @override
  _CourseDetailPageState createState() => _CourseDetailPageState();
}

class _CourseDetailPageState extends State<CourseDetailPage> {
  List<Map<String, dynamic>> lessons = [];
  int currentLessonIndex = 0;
  String currentVideoUrl = '';
  bool isLoading = true;
  bool hasPaidAccess = false;
  String? name;
  List<Map<String, dynamic>> courses = [];
  List<Map<String, dynamic>> filteredCourses = [];
  Map<String, dynamic>? course;

  final supabase = SupaFlow.client;

  @override
  void initState() {
    super.initState();
    loadCourses();
    _fetchLessons();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkPaidAccess(); // If this includes setState or overlay/dialog
    });
  }

  Future<void> loadCourses() async {
    try {
      safeSetState(() {
        isLoading = true;
      });

      final response = await supabase.from('allcourses').select();

      if (mounted) {
        final allCourses = List<Map<String, dynamic>>.from(response);

        // 🔥 Filter by widget.courseId and get the first match
        final foundCourse = allCourses
            .where((course) => course['course_id'] == widget.courseId)
            .firstOrNull;

        safeSetState(() {
          course = foundCourse;
          isLoading = false;
        });

        // Debug prints after state is set
        print('Found course: $course');
        print('Course title: ${course?['course_title']}');
      }
    } catch (e) {
      print('Error loading course: $e');
      if (mounted) {
        safeSetState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> _checkPaidAccess() async {
    try {
      final userId = supabase.auth.currentUser?.id;
      if (userId == null) return;

      final courseId = widget.courseId;

      final response = await supabase
          .from('user_course_access')
          .select('has_paid')
          .eq('user_id', userId)
          .eq('course_id', courseId)
          .maybeSingle();

      if (mounted) {
        setState(() {
          // If record exists and has_paid is true
          hasPaidAccess = response != null && response['has_paid'] == true;
        });
      }
    } catch (e) {
      print('Error checking paid access: $e');
    }
  }

  Future<void> _fetchLessons() async {
    try {
      safeSetState(() {
        isLoading = true;
      });

      final response = await supabase
          .from('lessons')
          .select()
          .eq('course_id', widget.courseId)
          .order('created_at');

      List<Map<String, dynamic>> lessonsList = [];
      if (response is List) {
        lessonsList =
            response.map((item) => Map<String, dynamic>.from(item)).toList();
      }

      setState(() {
        lessons = lessonsList;
        isLoading = false;
        if (lessons.isNotEmpty) {
          currentVideoUrl = lessons[0]['video_url'] ?? '';
        }
      });
    } catch (e) {
      print('Error fetching lessons: $e');
      safeSetState(() {
        isLoading = false;
      });
    }
  }

  void _showWhatsAppPaymentSheet1() {
    final userId = supabase.auth.currentUser?.id;
    final courseTitle =
        course?['course_title'] ?? ''; // Then get the property from that course

    final courseId = course?['course_id'] ?? '';
    final TextEditingController couponController = TextEditingController();
    String? appliedCoupon;
    bool isApplyingCoupon = false;
    bool isCouponValid = false;
    String couponMessage = '';

    // Function to validate coupon
    Future<Map<String, dynamic>> validateCoupon(String couponCode) async {
      // if (couponCode.isEmpty) ;

      try {
        // Check if coupon exists in database
        final response = await supabase
            .from('user_coupons')
            .select('user_id, is_active')
            .eq('coupon_code', couponCode)
            .single();

        final couponOwnerId = response['user_id'];
        final isActive = response['is_active'] ?? true;

        // Don't allow users to use their own coupon
        if (couponOwnerId == userId) {
          return {
            'isValid': false,
            'message': 'You cannot use your own coupon code'
          };
        }

        if (!isActive) {
          return {
            'isValid': false,
            'message': 'This coupon has been deactivated'
          };
        }

        return {
          'isValid': true,
          'message': 'Coupon applied! ₹50 off',
          'couponOwnerId': couponOwnerId
        };

        return {'isValid': false, 'message': 'Invalid coupon code'};
      } catch (e) {
        print('Error validating coupon: $e');
        return {'isValid': false, 'message': 'Error validating coupon'};
      }
    }

    // This function will generate a unique coupon code for the user
    Future<String> generateCouponCode() async {
      try {
        // Check if user already has a coupon code
        final existingCoupon = await supabase
            .from('user_coupons')
            .select('coupon_code')
            .eq('user_id', userId as Object)
            .maybeSingle();

        if (existingCoupon != null) {
          return existingCoupon['coupon_code'];
        }

        // Generate a new coupon code - user's initials + random alphanumeric
        final userResponse = await supabase
            .from('profiles')
            .select('full_name')
            .eq('id', userId as Object)
            .single();

        String initials = 'USER';
        if (userResponse['full_name'] != null) {
          final name = userResponse['full_name'].toString();
          initials = name
              .split(' ')
              .map((e) => e.isNotEmpty ? e[0] : '')
              .join('')
              .toUpperCase();
        }

        // Add random characters to make it unique
        final random = Random();
        final randomStr = List.generate(4, (_) => random.nextInt(10)).join('');
        final couponCode = '$initials$randomStr';

        // Store in database
        await supabase.from('user_coupons').insert({
          'user_id': userId,
          'coupon_code': couponCode,
          'is_active': true,
          'created_at': DateTime.now().toIso8601String(),
        });

        return couponCode;
      } catch (e) {
        print('Error generating coupon: $e');
        return 'ERROR';
      }
    }

    // This builds the coupon application section
    Widget buildCouponSection(StateSetter safeSetState) {
      return Column(
        children: [
          Divider(color: Colors.yellow.shade600, height: 32),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: couponController,
                  style: TextStyle(color: Colors.yellow.shade100),
                  decoration: InputDecoration(
                    hintText: 'Have a coupon code?',
                    hintStyle: TextStyle(
                        color: Colors.yellow.shade100.withOpacity(0.5)),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.yellow.shade700),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.yellow.shade500),
                    ),
                    filled: true,
                    fillColor: Colors.black45,
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: isApplyingCoupon
                    ? null
                    : () async {
                        safeSetState(() {
                          isApplyingCoupon = true;
                        });

                        final result =
                            await validateCoupon(couponController.text);

                        safeSetState(() {
                          isCouponValid = result['isValid'] ?? false;
                          couponMessage = result['message'] ?? 'Invalid coupon';
                          if (isCouponValid) {
                            appliedCoupon = couponController.text;
                          }
                          isApplyingCoupon = false;
                        });
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.yellow.shade700,
                  disabledBackgroundColor:
                      Colors.yellow.shade900.withOpacity(0.3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  isApplyingCoupon ? 'Applying...' : 'Apply',
                  style: const TextStyle(
                    color: Colors.black87,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          if (couponMessage.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                couponMessage,
                style: TextStyle(
                  color: isCouponValid
                      ? Colors.green.shade300
                      : Colors.red.shade300,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          if (isCouponValid)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                decoration: BoxDecoration(
                  // ignore: deprecated_member_use
                  color: Colors.green.shade900.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.shade300),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle,
                        color: Colors.green.shade300, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Discount: ₹50 off',
                      style: TextStyle(
                        color: Colors.green.shade100,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      );
    }

    // This builds the share course with coupon section
    Widget buildShareSection(String userCoupon) {
      return Column(
        children: [
          Divider(color: Colors.yellow.shade600, height: 32),
          Text(
            'Share & Earn ₹300',
            style: TextStyle(
              color: Colors.yellow.shade200,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Share your coupon code with friends. They get ₹50 off and you earn ₹300 when they purchase!',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.yellow.shade100),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.black45,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.yellow.shade700),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    userCoupon,
                    style: TextStyle(
                      color: Colors.yellow.shade100,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: userCoupon));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Coupon copied to clipboard!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                  icon: Icon(
                    Icons.copy,
                    color: Colors.yellow.shade500,
                  ),
                  tooltip: 'Copy to clipboard',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              // Share course with coupon code
              // final courseLink =
              //     '${WhatsAppShareHelper.baseAppUrl}/elearningPage/${widget.courseData['course_id']}';
              // final message =
              //     'Check out this amazing course: ${widget.courseData['title']}!\n\n'
              //     'The first lesson is FREE!\n\n'
              //     'Use my coupon code $userCoupon to get ₹50 off when you purchase the full course.\n\n'
              //     'name : $name\n\n'
              //     '$courseLink';

              // Share.share(message);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.yellow,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.share, color: Colors.black),
            label: const Text(
              'Share Course with Friends',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      );
    }

    showModalBottomSheet(
      isScrollControlled: true,
      context: context,
      backgroundColor: Colors.black87,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        // This StatefulBuilder allows us to update state within the bottom sheet
        return StatefulBuilder(
          builder: (context, setState) {
            // Get or generate user's coupon code for sharing
            Future<String> userCouponFuture = userId != null
                ? generateCouponCode()
                : Future.value('Login to get a coupon');

            return Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.black87,
                    Colors.yellow.shade900.withOpacity(0.7),
                    Colors.black87,
                  ],
                ),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
                border: Border.all(color: Colors.yellow.shade700, width: 1.5),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.lock,
                      color: Colors.yellow.shade200,
                      size: 48,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Premium Content',
                      style: TextStyle(
                        color: Colors.yellow.shade200,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'To access all lessons in "$courseTitle", you need to purchase this course.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.yellow.shade100,
                        fontSize: 16,
                      ),
                    ),

                    // Coupon application section
                    buildCouponSection(safeSetState),

                    const SizedBox(height: 16),
                    Text(
                      'Steps:',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.yellow.shade100,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '1. Click the button below to send your request',
                            style: TextStyle(color: Colors.yellow.shade100),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '2. Chat with us on WhatsApp to discuss payment',
                            style: TextStyle(color: Colors.yellow.shade100),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '3. After payment, admin will grant you access',
                            style: TextStyle(color: Colors.yellow.shade100),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Your User ID: ${userId ?? "Not logged in"}',
                      style: TextStyle(
                        color: Colors.yellow.shade100,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () async {
                        // If coupon is applied, we pass this information to WhatsApp
                        // If coupon is applied, we pass this information to WhatsApp
                        await _openWhatsApp(userId, courseTitle, appliedCoupon);

                        try {
                          // Insert record into user_course_access table
                          await supabase.from('user_course_access').insert({
                            'user_id': userId,
                            'course_id': courseId,
                            'has_paid': false,
                            'applied_coupon':
                                appliedCoupon, // Store which coupon was used
                          });

                          // Show success message
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content:
                                  Text('Access request submitted successfully'),
                              backgroundColor: Colors.green,
                            ),
                          );

                          // Close dialog
                          if (Navigator.canPop(context)) {
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              Navigator.pop(context);
                            });
                          }
                        } catch (e) {
                          // Show error message
                          print('Error submitting request: $e');
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  'Error submitting request: ${e.toString()}'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            const Color(0xFF25D366), // WhatsApp green
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.message, color: Colors.white),
                      label: Text(
                        isCouponValid
                            ? 'Request Access & Pay via WhatsApp (₹50 off)'
                            : 'Request Access & Pay via WhatsApp',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    // User's coupon code to share with others
                    FutureBuilder<String>(
                      future: userCouponFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            child: CircularProgressIndicator(
                              color: Colors.yellow.shade200,
                            ),
                          );
                        }

                        if (snapshot.hasData && userId != null) {
                          return buildShareSection(snapshot.data!);
                        }

                        return const SizedBox.shrink();
                      },
                    ),

                    const SizedBox(height: 16),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _openWhatsApp(String? userId, String courseTitle,
      [String? couponCode]) async {
    // First create access request in database
    if (userId != null) {
      try {
        // Create access request record
        await createUserCourseAccessRecord(
            userId, course?['course_id'] ?? '', couponCode);

        // Show confirmation to user
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Access request sent to admin!'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        print('Error creating access request: $e');
      }
    }

    // Then open WhatsApp with coupon information if applicable
    String couponInfo = '';
    if (couponCode != null && couponCode.isNotEmpty) {
      couponInfo = "\nI'm using coupon code: $couponCode for ₹50 discount";
    }

    final message =
        "Hello, I want to purchase access to '$courseTitle'. My User ID is: ${userId ?? 'Not logged in'}$couponInfo  My User Name is: ${name ?? 'Not logged in'}";
    final encodedMessage = Uri.encodeComponent(message);
    final whatsappUrl = "https://wa.me/919746358192?text=$encodedMessage";

    try {
      // Check if the URL can be launched
      if (await canLaunchUrl(Uri.parse(whatsappUrl))) {
        // Launch WhatsApp with Uri.parse
        await launchUrl(Uri.parse(whatsappUrl),
            mode: LaunchMode.externalApplication);
      } else {
        // Try alternative WhatsApp URL scheme
        final whatsappAppUrl =
            "whatsapp://send?phone=919746358192&text=$encodedMessage";
        if (await canLaunchUrl(Uri.parse(whatsappAppUrl))) {
          await launchUrl(Uri.parse(whatsappAppUrl));
        } else {
          // Show error if WhatsApp cannot be opened
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                  'Could not open WhatsApp. Please make sure it is installed.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      print('Error opening WhatsApp: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error opening WhatsApp: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

// Modified function to store coupon code information
  Future<void> createUserCourseAccessRecord(String userId, String courseId,
      [String? couponCode]) async {
    try {
      // Check if record already exists
      final existing = await supabase
          .from('user_course_access')
          .select()
          .eq('user_id', userId)
          .eq('course_id', courseId)
          .maybeSingle();

      if (existing != null) {
        // Update existing record with coupon code
        await supabase
            .from('user_course_access')
            .update({
              'applied_coupon': couponCode,
              'updated_at': DateTime.now().toIso8601String(),
            })
            .eq('user_id', userId)
            .eq('course_id', courseId);
      } else {
        // Create new record with coupon code
        await supabase.from('user_course_access').insert({
          'user_id': userId,
          'course_id': courseId,
          'has_paid': false,
          'applied_coupon': couponCode,
        });
      }
    } catch (e) {
      print('Error creating/updating access record: $e');
      rethrow;
    }
  }

// Add a function to add a share button to the course page

  Widget _buildCouponCodeSection() {
    final userId = supabase.auth.currentUser?.id;
    // if (userId == null) {
    //   return Container(); // Don't show if not logged in
    // }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: CouponCodeWidget(
        userId: userId.toString(),
        courseId: course?['course_id'] ?? '',
        courseTitle: course?['course_title'] ?? 'Course',
        courseImage: course?['course_thumbnail'] ?? '',
        onCouponGenerated: (code) {
          // You can store the code in state if needed
          safeSetState(() {
            // couponCode = code;
          });
        },
      ),
    );
  }

  Widget _buildLessonItem(Map<String, dynamic> lesson, int index) {
    final isCurrentLesson = currentLessonIndex == index;
    final isLocked = index > 0 && !hasPaidAccess;

    return Card(
      color: Colors.black87,
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Colors.yellow.shade700,
          width: 1.5,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CachedNetworkImage(
                imageUrl: lesson['thamnail_url'] ?? '',
                width: 100,
                height: 60,
                fit: BoxFit.cover,
                color: isLocked ? Colors.black87 : Colors.black45,
                colorBlendMode: BlendMode.darken,
                placeholder: (context, url) => Container(
                  color: Colors.black54,
                  child: Icon(
                    Icons.play_circle_outline,
                    color: Colors.yellow.shade200,
                  ),
                ),
              ),
            ),
            if (isLocked)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.lock,
                      color: Colors.yellow.shade700,
                      size: 32,
                    ),
                  ),
                ),
              ),
          ],
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                lesson['title'] ?? 'Untitled Lesson',
                style: TextStyle(
                  color: Colors.yellow.shade100,
                  fontWeight:
                      isCurrentLesson ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
            if (isLocked)
              Text(
                'Premium',
                style: TextStyle(
                  color: Colors.yellow.shade700,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              lesson['content'] ?? '',
              style: TextStyle(color: Colors.yellow.shade50),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: 0.0,
              backgroundColor: Colors.black54,
              valueColor: AlwaysStoppedAnimation<Color>(
                Colors.yellow.shade700,
              ),
            ),
          ],
        ),
        onTap: () {
          if (index == 0 || hasPaidAccess) {
            // Free first lesson or paid user can access any lesson
            safeSetState(() {
              currentLessonIndex = index;
              currentVideoUrl = lesson['video_url'] ?? '';
            });
          } else {
            // Show payment bottom sheet for premium lessons
            _showWhatsAppPaymentSheet1();
          }
        },
      ),
    ).animate().fadeIn().slideX();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black87,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 30.0,
            floating: false,
            pinned: true,
            backgroundColor: Colors.black87,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                course?['course_title'] as String? ?? 'Workshop Title',
                style: TextStyle(
                  color: Colors.yellow.shade200,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              background: Hero(
                tag: 'course-${widget.courseId}',
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black87,
                        // ignore: deprecated_member_use
                        Colors.yellow.shade900.withOpacity(0.7),
                      ],
                    ),
                    image: DecorationImage(
                      image: CachedNetworkImageProvider(
                        course?['course_thumbnail'] ?? '',
                      ),
                      fit: BoxFit.cover,
                      colorFilter: const ColorFilter.mode(
                        Colors.black54,
                        BlendMode.darken,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            actions: [
              // Add the report button here
              // ReportButton(
              //   contentType: 'course',
              //   contentId: widget.courseData['course_id'].toString(),
              //   contentTitle:
              //       widget.courseData['course_title'] ?? 'course Item',
              //   onReportSubmitted: () {
              //     // Optional: Show feedback to user
              //     ScaffoldMessenger.of(context).showSnackBar(
              //       const SnackBar(
              //         content: Text(
              //             'Thank you for your report. We\'ll review it soon.'),
              //         backgroundColor: Colors.green,
              //       ),
              //     );
              //   },
              // ),
            ],
          ),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCouponCodeSection(),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.black,
                              Colors.grey.shade900,
                              Colors.black,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.yellow.shade400,
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.yellow.shade400.withOpacity(0.3),
                              blurRadius: 15,
                              offset: const Offset(0, 5),
                            ),
                            BoxShadow(
                              color: Colors.black.withOpacity(0.5),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Header with icon
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.yellow.shade400,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(
                                      Icons.school_outlined,
                                      color: Colors.black,
                                      size: 18,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Expanded(
                                    child: Text(
                                      'About this workshop',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 8),

                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 12),
                                decoration: BoxDecoration(
                                  color:
                                      Colors.yellow.shade400.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color:
                                        Colors.yellow.shade400.withOpacity(0.3),
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  course?['course_title'] as String? ??
                                      'Workshop Title',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    height: 1.3,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 8),

                              // Price Section
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: Colors.yellow.shade400,
                                      borderRadius: BorderRadius.circular(25),
                                    ),
                                    child: Text(
                                      '₹${course?['course_price'] ?? 'Free'}',
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  if (course?['course_retail_price'] != null)
                                    Text(
                                      '₹${course?['course_retail_price'] ?? ''}',
                                      style: TextStyle(
                                        color: Colors.grey.shade400,
                                        fontSize: 16,
                                        decoration: TextDecoration.lineThrough,
                                        decorationColor: Colors.grey.shade400,
                                      ),
                                    ),
                                ],
                              ),

                              const SizedBox(height: 8),

                              // Language
                              Row(
                                children: [
                                  Icon(
                                    Icons.language,
                                    color: Colors.yellow.shade400,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Language: ${course?['course_language'] ?? 'Not specified'}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 8),

                              // Description
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  // ignore: deprecated_member_use
                                  color: Colors.white.withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color:
                                        Colors.yellow.shade400.withOpacity(0.2),
                                    width: 1,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Description',
                                      style: TextStyle(
                                        color: Colors.yellow.shade400,
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      course?['course_description'] ??
                                          'No description available',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        height: 1.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 8),

                              if (!hasPaidAccess)
                                Container(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      _showWhatsAppPaymentSheet1();
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.yellow.shade400,
                                      foregroundColor: Colors.black,
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 16),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      elevation: 5,
                                    ),
                                    child: const Text(
                                      'Enroll Now',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: () async {
                                        const url =
                                            'https://chat.whatsapp.com/LoOfZqsRmer7QXvmk5DOoc';
                                        if (await canLaunchUrl(
                                            Uri.parse(url))) {
                                          await launchUrl(
                                            Uri.parse(url),
                                            mode:
                                                LaunchMode.externalApplication,
                                          );
                                        } else {
                                          // Fallback: Show snackbar or handle error
                                          // ignore: use_build_context_synchronously
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                  'Could not open WhatsApp group'),
                                              backgroundColor: Colors.red,
                                            ),
                                          );
                                        }
                                      },
                                      icon: const Icon(
                                        Icons.chat,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                      label: const Text(
                                        'Join Art Workshop Group',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            Color(0xFF25D366), // WhatsApp green
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 16),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        elevation: 5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (currentVideoUrl.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 25, vertical: 16),
                          child: Container(
                            height: 200,
                            width: double.infinity,
                            margin: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              gradient: LinearGradient(
                                colors: [
                                  Colors.black87,
                                  // ignore: deprecated_member_use
                                  Colors.yellow.shade900.withOpacity(0.5),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: FlutterFlowVideoPlayer(
                              path: currentVideoUrl,
                              videoType: VideoType.network,
                              autoPlay: false,
                              looping: true,
                              showControls: true,
                              allowFullScreen: true,
                              allowPlaybackSpeedMenu: false,
                            ),
                          ).animate().fadeIn().slideY(begin: 0.2, end: 0),
                        ),
                      if (hasPaidAccess)
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.green.shade900.withOpacity(0.7),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.green.shade300),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.check_circle,
                                  color: Colors.green.shade300),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'You have full access to this course',
                                  style:
                                      TextStyle(color: Colors.green.shade100),
                                ),
                              ),
                            ],
                          ),
                        ).animate().fadeIn(),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Course Content',
                            style: TextStyle(
                              color: Colors.yellow.shade200,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (!hasPaidAccess)
                            TextButton.icon(
                              onPressed: () {
                                _showWhatsAppPaymentSheet1();
                              },
                              icon: Icon(
                                Icons.lock_open,
                                color: Colors.yellow.shade700,
                                size: 16,
                              ),
                              label: Text(
                                'Get Full Access',
                                style: TextStyle(
                                  color: Colors.yellow.shade700,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (isLoading)
                  Center(
                    child: CircularProgressIndicator(
                      color: Colors.yellow.shade700,
                    ),
                  )
                else if (lessons.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Text(
                        'No lessons available for this course yet.',
                        style: TextStyle(color: Colors.yellow.shade100),
                      ),
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: lessons.length,
                    itemBuilder: (context, index) {
                      return _buildLessonItem(lessons[index], index);
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AdminPanelPage extends StatefulWidget {
  const AdminPanelPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _AdminPanelPageState createState() => _AdminPanelPageState();
}

class _AdminPanelPageState extends State<AdminPanelPage> {
  final supabase = SupaFlow.client;
  List<Map<String, dynamic>> pendingUsers = [];
  bool isLoading = false;
  bool isAuthenticated = false;
  final String adminPin = '944797'; // Change this to your desired PIN

  @override
  void initState() {
    super.initState();
    // Show authentication dialog immediately
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showPasswordDialog();
    });
  }

  // Show simple password authentication dialog
  void _showPasswordDialog() {
    final passwordController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.black87,
        title: Text(
          'Admin Authentication',
          style: TextStyle(color: Colors.yellow.shade100),
        ),
        content: TextField(
          controller: passwordController,
          obscureText: true,
          style: TextStyle(color: Colors.yellow.shade100),
          decoration: InputDecoration(
            labelText: 'Password',
            labelStyle: TextStyle(color: Colors.yellow.shade200),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.yellow.shade700),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.yellow.shade700, width: 2),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop(); // Exit admin page
            },
            child: Text(
              'Cancel',
              style: TextStyle(color: Colors.yellow.shade700),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.yellow.shade700,
            ),
            onPressed: () {
              if (passwordController.text == adminPin) {
                Navigator.of(context).pop();
                safeSetState(() {
                  isAuthenticated = true;
                });
                _loadPendingRequests();
              } else {
                // Show error message
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Invalid password'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text(
              'Login',
              style: TextStyle(color: Colors.black),
            ),
          ),
        ],
      ),
    );
  }

  // Format date to a readable string
  String _formatDate(String dateStr) {
    final date = DateTime.parse(dateStr);
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes} minutes ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      // Format as month/day/year
      return '${date.month}/${date.day}/${date.year}';
    }
  }

  Future<void> _loadPendingRequests() async {
    if (!isAuthenticated) return;

    try {
      safeSetState(() {
        isLoading = true;
      });

      final response = await supabase.from('user_course_access').select('''
        id, 
        has_paid,
        user_id,
        course_id,
        created_at,
        users (id, email,profile(
        user_id,
        name,
        shop_name,phone_no
      )),
        courses (id, title)
      ''').eq('has_paid', false).order('created_at', ascending: false);

      if (mounted) {
        safeSetState(() {
          print('Pending requests: $response');
          pendingUsers = List<Map<String, dynamic>>.from(response);
          isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading pending requests: $e');
      if (mounted) {
        safeSetState(() {
          isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading requests: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _grantAccess(String accessId) async {
    try {
      await supabase
          .from('user_course_access')
          .update({'has_paid': true}).eq('id', accessId);

      // Refresh the list
      _loadPendingRequests();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Access granted successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      print('Error granting access: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // If not authenticated, just show a simple login page
    if (!isAuthenticated) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Admin Panel'),
          backgroundColor: Colors.black87,
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.black87,
                Colors.yellow.shade900,
                Colors.black87,
              ],
            ),
          ),
          child: Center(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.yellow.shade700,
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
              onPressed: _showPasswordDialog,
              child: const Text(
                'Unlock Admin Panel',
                style: TextStyle(color: Colors.black, fontSize: 18),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
        backgroundColor: Colors.black87,
        actions: [
          IconButton(
            icon: const Icon(Icons.lock),
            onPressed: () {
              safeSetState(() {
                isAuthenticated = false;
              });
            },
            tooltip: 'Lock Admin Panel',
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                color: Colors.black87,
              ),
              child: Text(
                'Admin Menu',
                style: TextStyle(
                  color: Colors.yellow.shade100,
                  fontSize: 24,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard, color: Colors.black),
              title: const Text('notification'),
              onTap: () {
                // Navigator.pop(context);
                // Navigator.push(
                //   context,
                //   MaterialPageRoute(
                //       builder: (context) => const NotificationDebugPage()),
                // );
              },
            ),
            ListTile(
              leading: const Icon(Icons.people, color: Colors.black),
              title: const Text('Users Follow'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) =>
                          const AdminFollowPage()), // replace with your actual screen
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.black),
              title: const Text('Logout'),
              onTap: () {
                Navigator.pop(context);
                safeSetState(() {
                  isAuthenticated = false;
                });
              },
            ),
          ],
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.black87,
              Colors.yellow.shade900,
              Colors.black87,
            ],
          ),
        ),
        child: isLoading
            ? Center(
                child: CircularProgressIndicator(
                  color: Colors.yellow.shade700,
                ),
              )
            : pendingUsers.isEmpty
                ? Center(
                    child: Text(
                      'No pending access requests.',
                      style: TextStyle(
                        color: Colors.yellow.shade100,
                        fontSize: 18,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: pendingUsers.length,
                    itemBuilder: (context, index) {
                      final item = pendingUsers[index];
                      final userEmail = item['users']['email'] ?? 'No email';

                      final userName = () {
                        try {
                          final user =
                              item['users'] as Map<String, dynamic>?; // ✅
                          if (user != null) {
                            final profiles =
                                user['profile'] as List<dynamic>?; // ✅
                            if (profiles != null && profiles.isNotEmpty) {
                              final profile =
                                  profiles.first as Map<String, dynamic>;
                              return profile['name'] ?? 'noname';
                            }
                          }
                          return 'noname';
                        } catch (e) {
                          return 'noname';
                        }
                      }();
                      final userPhone = () {
                        try {
                          final user = item['users'] as Map<String, dynamic>?;
                          if (user != null) {
                            final profiles = user['profile'] as List<dynamic>?;
                            if (profiles != null && profiles.isNotEmpty) {
                              final profile =
                                  profiles.first as Map<String, dynamic>;
                              return profile['phone_no'] as String? ?? '';
                            }
                          }
                          return '';
                        } catch (e) {
                          return '';
                        }
                      }();

                      final courseTitle =
                          item['courses']['title'] ?? 'Unknown course';
                      final userId = item['user_id'];
                      final accessId = item['id'];
                      final createdAt = item['created_at'];

                      final requestTime = DateTime.parse(createdAt);
                      final now = DateTime.now();
                      final pendingDuration = now.difference(requestTime);
                      final isRecent = pendingDuration.inHours < 24;

                      return Card(
                        color: Colors.black87,
                        margin: const EdgeInsets.only(bottom: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color:
                                isRecent ? Colors.red : Colors.yellow.shade700,
                            width: isRecent ? 2.0 : 1.5,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.person,
                                      color: Colors.yellow.shade200),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      userEmail,
                                      style: TextStyle(
                                        color: Colors.yellow.shade100,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  if (isRecent)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.red,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Text(
                                        'NEW',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Icon(Icons.person,
                                      color: Colors.yellow.shade200),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      userName,
                                      style: TextStyle(
                                        color: Colors.yellow.shade100,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  if (isRecent)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.red,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Text(
                                        'NEW',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Icon(Icons.book,
                                      color: Colors.yellow.shade200),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      courseTitle,
                                      style: TextStyle(
                                        color: Colors.yellow.shade100,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Icon(Icons.fingerprint,
                                      color: Colors.yellow.shade200),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'User ID: $userId',
                                      style: TextStyle(
                                        color: Colors.yellow.shade100,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (createdAt != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 8.0),
                                  child: Row(
                                    children: [
                                      Icon(Icons.calendar_today,
                                          color: Colors.yellow.shade200,
                                          size: 16),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Requested: ${_formatDate(createdAt)}',
                                        style: TextStyle(
                                          color: Colors.yellow.shade100,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  OutlinedButton.icon(
                                    onPressed: () {
                                      if (userPhone.isNotEmpty &&
                                          userPhone != '+91 00') {
                                        // Clean the phone number (remove spaces and ensure proper format)
                                        final cleanPhone = userPhone
                                            .replaceAll(' ', '')
                                            .replaceAll('-', '');
                                        final phoneUrl = "tel:$cleanPhone";
                                        launchUrl(Uri.parse(phoneUrl));
                                      } else {
                                        // Fallback to WhatsApp if no valid phone number
                                        final whatsappUrl =
                                            "https://wa.me/?text=Regarding your course access request for: $courseTitle";
                                        launchUrl(Uri.parse(whatsappUrl));
                                      }
                                    },
                                    style: OutlinedButton.styleFrom(
                                      side: BorderSide(
                                        color: Colors.yellow.shade700,
                                      ),
                                    ),
                                    icon: const Icon(Icons.phone, size: 16),
                                    label: Text(
                                      userPhone.isNotEmpty &&
                                              userPhone != '+91 00'
                                          ? 'Call'
                                          : 'Contact',
                                      style: TextStyle(
                                        color: Colors.yellow.shade700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  ElevatedButton.icon(
                                    onPressed: () => _grantAccess(accessId),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.yellow.shade700,
                                    ),
                                    icon: const Icon(Icons.check,
                                        size: 16, color: Colors.black),
                                    label: const Text(
                                      'Grant Access',
                                      style: TextStyle(
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.yellow.shade700,
        onPressed: _loadPendingRequests,
        child: const Icon(Icons.refresh, color: Colors.black),
      ),
    );
  }
}

// Helper function to use in your app navigation
Widget buildAdminButton(BuildContext context) {
  return ListTile(
    leading: Icon(
      Icons.admin_panel_settings,
      color: Colors.yellow.shade700,
    ),
    title: Text(
      'Admin Panel',
      style: TextStyle(
        color: Colors.yellow.shade100,
      ),
    ),
    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const AdminPanelPage(),
        ),
      );
    },
  );
}

// Function to create user course access record (kept as is)
Future<void> createUserCourseAccessRecord(
    String userId, String courseId) async {
  final supabase = SupaFlow.client;

  try {
    // Check if record already exists
    final existing = await supabase
        .from('user_course_access')
        .select()
        .eq('user_id', userId)
        .eq('course_id', courseId)
        .maybeSingle();

    // If no record exists, create one with has_paid = false
    if (existing == null) {
      await supabase.from('user_course_access').insert({
        'user_id': userId,
        'course_id': courseId,
        'has_paid': false,
      });
      print('Created new access request for user $userId and course $courseId');
    } else {
      print(
          'Access request already exists for user $userId and course $courseId');
    }
  } catch (e) {
    print('Error creating/checking user course access record: $e');
    rethrow;
  }
}

class AdminFollowPage extends StatefulWidget {
  const AdminFollowPage({super.key});

  @override
  State<AdminFollowPage> createState() => _AdminFollowPageState();
}

class _AdminFollowPageState extends State<AdminFollowPage> {
  final SupabaseClient supabase = SupaFlow.client;
  List<Map<String, dynamic>> users = [];
  bool isLoading = true;
  String? selectedUserId;
  Map<String, dynamic>? selectedUser;

  @override
  void initState() {
    super.initState();
    fetchUsers();
  }

  Future<void> fetchUsers() async {
    try {
      safeSetState(() => isLoading = true);

      final response = await supabase
          .from('users')
          .select(' email, created_at')
          .order('created_at', ascending: false);

      safeSetState(() {
        users = List<Map<String, dynamic>>.from(response);
        isLoading = false;
      });
    } catch (e) {
      safeSetState(() => isLoading = false);
      _showSnackBar('Error fetching users: $e', Colors.red);
    }
  }

  Future<void> addFollower(String followedId, String followerUserId) async {
    try {
      // Check if follow relationship already exists
      final existingFollow = await supabase
          .from('follows')
          .select('id')
          .eq('follower_id', followerUserId)
          .eq('followed_id', followedId)
          .maybeSingle();

      if (existingFollow != null) {
        _showSnackBar('Follow relationship already exists!', Colors.orange);
        return;
      }

      // Add new follow relationship
      await supabase.from('follows').insert({
        'follower_id': followerUserId,
        'followed_id': followedId,
      });

      _showSnackBar('Follower added successfully!', Colors.green);
    } catch (e) {
      _showSnackBar('Error adding follower: $e', Colors.red);
    }
  }

  Future<void> removeFollower(String followedId, String followerUserId) async {
    try {
      await supabase
          .from('follows')
          .delete()
          .eq('follower_id', followerUserId)
          .eq('followed_id', followedId);

      _showSnackBar('Follower removed successfully!', Colors.green);
    } catch (e) {
      _showSnackBar('Error removing follower: $e', Colors.red);
    }
  }

  Future<bool> isFollowing(String followedId, String followerUserId) async {
    try {
      final response = await supabase
          .from('follows')
          .select('id')
          .eq('follower_id', followerUserId)
          .eq('followed_id', followedId)
          .maybeSingle();

      return response != null;
    } catch (e) {
      return false;
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin - Manage Followers'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: fetchUsers,
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Selected User Info
                if (selectedUser != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    color: Colors.indigo.shade50,
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 25,
                          backgroundImage: selectedUser!['avatar_url'] != null
                              ? NetworkImage(selectedUser!['avatar_url'])
                              : null,
                          child: selectedUser!['avatar_url'] == null
                              ? Text(
                                  selectedUser!['name']
                                          ?.substring(0, 1)
                                          .toUpperCase() ??
                                      selectedUser!['email']
                                          .substring(0, 1)
                                          .toUpperCase(),
                                  style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold),
                                )
                              : null,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Selected: ${selectedUser!['name'] ?? selectedUser!['email']}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                selectedUser!['email'],
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            safeSetState(() {
                              selectedUser = null;
                              selectedUserId = null;
                            });
                          },
                          child: const Text('Clear'),
                        ),
                      ],
                    ),
                  ),

                // Instructions
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    selectedUser == null
                        ? 'Select a user first, then tap on other users to add/remove followers'
                        : 'Tap on users below to add/remove them as followers of ${selectedUser!['name'] ?? selectedUser!['email']}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

                // Users List
                Expanded(
                  child: users.isEmpty
                      ? const Center(
                          child: Text(
                            'No users found',
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        )
                      : ListView.builder(
                          itemCount: users.length,
                          itemBuilder: (context, index) {
                            final user = users[index];
                            final isSelected = selectedUserId == user['id'];

                            return Card(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 4,
                              ),
                              elevation: isSelected ? 4 : 1,
                              color: isSelected ? Colors.indigo.shade50 : null,
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundImage: user['avatar_url'] != null
                                      ? NetworkImage(user['avatar_url'])
                                      : null,
                                  child: user['avatar_url'] == null
                                      ? Text(
                                          user['name']
                                                  ?.substring(0, 1)
                                                  .toUpperCase() ??
                                              user['email']
                                                  .substring(0, 1)
                                                  .toUpperCase(),
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold),
                                        )
                                      : null,
                                ),
                                title: Text(
                                  user['name'] ?? user['email'],
                                  style: TextStyle(
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(user['email']),
                                    if (user['username'] != null)
                                      Text('@${user['username']}'),
                                  ],
                                ),
                                trailing: selectedUserId == null
                                    ? const Icon(Icons.touch_app,
                                        color: Colors.grey)
                                    : selectedUserId == user['id']
                                        ? const Icon(Icons.person,
                                            color: Colors.indigo)
                                        : FutureBuilder<bool>(
                                            future: isFollowing(
                                                selectedUserId!, user['id']),
                                            builder: (context, snapshot) {
                                              if (snapshot.connectionState ==
                                                  ConnectionState.waiting) {
                                                return const SizedBox(
                                                  width: 20,
                                                  height: 20,
                                                  child:
                                                      CircularProgressIndicator(
                                                          strokeWidth: 2),
                                                );
                                              }

                                              final isFollowingUser =
                                                  snapshot.data ?? false;

                                              return ElevatedButton.icon(
                                                onPressed: () async {
                                                  if (isFollowingUser) {
                                                    await removeFollower(
                                                        selectedUserId!,
                                                        user['id']);
                                                  } else {
                                                    await addFollower(
                                                        selectedUserId!,
                                                        user['id']);
                                                  }
                                                  safeSetState(
                                                      () {}); // Refresh the UI
                                                },
                                                icon: Icon(
                                                  isFollowingUser
                                                      ? Icons.person_remove
                                                      : Icons.person_add,
                                                  size: 16,
                                                ),
                                                label: Text(
                                                  isFollowingUser
                                                      ? 'Unfollow'
                                                      : 'Follow',
                                                  style: const TextStyle(
                                                      fontSize: 12),
                                                ),
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor:
                                                      isFollowingUser
                                                          ? Colors.red.shade400
                                                          : Colors
                                                              .green.shade400,
                                                  foregroundColor: Colors.white,
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 8,
                                                      vertical: 4),
                                                  minimumSize:
                                                      const Size(80, 32),
                                                ),
                                              );
                                            },
                                          ),
                                onTap: selectedUserId == null
                                    ? () {
                                        safeSetState(() {
                                          selectedUserId = user['id'];
                                          selectedUser = user;
                                        });
                                      }
                                    : selectedUserId != user['id']
                                        ? () async {
                                            // Toggle follow status
                                            final following = await isFollowing(
                                                selectedUserId!, user['id']);
                                            if (following) {
                                              await removeFollower(
                                                  selectedUserId!, user['id']);
                                            } else {
                                              await addFollower(
                                                  selectedUserId!, user['id']);
                                            }
                                            safeSetState(
                                                () {}); // Refresh the UI
                                          }
                                        : null,
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}

class CouponCodeWidget extends StatefulWidget {
  final String userId;
  final String courseId;
  final String courseTitle;
  final String courseImage;
  final Function(String) onCouponGenerated;

  const CouponCodeWidget({
    super.key,
    required this.userId,
    required this.courseId,
    required this.courseTitle,
    required this.courseImage,
    required this.onCouponGenerated,
  });

  @override
  State<CouponCodeWidget> createState() => _CouponCodeWidgetState();
}

class _CouponCodeWidgetState extends State<CouponCodeWidget> {
  bool isLoading = false;
  bool isGenerating = false;
  String? couponCode;
  String errorMessage = '';
  String? name;
  final supabase = SupaFlow.client;

  // Controllers for authentication
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _checkCouponCode();
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // Initial check for coupon code only if user is logged in
  Future<void> _checkCouponCode() async {
    if (widget.userId.isEmpty) {
      // Don't check for coupon if user is not logged in
      return;
    }

    try {
      safeSetState(() {
        isLoading = true;
      });

      // Check if user already has a coupon
      final existingCoupon = await supabase
          .from('user_coupons')
          .select('coupon_code')
          .eq('user_id', widget.userId)
          .maybeSingle();

      if (existingCoupon != null && existingCoupon['coupon_code'] != null) {
        // User already has a coupon code
        safeSetState(() {
          couponCode = existingCoupon['coupon_code'];
          isLoading = false;
        });
        final userProfileResponse = await supabase
            .from('profile')
            .select('name')
            .eq('user_id', widget.userId)
            .maybeSingle();
        name = userProfileResponse?['name'].toString();
        // Notify parent
        widget.onCouponGenerated(couponCode!);
        return;
      }

      // No coupon found, but we've completed checking
      safeSetState(() {
        isLoading = false;
      });
    } catch (e) {
      print('Error checking coupon code: $e');
      safeSetState(() {
        errorMessage = 'Could not check for existing coupon. Please try again.';
        isLoading = false;
      });
    }
  }

  // Show login alert dialog
  Future<void> _showLoginAlert() async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: Colors.grey[900],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.blue.shade700, width: 1),
              ),
              title: Row(
                children: [
                  Icon(Icons.login, color: Colors.blue.shade300, size: 24),
                  const SizedBox(width: 8),
                  Text(
                    'Login Required',
                    style: TextStyle(
                      color: Colors.blue.shade100,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Please sign in to generate your referral code',
                      style: TextStyle(
                        color: Colors.blue.shade200,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Email field
                    TextField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        labelStyle: TextStyle(color: Colors.blue.shade300),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.blue.shade600),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.blue.shade400),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        filled: true,
                        fillColor: Colors.black26,
                        prefixIcon:
                            Icon(Icons.email, color: Colors.blue.shade400),
                      ),
                      style: TextStyle(color: Colors.blue.shade100),
                    ),
                    const SizedBox(height: 12),

                    // Password field
                    TextField(
                      controller: passwordController,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        labelStyle: TextStyle(color: Colors.blue.shade300),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.blue.shade600),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.blue.shade400),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        filled: true,
                        fillColor: Colors.black26,
                        prefixIcon:
                            Icon(Icons.lock, color: Colors.blue.shade400),
                      ),
                      style: TextStyle(color: Colors.blue.shade100),
                    ),

                    if (errorMessage.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        errorMessage,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.red.shade300,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    emailController.clear();
                    passwordController.clear();
                    setState(() {
                      errorMessage = '';
                    });
                  },
                  child: Text(
                    'Cancel',
                    style: TextStyle(color: Colors.grey.shade400),
                  ),
                ),
                ElevatedButton(
                  onPressed: () async {
                    await _authenticateAndGenerate(setState);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade700,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Login & Generate',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Authentication and coupon generation
  Future<void> _authenticateAndGenerate(StateSetter dialogSetState) async {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      dialogSetState(() {
        errorMessage = 'Please enter both email and password';
      });
      return;
    }

    try {
      final response = await supabase.auth.signInWithPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      if (response.user != null) {
        // Authentication successful, close dialog
        Navigator.of(context).pop();
        emailController.clear();
        passwordController.clear();

        // First check if coupon already exists
        await _checkCouponCodeAfterLogin(response.user!.id);

        // If no existing coupon found, generate new one
        if (couponCode == null) {
          await _generateCouponCodeForUser(response.user!.id);
        }
      } else {
        throw Exception('Authentication failed');
      }
    } catch (e) {
      print('Authentication error: $e');
      dialogSetState(() {
        errorMessage = 'Invalid credentials. Please try again.';
      });
    }
  }

  // Check for existing coupon after login
  Future<void> _checkCouponCodeAfterLogin(String userId) async {
    try {
      safeSetState(() {
        isLoading = true;
      });

      // Check if user already has a coupon
      final existingCoupon = await supabase
          .from('user_coupons')
          .select('coupon_code')
          .eq('user_id', userId)
          .maybeSingle();

      if (existingCoupon != null && existingCoupon['coupon_code'] != null) {
        // User already has a coupon code
        safeSetState(() {
          couponCode = existingCoupon['coupon_code'];
          isLoading = false;
        });

        // Get user profile name
        final userProfileResponse = await supabase
            .from('profile')
            .select('name')
            .eq('user_id', userId)
            .maybeSingle();
        name = userProfileResponse?['name'].toString();

        // Notify parent
        widget.onCouponGenerated(couponCode!);
        return;
      }

      // No coupon found
      safeSetState(() {
        isLoading = false;
      });
    } catch (e) {
      print('Error checking coupon code after login: $e');
      safeSetState(() {
        errorMessage = 'Could not check for existing coupon. Please try again.';
        isLoading = false;
      });
    }
  }

  // Generate coupon code for authenticated user
  Future<void> _generateCouponCodeForUser(String userId) async {
    try {
      safeSetState(() {
        isGenerating = true;
        errorMessage = '';
      });

      // Get user profile to create personalized coupon
      final userProfileResponse = await supabase
          .from('profile')
          .select('name')
          .eq('user_id', userId)
          .maybeSingle();

      String initials = 'USER';
      if (userProfileResponse != null && userProfileResponse['name'] != null) {
        name = userProfileResponse['name'].toString();
        // Extract initials from name
        final nameParts = name!.trim().split(' ');
        initials = nameParts
            .map((part) => part.isNotEmpty ? part[0].toUpperCase() : '')
            .join('');
        if (initials.isEmpty) initials = 'USER';
      }

      // Generate unique code with user initials + random numbers
      final random = Random();
      final randomChars = List.generate(5, (_) {
        const chars =
            'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'; // Removed similar looking characters
        return chars[random.nextInt(chars.length)];
      }).join('');

      // Combine initials and random characters
      final newCouponCode =
          '${initials.substring(0, min(initials.length, 2))}$randomChars';

      // Store in database
      await supabase.from('user_coupons').insert({
        'user_id': userId,
        'coupon_code': newCouponCode,
        'is_active': true,
        'created_at': DateTime.now().toIso8601String(),
      });

      // Update state
      safeSetState(() {
        couponCode = newCouponCode;
        isGenerating = false;
      });

      // Notify parent
      widget.onCouponGenerated(newCouponCode);
    } catch (e) {
      print('Error generating coupon code: $e');
      safeSetState(() {
        errorMessage = 'Could not generate coupon code. Please try again.';
        isGenerating = false;
      });
    }
  }

  void _shareCourse() {
    if (couponCode == null) return;
    // Share implementation remains the same
  }

  @override
  Widget build(BuildContext context) {
    // Loading state
    if (isLoading) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.black87,
              Colors.yellow.shade900.withOpacity(0.4),
              Colors.black87,
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.yellow.shade700, width: 1),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                color: Colors.yellow.shade700,
              ),
              const SizedBox(height: 16),
              Text(
                'Checking for your referral coupon...',
                style: TextStyle(
                  color: Colors.yellow.shade100,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Show coupon exists state if coupon is available
    if (couponCode != null) {
      return Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.black87,
              Colors.yellow.shade900.withOpacity(0.4),
              Colors.black87,
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.yellow.shade700, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header with gift icon
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.yellow.shade900.withOpacity(0.5),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(14.5)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.card_giftcard,
                    color: Colors.yellow.shade200,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Your Referral Coupon',
                      style: TextStyle(
                        color: Colors.yellow.shade100,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Coupon code display
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Share & Earn ₹300',
                              style: TextStyle(
                                color: Colors.yellow.shade200,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Friends get ₹50 off, you get ₹300 when they purchase!',
                              style: TextStyle(
                                color: Colors.yellow.shade100,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Course thumbnail
                      Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          image: DecorationImage(
                            image:
                                CachedNetworkImageProvider(widget.courseImage),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Coupon code container
                  Container(
                    padding: const EdgeInsets.symmetric(
                        vertical: 12, horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.black45,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.yellow.shade700),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Code:',
                          style: TextStyle(
                            color: Colors.yellow.shade100,
                            fontSize: 14,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            couponCode ?? '',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.yellow.shade100,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                            ),
                          ).animate().fadeIn().slideX(),
                        ),
                        IconButton(
                          onPressed: () {
                            Clipboard.setData(
                                ClipboardData(text: couponCode ?? ''));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Coupon copied to clipboard!'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          },
                          constraints: const BoxConstraints(),
                          padding: EdgeInsets.zero,
                          icon: Icon(
                            Icons.copy,
                            color: Colors.yellow.shade500,
                            size: 20,
                          ),
                          tooltip: 'Copy to clipboard',
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Share button
                  ElevatedButton.icon(
                    onPressed: _shareCourse,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.yellow,
                      foregroundColor: Colors.black,
                      minimumSize: const Size(double.infinity, 44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: const Icon(Icons.share, size: 18),
                    label: const Text(
                      'Share Course with Friends',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Default state - always show the referral program container
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.black87,
            Colors.yellow.shade900.withOpacity(0.4),
            Colors.black87,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.yellow.shade700, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.yellow.shade900.withOpacity(0.5),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(14.5)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.card_giftcard,
                  color: Colors.yellow.shade200,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Referral Program',
                    style: TextStyle(
                      color: Colors.yellow.shade100,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Start Earning ₹300 Today!',
                            style: TextStyle(
                              color: Colors.yellow.shade200,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Generate your unique referral code and start sharing',
                            style: TextStyle(
                              color: Colors.yellow.shade100,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Course thumbnail
                    Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        image: DecorationImage(
                          image: CachedNetworkImageProvider(widget.courseImage),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Benefits info
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black45,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.yellow.shade700),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'How it works:',
                        style: TextStyle(
                          color: Colors.yellow.shade200,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.check_circle_outline,
                              color: Colors.yellow.shade500, size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Your friends get ₹50 off with your code',
                              style: TextStyle(
                                color: Colors.yellow.shade100,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.check_circle_outline,
                              color: Colors.yellow.shade500, size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'You earn ₹300 when they purchase',
                              style: TextStyle(
                                color: Colors.yellow.shade100,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Generate button
                ElevatedButton.icon(
                  onPressed: isGenerating
                      ? null
                      : () async {
                          // Check if user is authenticated
                          final currentUser = supabase.auth.currentUser;
                          if (currentUser == null || widget.userId.isEmpty) {
                            await _showLoginAlert();
                            return;
                          }

                          // User is authenticated, generate coupon
                          await _generateCouponCodeForUser(currentUser.id);
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.yellow.shade700,
                    foregroundColor: Colors.black,
                    disabledBackgroundColor:
                        Colors.yellow.shade900.withOpacity(0.3),
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: isGenerating
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            color: Colors.black,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.auto_awesome, size: 18),
                  label: Text(
                    isGenerating
                        ? 'Generating Code...'
                        : 'Generate My Referral Code',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
