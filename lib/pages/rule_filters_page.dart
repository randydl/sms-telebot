import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/generated/app_localizations.dart';
import '../styles.dart';
import '../state.dart';
import '../service.dart';
import '../widgets/action_button.dart';

class RuleFiltersPage extends StatefulWidget {
  const RuleFiltersPage({super.key});

  @override
  State<RuleFiltersPage> createState() => _RuleFiltersPageState();
}

class _RuleFiltersPageState extends State<RuleFiltersPage> {
  Set<String> _types = {};
  bool _pushAll = false;
  Set<String> _pushInclude = {};
  Set<String> _pushExclude = {};

  List<Map<String, dynamic>> _allApps = [];
  bool _showAll = false;
  bool _isLoading = true;
  bool _pushExpanded = false;
  int _loadRequest = 0;

  bool _isInputChanged = false;
  bool? _saveResult;

  @override
  void initState() {
    super.initState();
    final appState = context.read<AppState>();
    _applyConfig(appState.filterConfig);
    if (appState.forwardPushes) _loadApps();
  }

  void _applyConfig(Map<String, dynamic> config) {
    _types = Set<String>.from(config['types'] ?? const []);
    _pushAll = config['pushAll'] == true;
    _pushInclude = Set<String>.from(config['pushInclude'] ?? const []);
    _pushExclude = Set<String>.from(config['pushExclude'] ?? const []);
  }

  Map<String, dynamic> _currentConfig() => {
        'types': _types.toList(),
        'pushAll': _pushAll,
        'pushInclude': _pushInclude.toList(),
        'pushExclude': _pushExclude.toList(),
      };

  Future<void> _loadApps() async {
    final request = ++_loadRequest;
    final showAll = _showAll;
    if (!_isLoading) setState(() => _isLoading = true);

    final apps = await getInstalledAppsNative(all: showAll);
    if (!mounted || request != _loadRequest) return;

    setState(() {
      _allApps = apps;
      _isLoading = false;
    });
  }

  void _toggleShowAll(bool value) {
    setState(() => _showAll = value);
    _loadApps();
  }

  void _markInputChanged() {
    _isInputChanged = true;
    _saveResult = null;
  }

  // ================================================================================
  // Selection state
  // ================================================================================

  bool _isAppSelected(String pkg) =>
      _pushAll ? !_pushExclude.contains(pkg) : _pushInclude.contains(pkg);

  int get _selectedAppCount {
    var count = 0;
    for (final app in _allApps) {
      if (_isAppSelected(app['packageName'] ?? '')) count++;
    }
    return count;
  }

  /// Tri-state of the push parent checkbox:
  /// true = all apps, false = none, null = partial selection
  bool? get _pushParentValue {
    // No app list yet (loading or failed): reflect the stored state
    if (_allApps.isEmpty) return _pushAll;
    if (_selectedAppCount == 0) return false;
    if (_selectedAppCount == _allApps.length) return true;
    return null;
  }

  void _toggleType(String type) {
    setState(() {
      if (!_types.remove(type)) _types.add(type);
    });
    _markInputChanged();
  }

  void _togglePushParent() {
    setState(() {
      _pushInclude.clear();
      _pushExclude.clear();
      // all -> none; none/partial -> all (new apps are auto-included)
      _pushAll = _pushParentValue != true;
    });
    _markInputChanged();
  }

  void _toggleApp(String pkg) {
    setState(() {
      if (_pushAll) {
        if (!_pushExclude.remove(pkg)) _pushExclude.add(pkg);
      } else {
        if (!_pushInclude.remove(pkg)) _pushInclude.add(pkg);
      }
    });
    _markInputChanged();
  }

  Future<void> _saveFilters() async {
    final appState = context.read<AppState>();
    FocusManager.instance.primaryFocus?.unfocus();
    await appState.updateFilters(_currentConfig());
    if (!mounted) return;
    setState(() {
      _isInputChanged = false;
      _saveResult = true;
    });
  }

  // ================================================================================
  // UI
  // ================================================================================

  CheckboxListTile _typeTile(String type, String label, IconData icon) {
    return CheckboxListTile(
      contentPadding: const EdgeInsetsDirectional.only(start: 4),
      dense: true,
      controlAffinity: ListTileControlAffinity.leading,
      value: _types.contains(type),
      onChanged: (_) => _toggleType(type),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 22, color: CustomColor.messageType(type), applyTextScaling: true),
          const SizedBox(width: 10),
          Flexible(child: Text(label, style: const TextStyle(fontSize: 16))),
        ],
      ),
    );
  }

  CheckboxListTile _appTile(Map<String, dynamic> app, ColorScheme scheme) {
    final pkg = app['packageName'] ?? '';
    final name = app['name'] ?? pkg;
    final icon = app['icon'];
    return CheckboxListTile(
      key: ValueKey(pkg),
      dense: true,
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: const EdgeInsetsDirectional.only(start: 28, end: 8),
      value: _isAppSelected(pkg),
      onChanged: (_) => _toggleApp(pkg),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon is Uint8List)
            Image.memory(icon, width: 22, height: 22, gaplessPlayback: true)
          else
            Icon(
              Icons.android_outlined,
              size: 22,
              color: scheme.onSurfaceVariant,
              applyTextScaling: true,
            ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              name,
              style: const TextStyle(fontSize: 15),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      subtitle: Text(
        pkg,
        style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final appState = context.watch<AppState>();

    // Only show event types that are enabled in the settings
    final showSms = appState.forwardSms;
    final showCall = appState.forwardCalls;
    final showPush = appState.forwardPushes;
    final showAny = showSms || showCall || showPush;

    final sortedApps = List<Map<String, dynamic>>.from(_allApps)
        ..sort((a, b) =>
            (a['name'] ?? '').toLowerCase().compareTo((b['name'] ?? '').toLowerCase()));

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        children: [
          if (showSms) _typeTile('sms', l10n.filters_sms, Icons.sms_outlined),
          if (showCall) _typeTile('call', l10n.filters_call, Icons.call_outlined),
          if (showPush) ...[
            const Divider(height: 1),
            CheckboxListTile(
              contentPadding: const EdgeInsetsDirectional.only(start: 4),
              dense: true,
              controlAffinity: ListTileControlAffinity.leading,
              tristate: true,
              value: _pushParentValue,
              onChanged: (_) => _togglePushParent(),
              title: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.notifications_active_outlined,
                    size: 22,
                    color: CustomColor.messageType('push'),
                    applyTextScaling: true,
                  ),
                  const SizedBox(width: 10),
                  Flexible(child: Text(l10n.filters_push, style: const TextStyle(fontSize: 16))),
                ],
              ),
              subtitle: _allApps.isEmpty
                  ? null
                  : Text(
                      l10n.filters_pushCount(_selectedAppCount, _allApps.length),
                      style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurfaceVariant),
                    ),
              secondary: IconButton(
                icon: Icon(
                  _pushExpanded ? Icons.expand_less : Icons.expand_more,
                  applyTextScaling: true,
                ),
                tooltip: l10n.filters_push,
                onPressed: () => setState(() => _pushExpanded = !_pushExpanded),
              ),
            ),
            if (_pushExpanded)
              SwitchListTile(
                contentPadding: const EdgeInsetsDirectional.only(start: 28, end: 8),
                dense: true,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(l10n.filters_showAll, style: const TextStyle(fontSize: 15)),
                value: _showAll,
                onChanged: _toggleShowAll,
              ),
            if (_pushExpanded && _isLoading)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
            if (_pushExpanded && !_isLoading)
              for (var i = 0; i < sortedApps.length; i++) ...[
                if (i > 0) const Divider(height: 1),
                _appTile(sortedApps[i], theme.colorScheme),
              ],
          ],
          if (!showAny)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 40),
              child: Center(
                child: Text(
                  l10n.filters_emptyEvents,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
            ),
        ],
      ),

      bottomNavigationBar: ActionButton(
        label: l10n.action_save,
        onPressed: _isInputChanged ? _saveFilters : null,
        isSuccess: _saveResult,
      ),
    );
  }
}
