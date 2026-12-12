import 'dart:convert';
import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// ToneShift dashboard.
/// All persistent data (API key, presets, usage log) lives in the native
/// SecureStore via this MethodChannel, so the native PROCESS_TEXT activity
/// and the AccessibilityService can read it without waking Flutter.
const MethodChannel _channel = MethodChannel('com.toneshift/native');

// ToneShift Blue + White palette.
const Color _blue = Color(0xFF2563EB);
const Color _deepBlue = Color(0xFF1D4ED8);
const Color _sky = Color(0xFF38BDF8);
const Color _tint = Color(0xFFEFF6FF);
const Color _surface = Color(0xFFF8FAFC);
const Color _ink = Color(0xFF0F172A);
const Color _muted = Color(0xFF64748B);
const Color _border = Color(0xFFE2E8F0);
const Color _blueBorder = Color(0xFFBFDBFE);
const Color _darkBg = Color(0xFF0B1220);
const Color _darkCard = Color(0xFF131E33);
const Color _darkBorder = Color(0xFF1E3A5F);
const Color _darkMuted = Color(0xFF94A3B8);

void main() {
  runApp(const ToneShiftApp());
}

class ToneShiftApp extends StatefulWidget {
  const ToneShiftApp({super.key});

  @override
  State<ToneShiftApp> createState() => _ToneShiftAppState();
}

class _ToneShiftAppState extends State<ToneShiftApp> {
  ThemeMode _themeMode = ThemeMode.light;

  @override
  void initState() {
    super.initState();
    _loadThemeMode();
  }

  Future<void> _loadThemeMode() async {
    try {
      final mode = await _channel.invokeMethod<String>('getThemeMode');
      if (!mounted) return;
      setState(() => _themeMode = _themeModeFromName(mode));
    } catch (_) {
      // Keep the light default when the native side cannot answer.
    }
  }

  void _setThemeMode(ThemeMode mode) async {
    setState(() => _themeMode = mode);
    try {
      await _channel
          .invokeMethod('setThemeMode', {'mode': _themeModeName(mode)});
    } catch (_) {
      // The choice still applies for this session if persisting fails.
    }
  }

  static ThemeMode _themeModeFromName(String? name) {
    switch (name) {
      case 'dark':
        return ThemeMode.dark;
      case 'system':
        return ThemeMode.system;
      default:
        return ThemeMode.light;
    }
  }

  static String _themeModeName(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
      case ThemeMode.light:
        return 'light';
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ToneShift',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _blue,
          brightness: Brightness.light,
        ).copyWith(
          primary: _blue,
          onPrimary: Colors.white,
          secondary: _sky,
          surface: Colors.white,
          onSurface: _ink,
          primaryContainer: _tint,
          onPrimaryContainer: _deepBlue,
          outline: _blueBorder,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: _surface,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: _ink,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          shape: Border(bottom: BorderSide(color: _border)),
          titleTextStyle: TextStyle(
            color: _ink,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: _border),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: _blue,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: _deepBlue,
            side: const BorderSide(color: _blueBorder),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: _deepBlue,
            textStyle: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          labelStyle: const TextStyle(color: _muted),
          hintStyle: const TextStyle(color: _muted),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _blue, width: 1.5),
          ),
        ),
        chipTheme: ChipThemeData(
          backgroundColor: _tint,
          labelStyle: const TextStyle(color: _deepBlue),
          side: const BorderSide(color: _blueBorder),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        dividerTheme: const DividerThemeData(color: _border, thickness: 1),
        listTileTheme: const ListTileThemeData(
          iconColor: _muted,
          textColor: _ink,
          titleTextStyle: TextStyle(
            color: _ink,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
          subtitleTextStyle: TextStyle(
            color: _muted,
            fontSize: 13,
            height: 1.4,
          ),
        ),
        dialogTheme: DialogThemeData(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          titleTextStyle: const TextStyle(
            color: _ink,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: _ink,
          contentTextStyle: const TextStyle(color: Colors.white),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        progressIndicatorTheme:
            const ProgressIndicatorThemeData(color: _blue),
        textTheme: const TextTheme(
          titleLarge: TextStyle(
            color: _ink,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
          titleMedium: TextStyle(
            color: _ink,
            fontSize: 17,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
          bodyMedium: TextStyle(color: _ink, fontSize: 14, height: 1.45),
          bodySmall: TextStyle(color: _muted, fontSize: 13, height: 1.4),
          labelLarge: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _blue,
          brightness: Brightness.dark,
        ).copyWith(
          primary: _sky,
          onPrimary: _darkBg,
          secondary: _sky,
          surface: _darkCard,
          onSurface: Colors.white,
          primaryContainer: _darkBorder,
          onPrimaryContainer: Colors.white,
          outline: _darkBorder,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: _darkBg,
        appBarTheme: const AppBarTheme(
          backgroundColor: _darkBg,
          foregroundColor: Colors.white,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          shape: Border(bottom: BorderSide(color: _darkBorder)),
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
        cardTheme: CardThemeData(
          color: _darkCard,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: _darkBorder),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: _blue,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: _sky,
            side: const BorderSide(color: _darkBorder),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: _sky,
            textStyle: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: _darkBg,
          labelStyle: const TextStyle(color: _darkMuted),
          hintStyle: const TextStyle(color: _darkMuted),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _darkBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _darkBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _sky, width: 1.5),
          ),
        ),
        listTileTheme: const ListTileThemeData(
          iconColor: _darkMuted,
          textColor: Colors.white,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
          subtitleTextStyle: TextStyle(
            color: _darkMuted,
            fontSize: 13,
            height: 1.4,
          ),
        ),
        progressIndicatorTheme:
            const ProgressIndicatorThemeData(color: _sky),
        textTheme: const TextTheme(
          titleLarge: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
          titleMedium: TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
          bodyMedium:
              TextStyle(color: Colors.white, fontSize: 14, height: 1.45),
          bodySmall:
              TextStyle(color: _darkMuted, fontSize: 13, height: 1.4),
          labelLarge: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      themeMode: _themeMode,
      home: HomeScreen(
        themeMode: _themeMode,
        onThemeModeChanged: _setThemeMode,
      ),
    );
  }
}

class Preset {
  Preset({required this.id, required this.label, required this.instruction});

  String id;
  String label;
  String instruction;

  factory Preset.fromJson(Map<String, dynamic> json) => Preset(
        id: json['id'] as String? ?? '',
        label: json['label'] as String? ?? '',
        instruction: json['instruction'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'instruction': instruction,
      };
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  bool _hasKey = false;
  String? _maskedKey;
  bool _accessibilityOn = false;
  List<Preset> _presets = [];
  List<dynamic> _usageLog = [];
  bool _loading = true;

  final TextEditingController _keyController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _keyController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    try {
      final hasKey = await _channel.invokeMethod<bool>('hasApiKey') ?? false;
      final masked = await _channel.invokeMethod<String>('getMaskedApiKey');
      final acc =
          await _channel.invokeMethod<bool>('isAccessibilityEnabled') ?? false;
      final presetsJson = await _channel.invokeMethod<String>('getPresets');
      final logJson = await _channel.invokeMethod<String>('getUsageLog');

      List<Preset> presets = [];
      if (presetsJson != null && presetsJson.isNotEmpty) {
        final decoded = jsonDecode(presetsJson) as List<dynamic>;
        presets = decoded
            .map((e) => Preset.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      List<dynamic> log = [];
      if (logJson != null && logJson.isNotEmpty) {
        log = jsonDecode(logJson) as List<dynamic>;
      }
      if (!mounted) return;
      setState(() {
        _hasKey = hasKey;
        _maskedKey = masked;
        _accessibilityOn = acc;
        _presets = presets;
        _usageLog = log;
        _loading = false;
      });
    } on PlatformException catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      _showSnack('Native error: ${e.message}');
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _saveKey() async {
    final key = _keyController.text.trim();
    if (key.isEmpty) {
      _showSnack('Paste your Gemini API key first.');
      return;
    }
    try {
      await _channel.invokeMethod('saveApiKey', {'key': key});
      _keyController.clear();
      _showSnack('API key saved securely on this device.');
      await _refresh();
    } on PlatformException catch (e) {
      _showSnack(e.message ?? 'Could not save API key.');
    }
  }

  Future<void> _clearKey() async {
    try {
      await _channel.invokeMethod('clearApiKey');
      await _refresh();
    } on PlatformException catch (e) {
      _showSnack(e.message ?? 'Could not remove API key.');
    }
  }

  Future<void> _requestEnableFloatingPill() async {
    final proceed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Enable ToneShift Floating Pill'),
        content: const Text(
          'ToneShift uses Android\'s Accessibility Service only to detect when a text box is focused, show the floating rewrite pill, read that field when you tap a tone, and replace it with the rewrite.\n\n'
          'It never logs keystrokes, reads text in the background, or reads fields marked as passwords or detected as OTP/PIN entry. Text is sent only to Google Gemini when you tap a button.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Continue to Settings'),
          ),
        ],
      ),
    );
    if (proceed == true) {
      await _channel.invokeMethod('openAccessibilitySettings');
    }
  }

  Future<void> _testKey() async {
    final typed = _keyController.text.trim();
    _showSnack('Testing key...');
    try {
      final msg = await _channel.invokeMethod<String>('testApiKey', {
        'key': typed.isEmpty ? null : typed,
      });
      _showSnack(msg ?? 'Key works.');
    } on PlatformException catch (e) {
      _showSnack(e.message ?? 'Test failed.');
    }
  }

  Future<void> _savePresets() async {
    final json = jsonEncode(_presets.map((p) => p.toJson()).toList());
    try {
      await _channel.invokeMethod('savePresets', {'json': json});
      _showSnack('Presets saved. The pill and popup menu will use them now.');
    } on PlatformException catch (e) {
      _showSnack(e.message ?? 'Could not save presets.');
    }
  }

  Future<void> _editPreset(int index) async {
    final preset = _presets[index];
    final labelController = TextEditingController(text: preset.label);
    final instructionController =
        TextEditingController(text: preset.instruction);
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit preset'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: labelController,
                decoration: const InputDecoration(labelText: 'Button label'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: instructionController,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Instruction for Gemini',
                  alignLabelWithHint: true,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (saved == true) {
      setState(() {
        _presets[index].label = labelController.text.trim();
        _presets[index].instruction = instructionController.text.trim();
      });
      await _savePresets();
    }
  }

  Future<void> _addPreset() async {
    final labelController = TextEditingController();
    final instructionController = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New preset'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: labelController,
                decoration:
                    const InputDecoration(labelText: 'Button label, e.g. Hinglish'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: instructionController,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Instruction, e.g. Rewrite in casual Hinglish',
                  alignLabelWithHint: true,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (saved == true && labelController.text.trim().isNotEmpty) {
      final id = labelController.text
          .trim()
          .toUpperCase()
          .replaceAll(RegExp(r'[^A-Z0-9]+'), '_');
      setState(() {
        _presets.add(Preset(
          id: id,
          label: labelController.text.trim(),
          instruction: instructionController.text.trim(),
        ));
      });
      await _savePresets();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final topInset = MediaQuery.of(context).padding.top;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: const Border(
          bottom: BorderSide(color: Colors.transparent),
        ),
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              decoration: BoxDecoration(
                color: (isDark ? _darkBg : Colors.white)
                    .withValues(alpha: 0.72),
                border: Border(
                  bottom: BorderSide(
                    color: isDark ? _darkBorder : _border,
                  ),
                ),
              ),
            ),
          ),
        ),
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                'assets/logo.png',
                width: 36,
                height: 36,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            const Text('ToneShift'),
          ],
        ),
      ),
      body: RefreshIndicator(
        color: _blue,
        edgeOffset: topInset + kToolbarHeight,
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            16,
            topInset + kToolbarHeight + 16,
            16,
            24,
          ),
          children: [
            _statusCard(),
            const SizedBox(height: 16),
            _appearanceCard(),
            const SizedBox(height: 16),
            _apiKeyCard(),
            const SizedBox(height: 16),
            _presetsCard(),
            const SizedBox(height: 16),
            _howToCard(),
            const SizedBox(height: 16),
            _usageCard(),
          ],
        ),
      ),
    );
  }

  Widget _statusCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Setup status',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            _statusRow('Gemini API key', _hasKey),
            _statusRow('Floating pill (Accessibility Service)', _accessibilityOn),
            const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.check_circle, color: Colors.green),
              title: Text('Text selection menu'),
              subtitle: Text(
                  'Always on once installed. Highlight text in any app and look for ToneShift in the popup.'),
            ),
            if (!_accessibilityOn)
              FilledButton.icon(
                onPressed: _requestEnableFloatingPill,
                icon: const Icon(Icons.accessibility_new),
                label: const Text('Enable floating pill'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _statusRow(String label, bool ok) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        ok ? Icons.check_circle : Icons.error_outline,
        color: ok ? Colors.green : Colors.orange,
      ),
      title: Text(label),
      subtitle: Text(ok ? 'Ready' : 'Not set up yet'),
    );
  }

  Widget _appearanceCard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Appearance',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              'Choose how ToneShift looks on this device.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<ThemeMode>(
                showSelectedIcon: false,
                style: SegmentedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  foregroundColor: isDark ? _darkMuted : _muted,
                  selectedBackgroundColor: isDark ? _darkBorder : _tint,
                  selectedForegroundColor:
                      isDark ? Colors.white : _deepBlue,
                  side: BorderSide(
                    color: isDark ? _darkBorder : _blueBorder,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: const TextStyle(fontWeight: FontWeight.w600),
                ),
                segments: const [
                  ButtonSegment<ThemeMode>(
                    value: ThemeMode.light,
                    icon: Icon(Icons.light_mode),
                    label: Text('Light'),
                  ),
                  ButtonSegment<ThemeMode>(
                    value: ThemeMode.dark,
                    icon: Icon(Icons.dark_mode),
                    label: Text('Dark'),
                  ),
                  ButtonSegment<ThemeMode>(
                    value: ThemeMode.system,
                    icon: Icon(Icons.phone_android),
                    label: Text('System'),
                  ),
                ],
                selected: {widget.themeMode},
                onSelectionChanged: (selection) {
                  widget.onThemeModeChanged(selection.first);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _apiKeyCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Your Gemini API key',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              _hasKey
                  ? 'Saved key: ${_maskedKey ?? ''}. It is stored encrypted on this device only, and sent only to Google Gemini.'
                  : 'Free key: open Google AI Studio, create an API key, paste it here. It never leaves this device except to call Gemini.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _keyController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Paste Gemini API key',
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                FilledButton(onPressed: _saveKey, child: const Text('Save key')),
                OutlinedButton(
                    onPressed: _testKey, child: const Text('Test connection')),
                if (_hasKey)
                  TextButton(
                    onPressed: _clearKey,
                    child: const Text('Remove key'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _presetsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Tone presets',
                    style: Theme.of(context).textTheme.titleMedium),
                TextButton(
                  onPressed: () async {
                    try {
                      await _channel.invokeMethod('resetPresets');
                      await _refresh();
                    } on PlatformException catch (e) {
                      _showSnack(e.message ?? 'Could not reset presets.');
                    }
                  },
                  child: const Text('Reset'),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'These buttons appear in the popup menu and on the floating pill. Tap one to change what it tells Gemini.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            ..._presets.asMap().entries.map(
                  (entry) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(entry.value.label),
                    subtitle: Text(
                      entry.value.instruction,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing:
                        const Icon(Icons.edit_outlined, color: _blue),
                    onTap: () => _editPreset(entry.key),
                  ),
                ),
            OutlinedButton.icon(
              onPressed: _addPreset,
              icon: const Icon(Icons.add),
              label: const Text('Add your own preset'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _howToCard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDark ? Colors.white : _ink;
    final bodyColor = isDark ? _darkMuted : _muted;
    return Card(
      color: isDark ? const Color(0xFF12233F) : _tint,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('How to use it, with Gboard untouched',
                style: TextStyle(
                    color: titleColor,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2)),
            const SizedBox(height: 12),
            Text(
                '1. Popup menu: type normally in WhatsApp, Gmail, LinkedIn, anywhere. Highlight the text, tap ToneShift in the popup menu, pick Shorten or Formal. The highlighted text is replaced in place.',
                style: TextStyle(color: bodyColor, fontSize: 13, height: 1.45)),
            const SizedBox(height: 8),
            Text(
                '2. Floating pill: with the pill enabled, tap it while a text field is focused, pick a tone, and the whole field is rewritten. Tap Undo to get your original back. Drag the pill to move it.',
                style: TextStyle(color: bodyColor, fontSize: 13, height: 1.45)),
            const SizedBox(height: 8),
            Text(
                '3. Custom instruction trick: end any draft with // and your instruction.\nExample: "cant come today sick // formal excuse to professor"\nExample: "kal meeting hai bhai bhoolna mat // make it polite and professional"',
                style: TextStyle(color: bodyColor, fontSize: 13, height: 1.45)),
          ],
        ),
      ),
    );
  }

  Widget _usageCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Recent rewrites (${_usageLog.length})',
                    style: Theme.of(context).textTheme.titleMedium),
                if (_usageLog.isNotEmpty)
                  TextButton(
                    onPressed: () async {
                      await _channel.invokeMethod('clearUsageLog');
                      _refresh();
                    },
                    child: const Text('Clear'),
                  ),
              ],
            ),
            if (_usageLog.isEmpty)
              Text(
                'Nothing yet. Your rewrites will show here, mode and size only, never the text itself.',
                style: Theme.of(context).textTheme.bodySmall,
              )
            else
              ..._usageLog.take(20).map((e) {
                final map = e as Map<dynamic, dynamic>;
                final ts = DateTime.fromMillisecondsSinceEpoch(
                    (map['ts'] as num?)?.toInt() ?? 0);
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  leading: Icon(
                    map['success'] == true
                        ? Icons.check_circle_outline
                        : Icons.error_outline,
                    size: 20,
                    color:
                        map['success'] == true ? Colors.green : Colors.orange,
                  ),
                  title: Text('${map['mode']} , ${map['inputChars']} to ${map['outputChars']} chars'),
                  subtitle: Text(ts.toString()),
                );
              }),
          ],
        ),
      ),
    );
  }
}
