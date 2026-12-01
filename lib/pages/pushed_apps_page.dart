import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/generated/app_localizations.dart';
import '../service.dart';
import '../state.dart';
import '../widgets/action_button.dart';

class PushedAppsPage extends StatefulWidget {
  const PushedAppsPage({super.key});

  @override
  State<PushedAppsPage> createState() => _PushedAppsPageState();
}

class _PushedAppsPageState extends State<PushedAppsPage> {
  List<Map<String, String>> _allApps = [];
  Set<String> _initialPackages = {};
  Set<String> _selectedPackages = {};

  bool _showAll = false;
  bool _isLoading = true;
  bool _isInputChanged = false;
  bool? _saveResult;
  int _loadRequest = 0;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    final appState = context.read<AppState>();
    final decoded = appState.pushedAppsJson.isNotEmpty ? safeDecode(appState.pushedAppsJson) : null;
    final savedPackages = decoded is List
        ? decoded.whereType<Map>().map((item) => item['pkg']?.toString() ?? '').where((pkg) => pkg.isNotEmpty).toSet()
        : <String>{};

    _initialPackages = savedPackages;
    _selectedPackages = Set<String>.from(savedPackages);
    await _loadApps();
  }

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

  bool _areSetsEqual(Set<String> a, Set<String> b) {
    return a.length == b.length && a.containsAll(b);
  }

  int get _selectedVisibleCount {
    var count = 0;
    for (final app in _allApps) {
      if (_selectedPackages.contains(app['packageName'] ?? '')) count++;
    }
    return count;
  }

  /// Tri-state of the select-all checkbox:
  /// true = all apps selected, false = none, null = partial selection
  bool? get _selectAllValue {
    if (_allApps.isEmpty) return false;
    final selected = _selectedVisibleCount;
    if (selected == 0) return false;
    if (selected == _allApps.length) return true;
    return null;
  }

  void _onToggleSelectAll() {
    setState(() {
      if (_selectAllValue == true) {
        _selectedPackages.clear();
      } else {
        _selectedPackages
          ..clear()
          ..addAll(_allApps.map((app) => app['packageName'] ?? ''));
      }
      _isInputChanged = !_areSetsEqual(_initialPackages, _selectedPackages);
      _saveResult = null;
    });
  }

  void _onToggleApp(String packageName, bool isSelected) {
    setState(() {
      if (isSelected) {
        _selectedPackages.add(packageName);
      } else {
        _selectedPackages.remove(packageName);
      }
      _isInputChanged = !_areSetsEqual(_initialPackages, _selectedPackages);
      _saveResult = null;
    });
  }

  Future<void> _saveApps() async {
    final packages = _selectedPackages.toList()..sort();
    await context.read<AppState>().updatePushedApps(
      packages.isEmpty ? '' : jsonEncode([
        for (final pkg in packages) {'pkg': pkg},
      ]),
    );

    if (!mounted) return;
    setState(() {
      _initialPackages = Set<String>.from(_selectedPackages);
      _isInputChanged = false;
      _saveResult = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    final sortedApps = List<Map<String, String>>.from(_allApps)
      ..sort((a, b) {
        final aPkg = a['packageName'] ?? '';
        final bPkg = b['packageName'] ?? '';
        final aSelected = _initialPackages.contains(aPkg);
        final bSelected = _initialPackages.contains(bPkg);

        if (aSelected != bSelected) return aSelected ? -1 : 1;
        return (a['name'] ?? '').toLowerCase().compareTo((b['name'] ?? '').toLowerCase());
      });

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.pushed_apps),
        centerTitle: true,
        elevation: 2,
      ),
      body: Column(
        children: [
          SwitchListTile(
            dense: true,
            contentPadding: const EdgeInsets.fromLTRB(20, 0, 16, 0),
            title: Text(l10n.pushed_showAll, style: const TextStyle(fontSize: 16)),
            value: _showAll,
            onChanged: _toggleShowAll,
          ),
          const Divider(height: 1),
          if (_isLoading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.pushed_total(_allApps.length),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    l10n.pushed_selected(_selectedVisibleCount),
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold, color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            CheckboxListTile(
              dense: true,
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: const EdgeInsets.fromLTRB(20, 0, 16, 0),
              tristate: true,
              value: _selectAllValue,
              onChanged: (_) => _onToggleSelectAll(),
              title: Text(
                l10n.pushed_selectAll,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: sortedApps.isEmpty
                ? Center(child: Text(l10n.pushed_notFound))
                : ListView.separated(
                  itemCount: sortedApps.length,
                  separatorBuilder: (context, index) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final app = sortedApps[index];
                    final pkg = app['packageName'] ?? '';
                    final name = app['name'] ?? pkg;
                    final isSelected = _selectedPackages.contains(pkg);

                    return SwitchListTile(
                      key: ValueKey(pkg),
                      dense: true,
                      title: Text(
                        name, style: const TextStyle(fontSize: 16),
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        pkg, style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurfaceVariant),
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                      ),
                      contentPadding: const EdgeInsets.fromLTRB(20, 0, 16, 0),
                      value: isSelected,
                      onChanged: (value) => _onToggleApp(pkg, value),
                    );
                  },
                ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: ActionButton(
          label: l10n.action_save,
          onPressed: _isInputChanged ? _saveApps : null,
          isSuccess: _saveResult,
        ),
      ),
    );
  }
}
