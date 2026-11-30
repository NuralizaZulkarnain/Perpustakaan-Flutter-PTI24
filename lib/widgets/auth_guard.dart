import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/library_provider.dart';

/// Mengarahkan ke halaman login bila pengguna tidak berhak membuka rute.
class AuthGuard extends StatefulWidget {
  final Widget child;
  final bool adminOnly;

  const AuthGuard({super.key, required this.child, this.adminOnly = false});

  @override
  State<AuthGuard> createState() => _AuthGuardState();
}

class _AuthGuardState extends State<AuthGuard> {
  late final bool _allowed;

  @override
  void initState() {
    super.initState();
    final provider = context.read<LibraryProvider>();
    _allowed = widget.adminOnly ? provider.isAdmin : provider.isLoggedIn;
    if (!_allowed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return _allowed ? widget.child : const Scaffold();
  }
}
