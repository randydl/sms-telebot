import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../extensions/build_context_x.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../constants.dart';
import '../../styles.dart';
import '../../state.dart';
import '../../service.dart';
import '../../widgets/action_button.dart';

class GotifyServerConnection extends StatefulWidget {
  const GotifyServerConnection({super.key});

  @override
  State<GotifyServerConnection> createState() => _GotifyServerConnectionState();
}

class _GotifyServerConnectionState extends State<GotifyServerConnection> {
  late TextEditingController _tokenController;
  late TextEditingController _serverUrlController;

  bool _isTesting = false;
  bool _isInputChanged = false;
  bool? _testResult;
  bool? _saveResult;
  bool _isTokenVisible = false;
  int _priority = 5;

  @override
  void initState() {
    super.initState();
    final config = context.read<AppState>().config;
    _tokenController = TextEditingController(text: config['token']?.toString() ?? '');
    _serverUrlController = TextEditingController(text: config['serverUrl']?.toString() ?? '');
    _priority = config['priority'] ?? 5;
  }

  @override
  void dispose() {
    _tokenController.dispose();
    _serverUrlController.dispose();
    super.dispose();
  }

  bool get _isValidUrl {
    final serverUrl = _serverUrlController.text.trim();
    return serverUrl.isNotEmpty &&
      Uri.tryParse(serverUrl) != null &&
      (serverUrl.startsWith('http://') || serverUrl.startsWith('https://'));
  }

  Map<String, dynamic> _buildConfig() {
    String serverUrl = _serverUrlController.text.trim();
    if (serverUrl.endsWith('/')) serverUrl = serverUrl.substring(0, serverUrl.length - 1);

    return {
      'serverUrl': serverUrl,
      if (_priority != 5) 'priority': _priority,
    };
  }

  String _buildSecret() => _tokenController.text.trim();

  Future<void> _testConnection(AppLocalizations l10n) async {
    FocusManager.instance.primaryFocus?.unfocus();

    setState(() {
      _isTesting = true;
      _testResult = null;
    });

    if (!_isValidUrl || _tokenController.text.trim().isEmpty) {
      setState(() {
        _isTesting = false;
        _testResult = false;
      });
      context.showErrorSnack(getLocalizedError(l10n, 'invalid_params'));
      return;
    }

    final appState = context.read<AppState>();

    try {
      final result = await sendToProviderNative(
        provider: ProviderId.gotify,
        config: _buildConfig(),
        secret: _buildSecret(),
        body: l10n.msg_hello,
        deviceLabel: appState.deviceLabel,
      );

      if (!mounted) return;
      if (result.isSuccess) {
        setState(() => _testResult = true);
      } else {
        setState(() => _testResult = false);
        context.showErrorSnack(getLocalizedError(l10n, result.code, ProviderId.gotify));
      }
    } catch (_) {
      if (mounted) {
        setState(() => _testResult = false);
        context.showErrorSnack(getLocalizedError(l10n, 'unexpected_error'));
      }
    } finally {
      if (mounted) setState(() => _isTesting = false);
    }
  }

  Future<void> _saveConnection(AppLocalizations l10n) async {
    FocusManager.instance.primaryFocus?.unfocus();

    if (!_isValidUrl || _tokenController.text.trim().isEmpty) {
      setState(() => _saveResult = false);
      context.showErrorSnack(getLocalizedError(l10n, 'invalid_params'));
      return;
    }

    final appState = context.read<AppState>();

    try {
      final result = await appState.updateRuleConfig(_buildConfig(), _buildSecret());
      if (!mounted) return;

      if (result.isSuccess) {
        setState(() {
          _saveResult = true;
          _isInputChanged = false;
        });
      } else {
        setState(() => _saveResult = false);
        context.showErrorSnack(getLocalizedError(l10n, result.code));
      }
    } catch (_) {
      if (mounted) {
        setState(() => _saveResult = false);
        context.showErrorSnack(getLocalizedError(l10n, 'unexpected_error'));
      }
    }
  }

  void _onChanged([String _ = '']) {
    setState(() {
      _testResult = null;
      _saveResult = null;
      _isInputChanged = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final priorityOptions = List<int>.generate(11, (index) => index);

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        children: [
          TextField(
            controller: _serverUrlController,
            keyboardType: TextInputType.url,
            decoration: CustomStyle.compactInput(
              labelText: l10n.gotify_server,
              floatingLabelBehavior: FloatingLabelBehavior.always,
            ),
            onChanged: _onChanged,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _tokenController,
            obscureText: !_isTokenVisible,
            decoration: CustomStyle.compactInput(
              labelText: l10n.gotify_token,
              helperText: l10n.gotify_tokenInfo,
              floatingLabelBehavior: FloatingLabelBehavior.always,
              suffixIcon: IconButton(
                icon: Icon(
                  _isTokenVisible ? Icons.visibility : Icons.visibility_off,
                  applyTextScaling: true,
                ),
                onPressed: () => setState(() => _isTokenVisible = !_isTokenVisible),
              ),
            ),
            onChanged: _onChanged,
          ),
          const SizedBox(height: 16),
          DropdownMenu<int>(
            initialSelection: _priority,
            expandedInsets: EdgeInsets.zero,
            label: Text(l10n.gotify_priority),
            inputDecorationTheme: CustomStyle.compactDropdown,
            dropdownMenuEntries: priorityOptions
              .map((value) => DropdownMenuEntry<int>(
                value: value,
                label: '$value',
                style: CustomStyle.compactDropdownItem,
              ))
              .toList(growable: false),
            onSelected: (value) {
              if (value == null || value == _priority) return;
              setState(() => _priority = value);
              _onChanged();
            },
          ),
        ],
      ),
      bottomNavigationBar: Row(
        children: [
          Expanded(
            child: ActionButton(
              label: l10n.action_test,
              onPressed: _isTesting || !_isValidUrl || _tokenController.text.trim().isEmpty
                ? null
                : () => _testConnection(l10n),
              isSuccess: _testResult,
              isInProgress: _isTesting,
              layout: 'half-1',
            ),
          ),
          Expanded(
            child: ActionButton(
              label: l10n.action_save,
              onPressed: !_isInputChanged || !_isValidUrl || _tokenController.text.trim().isEmpty
                ? null
                : () => _saveConnection(l10n),
              isSuccess: _saveResult,
              layout: 'half-2',
            ),
          ),
        ],
      ),
    );
  }
}
