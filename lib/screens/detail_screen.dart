import 'package:flutter/material.dart';
import 'package:flutter_wisata_candi_2627_51/models/candi.dart';
import 'package:flutter_wisata_candi_2627_51/providers/favorite_provider.dart';
import 'package:flutter_wisata_candi_2627_51/screens/profile_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DetailScreen extends StatefulWidget {
  final Candi candi;

  const DetailScreen({super.key, required this.candi});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  bool _isFavorite = false;
  bool _isSignedIn = false;

  @override
  void initState() {
    super.initState();
    _checkSignInStatus(); // memeriksa status sign in
    _loadFavoriteStatus(); // memeriksa status favorit saat layar dimuat
  }

  // memeriksa status sign in
  void _checkSignInStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool signIn = prefs.getBool('isSignedIn') ?? false;
    setState(() {
      _isSignedIn = signIn;
    });
  }

  // memeriksa status favorit
  void _loadFavoriteStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool favorite = prefs.getBool('favorit_${widget.candi.name}') ?? false;
    setState(() {
      _isFavorite = favorite;
    });
  }

  Future<void> _toggleFavorite() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool isSignedIn = prefs.getBool('isSignedIn') ?? false;

    if (!isSignedIn) {
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/signin');
      return;
    }

    bool favoriteStatus = !_isFavorite;
    await prefs.setBool('favorit_${widget.candi.name}', favoriteStatus);

    if (!mounted) return;
    setState(() {
      _isSignedIn = true;
      _isFavorite = favoriteStatus;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isFav = context
        .watch<FavoriteProvider>()
        .isFavorite(widget.candi.name);

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // TODO: DetailHeader
            Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      widget.candi.imageAsset,
                      width: double.infinity,
                      height: 250,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 32,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.deepPurple[100]?.withValues(alpha: 0.7),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.arrow_back),
                    ),
                  ),
                ),
              ],
            ),

            // DetailInfo

            // DetailInfo Atas
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.candi.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          _toggleFavorite();
                        },
                        icon: Icon(
                          _isSignedIn && _isFavorite
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: _isSignedIn && _isFavorite
                              ? Colors.red
                              : null,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // DetailInfo Tengah
            SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.place, color: Colors.red),
                const SizedBox(width: 8),
                const SizedBox(
                  width: 70,
                  child: Text(
                    'Lokasi',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Text(": ${widget.candi.location}"),
              ],
            ),
            Row(
              children: [
                const Icon(Icons.calendar_month, color: Colors.blue),
                const SizedBox(width: 8),
                const SizedBox(
                  width: 70,
                  child: Text(
                    'Dibangun',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Text(": ${widget.candi.built}"),
              ],
            ),
            Row(
              children: [
                const Icon(Icons.house, color: Colors.green),
                const SizedBox(width: 8),
                const SizedBox(
                  width: 70,
                  child: Text(
                    'Tipe',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Text(": ${widget.candi.type}"),
              ],
            ),
            const SizedBox(height: 16),
            Divider(color: Colors.deepPurple.shade100),
            const SizedBox(height: 16),
            const Text(
              'Deskripsi',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text(widget.candi.description),
            // DetailGallery
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Divider(color: Colors.deepPurple.shade100),
                  const Text(
                    'Galeri',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  //SixeBox dibawah ini untuk image gallery, gunakan ListView.builder agar bisa di scroll horizontal
                  SizedBox(
                    height: 100,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: widget.candi.imageUrls.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () {},
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.network(
                                widget.candi.imageUrls[index],
                                width: 100,
                                height: 100,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Tap untuk memperbesar',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ProfileScreen()),
          );
        },
        child: const Icon(Icons.person),
      ),
    );
  }
}