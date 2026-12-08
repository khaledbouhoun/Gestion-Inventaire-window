import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:invontaire_win/class/admin_session.dart';
import 'package:invontaire_win/class/crud.dart';
import 'package:invontaire_win/constant/linkapi.dart';

/// Back-office sign-in: an ADMINISTRATOR account is required (the server
/// refuses administrative actions to employees and to the shared key alone).
class AdminLoginPage extends StatefulWidget {
  const AdminLoginPage({super.key, required this.onLoggedIn, this.message});

  /// Opens the back-office once an administrator is signed in.
  final VoidCallback onLoggedIn;
  final String? message;

  @override
  State<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends State<AdminLoginPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _hidden = true;
  String? _error;

  /// Administrator names offered in the dropdown. null while loading or when
  /// the server cannot give the list (older server, offline): the page then
  /// falls back to typing the name.
  List<String>? _admins;
  String? _selectedAdmin;
  bool _loadingAdmins = true;

  @override
  void initState() {
    super.initState();
    _error = widget.message;
    _loadAdmins();
  }

  Future<void> _loadAdmins() async {
    List<String>? names;
    try {
      final res = await Get.find<Crud>().get(AppLink.admins);
      final body = res.body;
      if (res.statusCode == 200 && body is List) {
        names = body
            .map((x) => x is Map ? (x['usr_nom'] ?? '').toString() : '')
            .where((n) => n.trim().isNotEmpty)
            .toSet()
            .toList();
      }
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _loadingAdmins = false;
      _admins = (names == null || names.isEmpty) ? null : names;
      if (_admins != null && _admins!.length == 1) _selectedAdmin = _admins!.first;
    });
  }

  String get _userName => _admins != null ? (_selectedAdmin ?? '') : _name.text.trim();

  @override
  void dispose() {
    _name.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final res = await Get.find<Crud>().post(AppLink.login, {
        'usr_nom': _userName,
        'usr_pas': _password.text,
        'device_name': 'windows-${Platform.localHostname}',
      });
      final body = res.body;
      if (res.statusCode == 200 && body is Map && (body['token'] ?? '').toString().isNotEmpty) {
        if (body['usr_role'] != 'admin') {
          // Not an administrator: give the token back immediately.
          AdminSession.token = body['token'].toString();
          try {
            await Get.find<Crud>().post(AppLink.logout, {});
          } catch (_) {}
          AdminSession.clear();
          setState(() => _error = "Ce compte n'est pas administrateur.");
          return;
        }
        AdminSession.token = body['token'].toString();
        AdminSession.usrNo = body['usr_no'] is num ? (body['usr_no'] as num).toInt() : null;
        AdminSession.usrNom = body['usr_nom']?.toString();
        _password.clear();
        widget.onLoggedIn();
      } else if (res.statusCode == 200) {
        setState(() => _error = "Le serveur n'a pas délivré de jeton : mettez à jour le serveur.");
      } else if (res.statusCode == 401) {
        setState(() => _error = 'Utilisateur ou mot de passe incorrect.');
      } else if (res.statusCode == 429) {
        setState(() => _error = 'Trop de tentatives. Réessayez dans une minute.');
      } else {
        setState(() => _error = 'Connexion refusée (HTTP ${res.statusCode}).');
      }
    } catch (e) {
      setState(() => _error = 'Serveur injoignable : $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _form,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Inventaire — Administration', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 4),
                    const Text('Connexion avec un compte administrateur.'),
                    const SizedBox(height: 20),
                    if (_loadingAdmins)
                      const InputDecorator(
                        decoration: InputDecoration(labelText: 'Utilisateur', prefixIcon: Icon(Icons.person_outline)),
                        child: LinearProgressIndicator(),
                      )
                    else if (_admins != null)
                      DropdownButtonFormField<String>(
                        initialValue: _selectedAdmin,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Utilisateur', prefixIcon: Icon(Icons.person_outline)),
                        items: [
                          for (final n in _admins!) DropdownMenuItem(value: n, child: Text(n, overflow: TextOverflow.ellipsis)),
                        ],
                        onChanged: _busy ? null : (v) => setState(() => _selectedAdmin = v),
                        validator: (v) => (v ?? '').isEmpty ? 'Obligatoire' : null,
                      )
                    else
                      TextFormField(
                        controller: _name,
                        decoration: const InputDecoration(labelText: 'Utilisateur', prefixIcon: Icon(Icons.person_outline)),
                        validator: (v) => (v ?? '').trim().isEmpty ? 'Obligatoire' : null,
                      ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _password,
                      obscureText: _hidden,
                      onFieldSubmitted: (_) => _busy || _loadingAdmins ? null : _login(),
                      decoration: InputDecoration(
                        labelText: 'Mot de passe',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(_hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                          onPressed: () => setState(() => _hidden = !_hidden),
                        ),
                      ),
                      validator: (v) => (v ?? '').isEmpty ? 'Obligatoire' : null,
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                    ],
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: _busy || _loadingAdmins ? null : _login,
                      child: _busy
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Text('Se connecter'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
