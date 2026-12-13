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

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  static const _storage = FlutterSecureStorage();
  final _username = TextEditingController();
  final _code = TextEditingController();
  StreamSubscription<Lobby>? _lobbySubscription;
  Timer? _gameRefreshTimer;
  late final AnimationController _finishedAnimation;
  User? _user;
  Lobby? _lobby;
  GameMode _selectedMode = GameMode.simple;
  int _selectedHeadStart = 20;
  int _selectedHidersTime = 10;
  int _finishedScreen = 0;
  String? _joinCode;
  String? _error;
  bool _busy = true;
  bool _refreshInFlight = false;
  bool _waitingForHost = false;

  @override
  void initState() {
    super.initState();
    _finishedAnimation = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );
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
            final previous = _lobby;
            final ownPlayer = _playerForUser(lobby);
            setState(() {
              _lobby = lobby;
              if (isInitialSnapshot) {
                _selectedMode = ownPlayer?.modeVote ?? GameMode.simple;
                _selectedHeadStart = ownPlayer?.headStartVoteSeconds ?? 20;
                _selectedHidersTime = ownPlayer?.hidingTimeVote ?? 10;
              }
              if (lobby.status == RoomStatus.waiting) _waitingForHost = false;
              if (lobby.status == RoomStatus.playing &&
                  previous?.status != RoomStatus.playing) {
                _finishedScreen = 0;
                _waitingForHost = false;
              }
            });
            if (lobby.phase == GamePhase.finished &&
                previous?.phase != GamePhase.finished) {
              _finishedAnimation.repeat(reverse: true);
            } else if (lobby.phase != GamePhase.finished) {
              _finishedAnimation.stop();
            }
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
        _selectedHeadStart,
        _selectedHidersTime,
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

  Future<void> _playAgain() async {
    final code = _joinCode;
    final userId = _user?.id;
    if (code == null || userId == null) return;
    await _run(() async {
      final lobby = await client.room.playAgain(code, userId);
      if (mounted) setState(() => _lobby = lobby);
      _startGameRefresh();
    });
  }

  Future<void> _returnToLobby() async {
    final code = _joinCode;
    final userId = _user?.id;
    if (code == null || userId == null) return;
    await _run(() async {
      final lobby = await client.room.returnToLobby(code, userId);
      if (mounted) {
        setState(() {
          _lobby = lobby;
          _waitingForHost = lobby.status != RoomStatus.waiting;
        });
      }
    });
  }

  Future<void> _goHome() async {
    final code = _joinCode;
    final userId = _user?.id;
    if (code != null && userId != null) {
      try {
        await client.room.leaveRoom(code, userId);
      } catch (_) {
        // Going home should remain possible if the room is already gone.
      }
    }
    await _stopRoomUpdates();
    await _storage.delete(key: 'roomCode');
    if (!mounted) return;
    setState(() {
      _lobby = null;
      _joinCode = null;
      _waitingForHost = false;
      _error = null;
    });
  }

  Future<void> _leaveRoom() async {
    final code = _joinCode;
    final userId = _user?.id;
    if (code == null || userId == null) return;
    await _run(() async {
      await client.room.leaveRoom(code, userId);
      await _stopRoomUpdates();
      await _storage.delete(key: 'roomCode');
      if (mounted) {
        setState(() {
          _lobby = null;
          _joinCode = null;
          _waitingForHost = false;
        });
      }
    });
  }

  Future<void> _stopRoomUpdates() async {
    await _lobbySubscription?.cancel();
    _lobbySubscription = null;
    _gameRefreshTimer?.cancel();
    _gameRefreshTimer = null;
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
          final previous = _lobby;
          if (lobby.phase == GamePhase.finished &&
              previous?.phase != GamePhase.finished) {
            _finishedScreen = 0;
            _waitingForHost = false;
            _finishedAnimation.repeat(reverse: true);
          } else if (lobby.phase != GamePhase.finished) {
            _finishedAnimation.stop();
          }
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
    _finishedAnimation.dispose();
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
        actions: [
          if (_lobby != null)
            IconButton(
              tooltip: 'Leave room',
              onPressed: _busy ? null : _leaveRoom,
              icon: const Icon(Icons.exit_to_app),
            ),
        ],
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

  Widget _buildLobby(ColorScheme colors) => _waitingForHost
      ? _buildWaitingForHost()
      : _lobby!.status == RoomStatus.waiting
      ? _buildVotingLobby(colors)
      : _buildGame(colors);

  Widget _buildWaitingForHost() {
    final hostPresent = _lobby!.players.any((player) => player.isHost);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            hostPresent ? 'Waiting for host' : 'The host has left this room.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xfff5f2e8), fontSize: 24),
          ),
          const SizedBox(height: 16),
          Text(
            'Room code: ${_lobby!.joinCode}',
            style: const TextStyle(color: Color(0xffbac8bd)),
          ),
          if (!hostPresent) ...[
            const SizedBox(height: 12),
            FilledButton(onPressed: _goHome, child: const Text('Go to home')),
          ],
        ],
      ),
    );
  }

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
        if (!lobby.players.any((player) => player.isHost)) ...[
          const SizedBox(height: 12),
          const Text(
            'The host has left this room.',
            style: TextStyle(color: Color(0xfff5f2e8)),
          ),
          TextButton(onPressed: _goHome, child: const Text('Go to home')),
        ],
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
        Text(
          'Head start: $_selectedHeadStart seconds',
          style: const TextStyle(color: Color(0xfff5f2e8)),
        ),
        Slider(
          value: _selectedHeadStart.toDouble(),
          min: 10,
          max: 50,
          divisions: 40,
          activeColor: const Color(0xffd2f36b),
          label: '$_selectedHeadStart seconds',
          onChanged: (value) =>
              setState(() => _selectedHeadStart = value.round()),
        ),
        Text(
          "Hiders' time: $_selectedHidersTime minutes",
          style: const TextStyle(color: Color(0xfff5f2e8)),
        ),
        Slider(
          value: _selectedHidersTime.toDouble(),
          min: 1,
          max: 60,
          divisions: 59,
          activeColor: const Color(0xffd2f36b),
          label: '$_selectedHidersTime minutes',
          onChanged: (value) =>
              setState(() => _selectedHidersTime = value.round()),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _busy ? null : _submitVote,
          child: Text(
            'Submit vote',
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
              player.modeVote == null ||
                      player.headStartVoteSeconds == null ||
                      player.hidingTimeVote == null
                  ? 'No vote yet'
                  : '${_modeName(player.modeVote!)} · ${player.headStartVoteSeconds}s · ${player.hidingTimeVote} min',
              style: const TextStyle(color: Color(0xffbac8bd)),
            ),
            trailing: player.isHost
                ? const Text('HOST', style: TextStyle(color: Color(0xffd2f36b)))
                : Icon(
                    player.modeVote != null &&
                            player.headStartVoteSeconds != null &&
                            player.hidingTimeVote != null
                        ? Icons.check_circle
                        : Icons.hourglass_empty,
                    color:
                        player.modeVote != null &&
                            player.headStartVoteSeconds != null &&
                            player.hidingTimeVote != null
                        ? const Color(0xffd2f36b)
                        : const Color(0xffbac8bd),
                  ),
          ),
        if (isHost) ...[
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed:
                !_busy &&
                    lobby.players.length >= 2 &&
                    lobby.players.any(
                      (p) =>
                          p.modeVote != null &&
                          p.headStartVoteSeconds != null &&
                          p.hidingTimeVote != null,
                    )
                ? _startGame
                : null,
            icon: const Icon(Icons.play_arrow),
            label: const Text('Start game'),
          ),
          if (lobby.players.length < 2)
            const Text(
              'At least 2 players are needed to start.',
              style: TextStyle(color: Color(0xffbac8bd)),
            ),
          if (lobby.players.length >= 2 &&
              !lobby.players.any(
                (p) =>
                    p.modeVote != null &&
                    p.headStartVoteSeconds != null &&
                    p.hidingTimeVote != null,
              ))
            const Text(
              'Vote before starting',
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
    if (lobby.phase == GamePhase.finished) return _buildFinished(lobby, player);

    final headStart = lobby.phase == GamePhase.hiding;
    final totalSeconds = headStart
        ? (lobby.headStartSeconds ?? 20)
        : (mode == GameMode.unlimited
              ? 0
              : (lobby.hidingTimeMinutes ?? 1) * 60);
    final remaining = lobby.secondsRemaining ?? 0;
    final progress = totalSeconds == 0
        ? 0.0
        : (remaining / totalSeconds).clamp(0.0, 1.0);
    final countdown = lobby.secondsRemaining == null
        ? 'No time limit'
        : headStart
        ? '$remaining'
        : _formatTime(remaining);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            _modeName(mode).toUpperCase(),
            style: TextStyle(color: colors.secondary, letterSpacing: 2),
          ),
          const SizedBox(height: 28),
          Text(
            isChaser ? 'CHASER' : 'HIDER',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xfff5f2e8),
              fontSize: 48,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 32),
          Text(
            headStart ? 'Head start' : 'Time left',
            style: const TextStyle(
              color: Color(0xffd2f36b),
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: 230,
            height: 230,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (lobby.secondsRemaining != null)
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 10,
                      backgroundColor: const Color(0xff35443a),
                      color: const Color(0xffd2f36b),
                    ),
                  ),
                Text(
                  countdown,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xfff5f2e8),
                    fontSize: 42,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 16),
            Text(_error!, style: TextStyle(color: colors.error)),
          ],
        ],
      ),
    );
  }

  Widget _buildFinished(Lobby lobby, Player? player) {
    if (_waitingForHost) return _buildWaitingForHost();
    if (_finishedScreen == 0) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          _finishedAnimation.stop();
          setState(() => _finishedScreen = 1);
        },
        child: Center(
          child: AnimatedBuilder(
            animation: _finishedAnimation,
            builder: (context, child) {
              final value = Curves.easeInOut.transform(
                _finishedAnimation.value,
              );
              return Opacity(
                opacity: 0.35 + value * 0.65,
                child: Transform.scale(
                  scale: 0.86 + value * 0.14,
                  child: child,
                ),
              );
            },
            child: const Text(
              'Finished!',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xfff5f2e8),
                fontSize: 56,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      );
    }
    if (_finishedScreen == 1) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _finishedScreen = 2),
        child: const Center(
          child: Text(
            "Time's up, hiders win",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xfff5f2e8),
              fontSize: 34,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      );
    }

    final hostPresent = lobby.players.any((candidate) => candidate.isHost);
    final isHost = player?.isHost ?? false;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xff1c2a22),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xff526459)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!hostPresent) ...[
                const Text(
                  'The host has left this room.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xfff5f2e8), fontSize: 20),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: _goHome,
                  child: const Text('Go to home'),
                ),
              ] else ...[
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: _busy || !isHost ? null : _playAgain,
                        child: Text(isHost ? 'Play again' : 'Waiting for host'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _busy ? null : _returnToLobby,
                        child: const Text(
                          'Return to lobby',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Color(0xfff08080)),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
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
