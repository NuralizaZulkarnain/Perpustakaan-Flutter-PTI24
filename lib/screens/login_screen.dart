import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'main_screen.dart';
import 'admin_screen.dart';
import '../providers/library_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  bool _isPasswordVisible = false;
  bool _isLoading = false;
  bool _isLoginMode = true;
  String _savedEmail = '';
  bool _rememberMe = false;
  
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  final _nameFocusNode = FocusNode();
  final _confirmPasswordFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _loadSavedEmail();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _confirmPasswordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _nameFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();
    super.dispose();
  }

  // Memuat email yang tersimpan
  Future<void> _loadSavedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString('saved_email');
    final rememberMe = prefs.getBool('remember_me') ?? false;
    
    if (mounted) {
      setState(() {
        _savedEmail = savedEmail ?? '';
        _rememberMe = rememberMe;
        if (_savedEmail.isNotEmpty && rememberMe) {
          _emailController.text = _savedEmail;
        }
      });
    }
  }

  // Menyimpan email
  Future<void> _saveEmail(String email, bool remember) async {
    final prefs = await SharedPreferences.getInstance();
    if (remember && email.isNotEmpty) {
      await prefs.setString('saved_email', email);
      await prefs.setBool('remember_me', true);
    } else {
      await prefs.remove('saved_email');
      await prefs.setBool('remember_me', false);
    }
  }

  // Menghapus email tersimpan
  Future<void> _clearSavedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('saved_email');
    await prefs.setBool('remember_me', false);
    if (mounted) {
      setState(() {
        _savedEmail = '';
        _rememberMe = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2E7D32), Color(0xFF4CAF50)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildLogo(),
                  const SizedBox(height: 24),
                  const Text('Smart Library', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
                  const Text('Teman Belajar Setiap Hari', style: TextStyle(fontSize: 16, color: Colors.white70)),
                  const SizedBox(height: 48),
                  _buildFormCard(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: const Icon(Icons.auto_stories, size: 60, color: Color(0xFF2E7D32)),
    );
  }

  Widget _buildFormCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 5)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_isLoginMode ? 'Login' : 'Daftar Akun', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32))),
          const SizedBox(height: 8),
          Text(_isLoginMode ? 'Silakan login untuk melanjutkan' : 'Buat akun baru untuk memulai', style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 24),
          
          if (!_isLoginMode) _buildNameField(),
          _buildEmailField(),
          _buildPasswordField(),
          if (!_isLoginMode) _buildConfirmPasswordField(),
          if (_isLoginMode) _buildRememberMeCheckbox(),
          
          const SizedBox(height: 24),
          _buildSubmitButton(),
          const SizedBox(height: 16),
          _buildToggleButton(),
          if (_isLoginMode && _savedEmail.isNotEmpty) _buildClearSavedButton(),
        ],
      ),
    );
  }

  Widget _buildNameField() {
    return Column(
      children: [
        TextField(
          controller: _nameController,
          focusNode: _nameFocusNode,
          textInputAction: TextInputAction.next,
          onSubmitted: (_) => _emailFocusNode.requestFocus(),
          decoration: InputDecoration(
            labelText: 'Nama Lengkap',
            hintText: 'Masukkan nama lengkap',
            prefixIcon: const Icon(Icons.person_outline),
            border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)), 
              borderSide: const BorderSide(color: Color(0xFF2E7D32), width: 2)
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)), 
              borderSide: BorderSide(color: Colors.grey.shade300)
            ),
            filled: true,
            fillColor: Colors.grey.shade50,
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildEmailField() {
    return Column(
      children: [
        TextField(
          controller: _emailController,
          focusNode: _emailFocusNode,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          onSubmitted: (_) => _passwordFocusNode.requestFocus(),
          decoration: InputDecoration(
            labelText: 'Email',
            hintText: 'contoh@email.com',
            prefixIcon: const Icon(Icons.email_outlined),
            suffixIcon: _savedEmail.isNotEmpty && _isLoginMode && !_rememberMe
                ? IconButton(
                    icon: const Icon(Icons.clear, size: 18), 
                    onPressed: () { 
                      setState(() { 
                        _emailController.clear(); 
                        _clearSavedEmail();
                      }); 
                    }
                  )
                : null,
            border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)), 
              borderSide: const BorderSide(color: Color(0xFF2E7D32), width: 2)
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)), 
              borderSide: BorderSide(color: Colors.grey.shade300)
            ),
            filled: true,
            fillColor: Colors.grey.shade50,
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildPasswordField() {
    return Column(
      children: [
        TextField(
          controller: _passwordController,
          focusNode: _passwordFocusNode,
          obscureText: !_isPasswordVisible,
          textInputAction: _isLoginMode ? TextInputAction.done : TextInputAction.next,
          onSubmitted: (_) {
            if (!_isLoginMode) { _confirmPasswordFocusNode.requestFocus(); } else { _handleSubmit(); }
          },
          decoration: InputDecoration(
            labelText: 'Password',
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              icon: Icon(_isPasswordVisible ? Icons.visibility_off : Icons.visibility, color: Colors.grey),
              onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)), 
              borderSide: const BorderSide(color: Color(0xFF2E7D32), width: 2)
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)), 
              borderSide: BorderSide(color: Colors.grey.shade300)
            ),
            filled: true,
            fillColor: Colors.grey.shade50,
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildConfirmPasswordField() {
    return Column(
      children: [
        TextField(
          controller: _confirmPasswordController,
          focusNode: _confirmPasswordFocusNode,
          obscureText: true,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _handleSubmit(),
          decoration: InputDecoration(
            labelText: 'Konfirmasi Password',
            prefixIcon: const Icon(Icons.lock_outline),
            border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)), 
              borderSide: const BorderSide(color: Color(0xFF2E7D32), width: 2)
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)), 
              borderSide: BorderSide(color: Colors.grey.shade300)
            ),
            filled: true,
            fillColor: Colors.grey.shade50,
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildRememberMeCheckbox() {
    return Row(
      children: [
        Checkbox(
          value: _rememberMe,
          onChanged: (bool? value) {
            setState(() {
              _rememberMe = value ?? false;
              if (!_rememberMe) {
                _clearSavedEmail();
              }
            });
          },
          activeColor: const Color(0xFF2E7D32),
        ),
        const Text('Ingat email saya'),
        const Spacer(),
        if (_savedEmail.isNotEmpty && _rememberMe)
          TextButton(
            onPressed: () {
              setState(() {
                _emailController.clear();
                _clearSavedEmail();
              });
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus email tersimpan'),
          ),
      ],
    );
  }

  Widget _buildClearSavedButton() {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.info_outline, size: 12, color: Colors.grey.shade400),
          const SizedBox(width: 4),
          Text(
            'Email tersimpan: $_savedEmail',
            style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleSubmit,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF2E7D32),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: _isLoading
            ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)))
            : Text(_isLoginMode ? 'Login' : 'Daftar', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _buildToggleButton() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(_isLoginMode ? 'Belum punya akun?' : 'Sudah punya akun?', style: const TextStyle(color: Colors.grey)),
        TextButton(
          onPressed: () { 
            setState(() { 
              _isLoginMode = !_isLoginMode; 
              _clearFields(); 
            }); 
          },
          child: Text(_isLoginMode ? 'Register' : 'Login', style: const TextStyle(color: Color(0xFFFFA726), fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  void _clearFields() {
    _passwordController.clear();
    _nameController.clear();
    _confirmPasswordController.clear();
    if (_isLoginMode && _savedEmail.isNotEmpty && _rememberMe) {
      _emailController.text = _savedEmail;
    } else if (!_isLoginMode) {
      _emailController.clear();
    }
  }

  void _handleSubmit() {
    if (_isLoginMode) { _showRoleSelectionDialog(); } else { _register(); }
  }

  void _showRoleSelectionDialog() {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Email dan password harus diisi!'), backgroundColor: Colors.red));
      return;
    }
    
    // Simpan email jika remember me dicentang
    _saveEmail(email, _rememberMe);
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Pilih Role Login', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Login sebagai apa?', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(child: GestureDetector(
                  onTap: () => _loginAsMember(dialogContext),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF2E7D32), Color(0xFF4CAF50)]), borderRadius: BorderRadius.circular(12)),
                    child: const Column(children: [Icon(Icons.person, color: Colors.white, size: 32), SizedBox(height: 8), Text('Member', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))]),
                  ),
                )),
                const SizedBox(width: 16),
                Expanded(child: GestureDetector(
                  onTap: () => _loginAsAdminRole(dialogContext),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF1A237E), Color(0xFF3949AB)]), borderRadius: BorderRadius.circular(12)),
                    child: const Column(children: [Icon(Icons.admin_panel_settings, color: Colors.white, size: 32), SizedBox(height: 8), Text('Admin', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))]),
                  ),
                )),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _loginAsMember(BuildContext dialogContext) async {
    Navigator.pop(dialogContext);
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 1));
    final provider = Provider.of<LibraryProvider>(context, listen: false);
    final success = provider.loginUser(email, password);
    if (mounted) {
      setState(() => _isLoading = false);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Login berhasil!'), backgroundColor: Colors.green));
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainScreen()));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Email atau password salah!'), backgroundColor: Colors.red));
      }
    }
  }

  void _loginAsAdminRole(BuildContext dialogContext) async {
    Navigator.pop(dialogContext);
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    
    if (email == 'admin@smartlibrary.com' && password == 'admin123') {
      setState(() => _isLoading = true);
      await Future.delayed(const Duration(seconds: 1));
      final provider = Provider.of<LibraryProvider>(context, listen: false);
      provider.loginAsAdmin();
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Login Admin berhasil!'), backgroundColor: Colors.green));
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AdminScreen()));
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Email atau password admin salah!'), backgroundColor: Colors.red));
    }
  }

  void _register() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;
    
    if (name.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nama lengkap harus diisi!'), backgroundColor: Colors.red)); return; }
    if (email.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Email harus diisi!'), backgroundColor: Colors.red)); return; }
    if (!email.contains('@')) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Email tidak valid!'), backgroundColor: Colors.red)); return; }
    if (password.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password harus diisi!'), backgroundColor: Colors.red)); return; }
    if (password.length < 6) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password minimal 6 karakter!'), backgroundColor: Colors.red)); return; }
    if (password != confirmPassword) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password tidak cocok!'), backgroundColor: Colors.red)); return; }
    
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 1));
    final provider = Provider.of<LibraryProvider>(context, listen: false);
    final success = provider.registerUser(name, email, password);
    
    if (mounted) {
      setState(() => _isLoading = false);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pendaftaran berhasil! Silakan login.'), backgroundColor: Colors.green));
        setState(() { 
          _isLoginMode = true; 
          _emailController.text = email; 
          _passwordController.clear(); 
          _nameController.clear(); 
          _confirmPasswordController.clear();
          _rememberMe = true;
        });
        _saveEmail(email, true);
        _showRoleSelectionDialog();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Email sudah terdaftar!'), backgroundColor: Colors.red));
      }
    }
  }
}