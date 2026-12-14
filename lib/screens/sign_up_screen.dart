import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _namaController= TextEditingController();

  String _errorText="";
  bool _isSignedIn=false;
  bool _obscurePassword=true;

  void SignUp() async{
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String name = _namaController.text.trim();
    String username = _usernameController.text.trim();
    String password = _passwordController.text.trim();

          
    if(password.length<8 || !password.contains(RegExp(r'[A-Z]')) 
          || !password.contains(RegExp(r'[a-z]'))
          || !password.contains(RegExp(r'[0-9]'))
          || !password.contains(RegExp(r'[@#$%^&*(),.?":{}|<>]'))
          ){

            setState(() {
              _errorText =
              "Min 8 karakter,ada Huruf kapital,ada Huruf kecil,ada Karakter khusus";
            });
    
          return;
    }

    // print("Sign Up berhasil");
    // print("Name : $name");
    // print("Nama pengguna : $username ");
    // print("Password : $password");
    prefs.setString("fulname", name);
    prefs.setString("username", username);
    prefs.setString("password", password);

    Navigator.pushReplacementNamed(context, '/signin');
  }

  @override
  void dispose() {
    // TODO: implement dispose
    _namaController.dispose();
    _passwordController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
     return Scaffold(
      appBar: AppBar(title: Text('Sign Up'),) ,
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  //NAMA
                  TextFormField(
                    controller: _namaController,
                    decoration: InputDecoration(
                      labelText: 'Nama',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20,),
                  //todo 5 Pengguna
                  TextFormField(
                    controller: _usernameController,
                    decoration: InputDecoration(
                      labelText: 'Nama Pengguna',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20,),
                  //todo 6 sandi
                  TextFormField(
                    controller: _passwordController,
                    decoration: InputDecoration(
                      labelText: "Kata Sandi",
                      border: OutlineInputBorder(),
                      errorText: _errorText.isNotEmpty ? _errorText: null,
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                              _obscurePassword= !_obscurePassword;
                          });                    
                        }, 
                        icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility))
                    ),
                    obscureText: _obscurePassword,
            
                  ),
                  //todo 7 Sign In
                  const SizedBox(height: 20,),
                  ElevatedButton(
                  onPressed: () { 
                    final name = _usernameController.text.trim();
                    if (name.isEmpty) return;
                    // context.read<AuthProvider>().signIn(name);
                    //Navigator.pop(context);
                    setState(() {
                      _errorText="";
                    });

                    SignUp();
                  } ,
                   child: const Text('Sign Up')),
                  //todo 8 Sign up
                  const SizedBox(height: 20,),
                  RichText(
                      text: TextSpan(
                        text: 'Sudah punya akun? ',
                        style: const TextStyle(fontSize: 16, color: Colors.deepPurple),
                        children: [
                          TextSpan(
                            text: '(Login) di sini.',
                            style: const TextStyle(
                                color: Colors.blue,
                                decoration: TextDecoration.underline),
                            recognizer: TapGestureRecognizer()..onTap = () {},
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

  }
}