// lib/home.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'screen_arguments.dart';
import 'tujuan.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  String? gameid;
  String? title;
  String? thumbnail;
  String? shortDescription;
  String? description;
  String? genre;
  String? platform;
  String? release;
  String? cover;
  String? publisher;

  Future<void> getGame(String gameidParam) async {
    try {
      final response = await http.get(
        Uri.parse('https://www.freetogame.com/api/game?id=$gameidParam'),
      );
      if (response.statusCode == 200) {
        final results = jsonDecode(response.body);
        setState(() {
          gameid = gameidParam;
          title = results['title'] ?? '';
          thumbnail = results['thumbnail'] ?? '';
          shortDescription = results['short_description'] ?? '';
          description = results['description'] ?? '';
          genre = results['genre'] ?? '';
          platform = results['platform'] ?? '';
          publisher = results['publisher'] ?? '';
          release = results['release_date'] ?? '';
          cover = (results['screenshots'] != null &&
                  results['screenshots'].isNotEmpty)
              ? results['screenshots'][0]['image']
              : (thumbnail ?? '');
        });
      } else {
        setState(() {
          gameid = null;
        });
        debugPrint('Error fetching game: ${response.statusCode}');
      }
    } catch (e) {
      setState(() {
        gameid = null;
      });
      debugPrint('Exception: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    getGame('475'); // ambil game default saat aplikasi mulai
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0081c9),
      body: SafeArea(
        child: Center(
          child: gameid == null
              ? const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      child: Container(
                        padding: const EdgeInsets.all(15),
                        margin: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Column(
                          children: [
                            Image.network(
                              thumbnail ?? '',
                              errorBuilder: (context, error, stack) =>
                                  const SizedBox(
                                    height: 150,
                                    child: Center(child: Icon(Icons.image)),
                                  ),
                            ),
                            const SizedBox(height: 15),
                            Text(
                              title ?? '',
                              style: const TextStyle(fontSize: 24),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("Genre: ${genre ?? '-'}"),
                                    Text("Platform: ${platform ?? '-'}"),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("Publisher: ${publisher ?? '-'}"),
                                    Text("Release: ${release ?? '-'}"),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          Tujuan.routeName,
                          arguments: ScreenArguments(
                            cover ?? thumbnail ?? '',
                            title ?? '',
                            description ?? '',
                            shortDescription ?? '',
                          ),
                        );
                      },
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
