import 'dart:async';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hide_and_seek_client/hide_and_seek_client.dart';

import '../client.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _storage = FlutterSecureStorage();
  final _username = TextEditingController();
  final _code = TextEditingController();
  StreamSubscription<Lobby>? _lobbySubscription;
  User? _user;
  Lobby? _lobby;
  String? _error;
  bool _busy = true;

  @override
  void initState() {
    super.initState();
    _restoreUser();
  }

  Future<void> _restoreUser() async {
    final id = await _storage.read(key: 'userId');
    final name = await _storage.read(key: 'username');
    if (!mounted) return;
    setState(() {
      if (id != null && name != null) {
        _user = User(id: int.tryParse(id), username: name);
      }
      _busy = false;
    });
  }

  Future<void> _claimUsername() async {
    final name = _username.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Choose a username first.');
      return;
    }
    await _run(() async {
      final user = await client.user.claimUsername(name);
      await _storage.write(key: 'userId', value: '${user.id}');
      await _storage.write(key: 'username', value: user.username);
      setState(() => _user = user);
    });
  }

  Future<void> _createRoom() async {
    final user = _user;
    if (user?.id == null) return;
    await _run(() async {
      final room = await client.room.createRoom(user!.id!);
      await _watch(room.joinCode);
    });
  }

  Future<void> _joinRoom() async {
    final user = _user;
    if (user?.id == null) return;
    final code = _code.text.trim();
    if (code.isEmpty) {
      setState(() => _error = 'Enter a room code.');
      return;
    }
    await _run(() async {
      await client.room.joinRoom(code, user!.id!);
      await _watch(code);
    });
  }

  Future<void> _watch(String code) async {
    await _lobbySubscription?.cancel();
    setState(() => _lobby = null);
    _lobbySubscription = client.room
        .watchLobby(code)
        .listen(
          (lobby) {
            if (mounted) setState(() => _lobby = lobby);
          },
          onError: (Object error) {
            if (mounted) setState(() => _error = '$error');
          },
        );
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } catch (error) {
      if (mounted) setState(() => _error = '$error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _lobbySubscription?.cancel();
    _username.dispose();
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: const Color(0xff101b16),
      appBar: AppBar(
        title: const Text('HIDE & SEEK'),
        backgroundColor: const Color(0xff101b16),
        foregroundColor: const Color(0xfff5f2e8),
      ),
      body: _busy && _user == null
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: _lobby != null
                    ? _buildLobby(colors)
                    : _user == null
                    ? _buildUsername(colors)
                    : _buildRooms(colors),
              ),
            ),
    );
  }

  Widget _buildUsername(ColorScheme colors) => _panel(
    colors,
    'Pick your name',
    'One name. No password. Then find your crew.',
    [
      TextField(
        controller: _username,
        style: const TextStyle(color: Color(0xfff5f2e8)),
        cursorColor: const Color(0xffd2f36b),
        scrollPadding: const EdgeInsets.only(bottom: 160),
        textCapitalization: TextCapitalization.none,
        autocorrect: false,
        decoration: _inputDecoration('Username'),
      ),
      const SizedBox(height: 16),
      FilledButton(
        onPressed: _busy ? null : _claimUsername,
        child: const Text('Continue'),
      ),
    ],
  );

  Widget _buildRooms(ColorScheme colors) => _panel(
    colors,
    'Ready, ${_user!.username}',
    'Start a room or enter your friends’ code.',
    [
      FilledButton.icon(
        onPressed: _busy ? null : _createRoom,
        icon: const Icon(Icons.add),
        label: const Text('Create room'),
      ),
      const SizedBox(height: 24),
      TextField(
        controller: _code,
        style: const TextStyle(color: Color(0xfff5f2e8)),
        cursorColor: const Color(0xffd2f36b),
        scrollPadding: const EdgeInsets.only(bottom: 160),
        textCapitalization: TextCapitalization.characters,
        autocorrect: false,
        decoration: _inputDecoration('Room code'),
      ),
      const SizedBox(height: 12),
      OutlinedButton(
        onPressed: _busy ? null : _joinRoom,
        child: const Text('Join room'),
      ),
      if (_busy) const LinearProgressIndicator(),
    ],
  );

  Widget _buildLobby(ColorScheme colors) {
    final lobby = _lobby!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ROOM CODE',
          style: TextStyle(color: colors.secondary, letterSpacing: 2),
        ),
        const SizedBox(height: 4),
        SelectableText(
          lobby.joinCode,
          style: const TextStyle(
            color: Color(0xfff5f2e8),
            fontSize: 42,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'PLAYERS  ·  ${lobby.players.length}',
          style: TextStyle(color: colors.secondary),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ListView(
            children: [
              for (final player in lobby.players)
                ListTile(
                  leading: Icon(
                    player.isHost ? Icons.star : Icons.person,
                    color: colors.secondary,
                  ),
                  title: Text(
                    player.user?.username ?? 'Player',
                    style: const TextStyle(color: Color(0xfff5f2e8)),
                  ),
                  trailing: player.isHost ? const Text('HOST') : null,
                ),
            ],
          ),
        ),
        const Text(
          'Waiting for players…',
          style: TextStyle(color: Color(0xffbac8bd)),
        ),
      ],
    );
  }

  Widget _panel(
    ColorScheme colors,
    String title,
    String subtitle,
    List<Widget> children,
  ) => ListView(
    children: [
      const SizedBox(height: 36),
      Text(
        title,
        style: const TextStyle(
          color: Color(0xfff5f2e8),
          fontSize: 32,
          fontWeight: FontWeight.w900,
        ),
      ),
      const SizedBox(height: 8),
      Text(subtitle, style: const TextStyle(color: Color(0xffbac8bd))),
      const SizedBox(height: 28),
      ...children,
      if (_error != null) ...[
        const SizedBox(height: 16),
        Text(_error!, style: TextStyle(color: colors.error)),
      ],
    ],
  );

  InputDecoration _inputDecoration(String label) => InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: Color(0xffbac8bd)),
    floatingLabelStyle: const TextStyle(color: Color(0xffd2f36b)),
    filled: true,
    fillColor: const Color(0xff1c2a22),
    enabledBorder: const OutlineInputBorder(
      borderSide: BorderSide(color: Color(0xff526459)),
    ),
    focusedBorder: const OutlineInputBorder(
      borderSide: BorderSide(color: Color(0xffd2f36b), width: 2),
    ),
  );
}
