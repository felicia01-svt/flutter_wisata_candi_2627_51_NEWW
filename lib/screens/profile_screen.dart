import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter/material.dart';
import 'package:flutter_wisata_candi_2627_51/data/candi_data.dart';
import 'package:flutter_wisata_candi_2627_51/screens/sign_in_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool isSignedIn = false;
  String fullName = '';
  String userName = '';
  int favoriteCandiCount = 0;

  void showprofile() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool signedIn = prefs.getBool('isSignedIn') ?? false;

    String decryptedName = '';
    String decryptedUsername = '';

    if (signedIn) {
      final encryptedName = prefs.getString('fullname') ?? '';
      final encryptedUsername = prefs.getString('username') ?? '';
      final keyString = prefs.getString('key') ?? '';
      final ivString = prefs.getString('iv') ?? '';

      if (encryptedName.isNotEmpty &&
          encryptedUsername.isNotEmpty &&
          keyString.isNotEmpty &&
          ivString.isNotEmpty) {
        try {
          final encrypt.Key key = encrypt.Key.fromBase64(keyString);
          final encrypt.IV iv = encrypt.IV.fromBase64(ivString);
          final encrypter = encrypt.Encrypter(encrypt.AES(key));

          decryptedName = encrypter.decrypt64(encryptedName, iv: iv);
          decryptedUsername = encrypter.decrypt64(encryptedUsername, iv: iv);
        } catch (e) {
          // Jika data lama belum terenkripsi, reset status login
          signedIn = false;
          await prefs.setBool('isSignedIn', false);
        }
      }
    }

    int count = 0;
    for (var candi in candiList) {
      if (prefs.getBool('favorit_${candi.name}') ?? false) {
        count++;
      }
    }

    if (!mounted) return;
    setState(() {
      isSignedIn = signedIn;
      fullName = decryptedName;
      userName = decryptedUsername;
      favoriteCandiCount = count;
    });
  }

  @override
  void initState() {
    super.initState();
    showprofile();
  }

  void signIn() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SignInScreen()),
    ).then((_) {
      showprofile();
    });
  }

  void signOut() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isSignedIn', false);

    if (!mounted) return;
    setState(() {
      isSignedIn = false;
      fullName = '';
      userName = '';
      favoriteCandiCount = 0;
    });

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SignInScreen()),
    ).then((_) {
      showprofile();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Stack(
          children: [
            Container(
              height: 200,
              width: double.infinity,
              color: Colors.deepPurple,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  // Profile Header
                  Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 150),
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(width: 2, color: Colors.purple),
                              shape: BoxShape.circle,
                            ),
                            child: const CircleAvatar(
                              radius: 50,
                              backgroundImage:
                                  AssetImage('images/placeholder_image.png'),
                            ),
                          ),
                          if (isSignedIn)
                            IconButton(
                              onPressed: () {},
                              icon: const Icon(
                                Icons.camera_alt,
                                color: Colors.deepPurple,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Profile Info
                  Row(
                    children: [
                      SizedBox(
                        width: MediaQuery.of(context).size.width / 3,
                        child: const Row(
                          children: [
                            Icon(Icons.lock, color: Colors.amber),
                            SizedBox(width: 8),
                            Text(
                              'Pengguna',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Text(
                          ' : $userName',
                          style: const TextStyle(fontSize: 18),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Divider(color: Colors.deepPurple),
                  Row(
                    children: [
                      SizedBox(
                        width: MediaQuery.of(context).size.width / 3,
                        child: const Row(
                          children: [
                            Icon(Icons.person, color: Colors.blue),
                            SizedBox(width: 8),
                            Text(
                              'Nama',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Text(
                          ' : $fullName',
                          style: const TextStyle(fontSize: 18),
                        ),
                      ),
                      if (isSignedIn) const Icon(Icons.edit),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Divider(color: Colors.deepPurple),
                  Row(
                    children: [
                      SizedBox(
                        width: MediaQuery.of(context).size.width / 3,
                        child: const Row(
                          children: [
                            Icon(Icons.favorite, color: Colors.blue),
                            SizedBox(width: 8),
                            Text(
                              'Favorit',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Text(
                          ' : $favoriteCandiCount',
                          style: const TextStyle(fontSize: 18),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Divider(color: Colors.deepPurple),
                  const SizedBox(height: 24),

                  // Profile Action
                  Center(
                    child: isSignedIn
                        ? TextButton(
                            onPressed: () {
                              signOut();
                            },
                            child: const Text(
                              'Signed Out',
                              style: TextStyle(fontSize: 16),
                            ),
                          )
                        : TextButton(
                            onPressed: () {
                              signIn();
                            },
                            child: const Text(
                              'Signed In',
                              style: TextStyle(fontSize: 16),
                            ),
                          ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}