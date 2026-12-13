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
  Timer? _gameRefreshTimer;
  User? _user;
  Lobby? _lobby;
  GameMode _selectedMode = GameMode.simple;
  int _selectedHidingTime = 10;
  String? _joinCode;
  String? _error;
  bool _busy = true;
  bool _refreshInFlight = false;

  @override
  void initState() {
    super.initState();
    _restoreUser();
  }

  Future<void> _restoreUser() async {
    final id = await _storage.read(key: 'userId');
    final name = await _storage.read(key: 'username');
    final savedRoomCode = await _storage.read(key: 'roomCode');
    if (!mounted) return;
    setState(() {
      if (id != null && name != null) {
        _user = User(id: int.tryParse(id), username: name);
      }
      _busy = false;
    });
    if (_user?.id != null && savedRoomCode != null) {
      await _watch(savedRoomCode);
    }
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
      await _enterRoom(room.joinCode);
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
      await _enterRoom(code);
    });
  }

  Future<void> _enterRoom(String code) async {
    await _storage.write(key: 'roomCode', value: code);
    await _watch(code);
  }

  Future<void> _watch(String code) async {
    await _lobbySubscription?.cancel();
    _gameRefreshTimer?.cancel();
    _joinCode = code;
    setState(() {
      _lobby = null;
      _error = null;
    });
    _lobbySubscription = client.room
        .watchLobby(code)
        .listen(
          (lobby) {
            if (!mounted) return;
            final isInitialSnapshot = _lobby == null;
            final ownPlayer = _playerForUser(lobby);
            setState(() {
              _lobby = lobby;
              if (isInitialSnapshot) {
                _selectedMode = ownPlayer?.modeVote ?? GameMode.simple;
                _selectedHidingTime = ownPlayer?.hidingTimeVote ?? 10;
              }
            });
            if (lobby.status == RoomStatus.playing) _startGameRefresh();
            if (lobby.phase == GamePhase.finished ||
                (lobby.phase == GamePhase.hunting &&
                    lobby.gameMode == GameMode.unlimited)) {
              _gameRefreshTimer?.cancel();
              _gameRefreshTimer = null;
            }
          },
          onError: (Object error) {
            if (mounted) setState(() => _error = '$error');
          },
        );
  }

  Player? _playerForUser(Lobby lobby) {
    final userId = _user?.id;
    if (userId == null) return null;
    for (final player in lobby.players) {
      if (player.userId == userId) return player;
    }
    return null;
  }

  Future<void> _submitVote() async {
    final code = _joinCode;
    final userId = _user?.id;
    if (code == null || userId == null) return;
    await _run(() async {
      final lobby = await client.room.submitVote(
        code,
        userId,
        _selectedMode,
        _selectedHidingTime,
      );
      if (mounted) setState(() => _lobby = lobby);
    });
  }

  Future<void> _startGame() async {
    final code = _joinCode;
    final userId = _user?.id;
    if (code == null || userId == null) return;
    await _run(() async {
      final lobby = await client.room.startGame(code, userId);
      if (mounted) setState(() => _lobby = lobby);
      _startGameRefresh();
    });
  }

  void _startGameRefresh() {
    if (_gameRefreshTimer != null || _joinCode == null || _user?.id == null) {
      return;
    }
    Future<void> refresh() async {
      if (_refreshInFlight) return;
      _refreshInFlight = true;
      try {
        final lobby = await client.room.getGameState(_joinCode!, _user!.id!);
        if (mounted) {
          setState(() {
            _lobby = lobby;
            _error = null;
          });
        }
        if (lobby.phase == GamePhase.finished ||
            (lobby.phase == GamePhase.hunting &&
                lobby.gameMode == GameMode.unlimited)) {
          _gameRefreshTimer?.cancel();
          _gameRefreshTimer = null;
        }
      } catch (error) {
        if (mounted) setState(() => _error = '$error');
      } finally {
        _refreshInFlight = false;
      }
    }

    unawaited(refresh());
    _gameRefreshTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => unawaited(refresh()),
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
    _gameRefreshTimer?.cancel();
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

  Widget _buildLobby(ColorScheme colors) => _lobby!.status == RoomStatus.waiting
      ? _buildVotingLobby(colors)
      : _buildGame(colors);

  Widget _buildVotingLobby(ColorScheme colors) {
    final lobby = _lobby!;
    final ownPlayer = _playerForUser(lobby);
    final isHost = ownPlayer?.isHost ?? false;
    return ListView(
      children: [
        if (_busy) const LinearProgressIndicator(),
        Text(
          'ROOM CODE',
          style: TextStyle(color: colors.secondary, letterSpacing: 2),
        ),
        SelectableText(
          lobby.joinCode,
          style: const TextStyle(
            color: Color(0xfff5f2e8),
            fontSize: 36,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Choose a mode',
          style: TextStyle(
            color: Color(0xfff5f2e8),
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        RadioGroup<GameMode>(
          groupValue: _selectedMode,
          onChanged: (value) {
            if (value != null) setState(() => _selectedMode = value);
          },
          child: Column(
            children: [
              for (final mode in GameMode.values)
                RadioListTile<GameMode>(
                  value: mode,
                  activeColor: const Color(0xffd2f36b),
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    _modeName(mode),
                    style: const TextStyle(color: Color(0xfff5f2e8)),
                  ),
                  subtitle: Text(
                    _modeDescription(mode),
                    style: const TextStyle(color: Color(0xffbac8bd)),
                  ),
                ),
            ],
          ),
        ),
        DropdownButtonFormField<int>(
          initialValue: _selectedHidingTime,
          decoration: _inputDecoration('Hiding time (minutes)'),
          dropdownColor: const Color(0xff1c2a22),
          style: const TextStyle(color: Color(0xfff5f2e8)),
          items: [
            for (var minutes = 1; minutes <= 60; minutes++)
              DropdownMenuItem(value: minutes, child: Text('$minutes minutes')),
          ],
          onChanged: (value) {
            if (value != null) setState(() => _selectedHidingTime = value);
          },
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _busy ? null : _submitVote,
          child: Text(
            ownPlayer?.modeVote == null ? 'Submit votes' : 'Update votes',
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(_error!, style: TextStyle(color: colors.error)),
        ],
        const SizedBox(height: 20),
        Text(
          'PLAYERS  ·  ${lobby.players.length}',
          style: TextStyle(color: colors.secondary),
        ),
        for (final player in lobby.players)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              player.isHost ? Icons.star : Icons.person,
              color: colors.secondary,
            ),
            title: Text(
              player.user?.username ?? 'Player',
              style: const TextStyle(color: Color(0xfff5f2e8)),
            ),
            subtitle: Text(
              player.modeVote == null || player.hidingTimeVote == null
                  ? 'No vote yet'
                  : '${_modeName(player.modeVote!)} · ${player.hidingTimeVote} min',
              style: const TextStyle(color: Color(0xffbac8bd)),
            ),
            trailing: player.isHost
                ? const Text('HOST', style: TextStyle(color: Color(0xffd2f36b)))
                : Icon(
                    player.modeVote != null && player.hidingTimeVote != null
                        ? Icons.check_circle
                        : Icons.hourglass_empty,
                    color:
                        player.modeVote != null && player.hidingTimeVote != null
                        ? const Color(0xffd2f36b)
                        : const Color(0xffbac8bd),
                  ),
          ),
        if (isHost) ...[
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: !_busy && lobby.players.length >= 2 ? _startGame : null,
            icon: const Icon(Icons.play_arrow),
            label: const Text('Start game'),
          ),
          if (lobby.players.length < 2)
            const Text(
              'At least 2 players are needed to start.',
              style: TextStyle(color: Color(0xffbac8bd)),
            ),
        ] else
          const Text(
            'Waiting for the host to start…',
            style: TextStyle(color: Color(0xffbac8bd)),
          ),
      ],
    );
  }

  Widget _buildGame(ColorScheme colors) {
    final lobby = _lobby!;
    final player = _playerForUser(lobby);
    final isChaser = player?.role == PlayerRole.chaser;
    final mode = lobby.gameMode ?? GameMode.simple;
    final phaseLabel = switch (lobby.phase) {
      GamePhase.hiding => 'HIDING',
      GamePhase.hunting => 'HUNTING',
      GamePhase.finished => 'FINISHED',
      GamePhase.lobby => 'LOBBY',
    };
    final roleLabel = isChaser ? 'CHASER' : 'HIDER';

    return ListView(
      children: [
        if (_busy) const LinearProgressIndicator(),
        Text(
          'ROOM CODE',
          style: TextStyle(color: colors.secondary, letterSpacing: 2),
        ),
        SelectableText(
          lobby.joinCode,
          style: const TextStyle(
            color: Color(0xfff5f2e8),
            fontSize: 36,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          _modeName(mode).toUpperCase(),
          style: TextStyle(color: colors.secondary, letterSpacing: 2),
        ),
        const SizedBox(height: 8),
        Text(
          roleLabel,
          style: const TextStyle(
            color: Color(0xfff5f2e8),
            fontSize: 36,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          phaseLabel,
          style: const TextStyle(
            color: Color(0xffd2f36b),
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        if (lobby.phase == GamePhase.hiding) ...[
          const SizedBox(height: 8),
          Text(
            isChaser
                ? 'Wait while the hiders get ready.'
                : 'Find a hiding place before the chaser starts.',
            style: const TextStyle(color: Color(0xffbac8bd)),
          ),
        ],
        if (lobby.phase == GamePhase.hiding || lobby.phase == GamePhase.hunting)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              lobby.secondsRemaining == null
                  ? 'No time limit'
                  : _formatTime(lobby.secondsRemaining!),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xfff5f2e8),
                fontSize: 48,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        if (lobby.phase == GamePhase.finished)
          const Padding(
            padding: EdgeInsets.only(top: 24),
            child: Text(
              'Time is up, hiders win',
              style: TextStyle(
                color: Color(0xfff5f2e8),
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        if (_error != null)
          Text(_error!, style: TextStyle(color: colors.error)),
        Text(
          'Hiding time: ${lobby.hidingTimeMinutes ?? 1} minutes',
          style: const TextStyle(color: Color(0xffbac8bd)),
        ),
      ],
    );
  }

  String _modeName(GameMode mode) => switch (mode) {
    GameMode.simple => 'Simple',
    GameMode.unlimited => 'Unlimited',
    GameMode.zombie => 'Zombie',
  };

  String _modeDescription(GameMode mode) => switch (mode) {
    GameMode.simple => 'Caught hiders are out.',
    GameMode.unlimited =>
      'The hunt has no time limit and ends when everyone is caught.',
    GameMode.zombie =>
      'Caught hiders become chasers; the last hider left wins.',
  };

  String _formatTime(int seconds) =>
      '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';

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
