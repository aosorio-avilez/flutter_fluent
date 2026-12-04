import 'dart:async';

import 'package:fluent_environment_api/fluent_environment_api.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// A widget that displays the details of the current environment, including
/// environment switching, runtime feature flag toggles, custom QA actions,
/// search filtering, and live configuration value overrides.
class EnvironmentInspector extends StatefulWidget {
  /// Creates an [EnvironmentInspector].
  const new({
    required this.environmentApi,
    this.configValuesLabel = 'Configuration Values',
    this.noValuesLabel = 'No configuration values defined.',
    super.key,
  });

  /// The environment API to use.
  final EnvironmentApi environmentApi;

  /// The label for the configuration values section.
  final String configValuesLabel;

  /// The message to display when no configuration values are defined.
  final String noValuesLabel;

  @override
  State<EnvironmentInspector> createState() => _EnvironmentInspectorState();
}

class _EnvironmentInspectorState extends State<EnvironmentInspector> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _showEditValueDialog(
    BuildContext context,
    String key,
    String currentValue,
  ) async {
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) =>
          _OverrideValueDialog(configKey: key, initialValue: currentValue),
    );

    if (result != null) {
      unawaited(HapticFeedback.lightImpact());
      widget.environmentApi.setValueOverride(key, result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SafeArea(
      child: ValueListenableBuilder<Environment>(
        valueListenable: widget.environmentApi.environmentNotifier,
        builder: (context, environment, _) {
          final sensitiveKeys = environment.sensitiveKeys
              .map((e) => e.toLowerCase())
              .toSet();
          final availableEnvironments =
              widget.environmentApi.availableEnvironments;
          final registeredActions = widget.environmentApi.registeredActions;
          final featureOverrides = widget.environmentApi.featureOverrides;
          final valueOverrides = widget.environmentApi.valueOverrides;
          final effectiveValues = widget.environmentApi.effectiveValues;

          final query = _searchQuery.trim().toLowerCase();
          final allFeatureKeys = <String>{
            ...environment.features.keys,
            ...featureOverrides.keys,
          };
          final featureKeys = allFeatureKeys
              .where((k) => query.isEmpty || k.toLowerCase().contains(query))
              .toList();
          final valueEntries = effectiveValues.entries
              .where(
                (e) =>
                    query.isEmpty ||
                    e.key.toLowerCase().contains(query) ||
                    e.value.toLowerCase().contains(query),
              )
              .toList();
          final hasOverrides =
              featureOverrides.isNotEmpty || valueOverrides.isNotEmpty;
          final maxHeight = MediaQuery.sizeOf(context).height * 0.85;

          return Container(
            constraints: BoxConstraints(maxHeight: maxHeight),
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Semantics(
                        label: 'Environment color indicator',
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: environment.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          environment.name,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          environment.type.name.toUpperCase(),
                          style: TextStyle(
                            fontSize: 10,
                            color: colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close),
                        tooltip: 'Close',
                      ),
                    ],
                  ),
                  if (hasOverrides) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton.icon(
                        onPressed: () {
                          unawaited(HapticFeedback.lightImpact());
                          widget.environmentApi.clearOverrides();
                        },
                        icon: const Icon(Icons.restore, size: 18),
                        label: const Text('Reset Overrides'),
                      ),
                    ),
                  ],
                  const Divider(height: 24),
                  if (allFeatureKeys.isNotEmpty ||
                      effectiveValues.isNotEmpty) ...[
                    TextField(
                      controller: _searchController,
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },
                      decoration: InputDecoration(
                        hintText: 'Search features or values...',
                        prefixIcon: const Icon(Icons.search, size: 20),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                tooltip: 'Clear search',
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {
                                    _searchQuery = '';
                                  });
                                },
                              )
                            : null,
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (availableEnvironments.length > 1) ...[
                    Text(
                      'Available Environments',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 40,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: availableEnvironments.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final env = availableEnvironments[index];
                          final isSelected = env == environment;

                          return ChoiceChip(
                            avatar: Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: env.color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            label: Text(env.name),
                            tooltip: 'Switch to ${env.name}',
                            selected: isSelected,
                            onSelected: (selected) {
                              if (selected) {
                                unawaited(HapticFeedback.lightImpact());
                                widget.environmentApi.updateEnvironment(env);
                              }
                            },
                          );
                        },
                      ),
                    ),
                    const Divider(height: 24),
                  ],
                  if (featureKeys.isNotEmpty) ...[
                    Text(
                      'Features',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: featureKeys.length,
                      itemBuilder: (context, index) {
                        final key = featureKeys[index];
                        final isEnabled = widget.environmentApi
                            .isFeatureEnabled(key);
                        final isOverridden = featureOverrides.containsKey(key);

                        return SwitchListTile(
                          title: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  key,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              if (isOverridden) ...[
                                const SizedBox(width: 8),
                                _OverrideBadge(colorScheme: colorScheme),
                              ],
                            ],
                          ),
                          value: isEnabled,
                          onChanged: (value) {
                            unawaited(HapticFeedback.lightImpact());
                            widget.environmentApi.setFeatureFlag(
                              key,
                              value: value,
                            );
                          },
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                        );
                      },
                    ),
                    const Divider(height: 24),
                  ],
                  if (registeredActions.isNotEmpty) ...[
                    Text(
                      'Actions',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                            mainAxisExtent: 48,
                          ),
                      itemCount: registeredActions.length,
                      itemBuilder: (context, index) {
                        final action = registeredActions[index];

                        return OutlinedButton.icon(
                          onPressed: () {
                            unawaited(HapticFeedback.lightImpact());
                            action.onTap(context);
                          },
                          icon: Icon(action.icon ?? Icons.play_arrow, size: 18),
                          label: Text(
                            action.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          style: OutlinedButton.styleFrom(
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 24),
                  ],
                  Text(
                    widget.configValuesLabel,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (valueEntries.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: Text(widget.noValuesLabel)),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: valueEntries.length,
                      separatorBuilder: (context, index) =>
                          const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final entry = valueEntries[index];
                        final key = entry.key;
                        final value = entry.value;
                        final isSensitive = sensitiveKeys.contains(
                          key.toLowerCase(),
                        );
                        final isOverridden = valueOverrides.containsKey(key);
                        final stringValue = isSensitive
                            ? '***REDACTED***'
                            : value;

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            key,
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                                  color: colorScheme.secondary,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                          ),
                                        ),
                                        if (isOverridden) ...[
                                          const SizedBox(width: 8),
                                          _OverrideBadge(
                                            colorScheme: colorScheme,
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Semantics(
                                      label: isSensitive
                                          ? 'Sensitive configuration value'
                                          : null,
                                      child: SelectableText(
                                        stringValue,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              fontFamily: 'monospace',
                                              color: isSensitive
                                                  ? theme.colorScheme.error
                                                  : null,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (!isSensitive) ...[
                                if (isOverridden)
                                  IconButton(
                                    icon: const Icon(
                                      Icons.restart_alt,
                                      size: 20,
                                    ),
                                    tooltip: 'Reset "$key" override',
                                    onPressed: () {
                                      unawaited(HapticFeedback.lightImpact());
                                      widget.environmentApi.removeValueOverride(
                                        key,
                                      );
                                    },
                                  ),
                                IconButton(
                                  icon: const Icon(Icons.edit, size: 20),
                                  tooltip: 'Override "$key"',
                                  onPressed: () => unawaited(
                                    _showEditValueDialog(
                                      context,
                                      key,
                                      stringValue,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.copy_all, size: 20),
                                  tooltip: 'Copy "$key" to clipboard',
                                  onPressed: () {
                                    unawaited(HapticFeedback.lightImpact());
                                    unawaited(
                                      Clipboard.setData(
                                        ClipboardData(text: stringValue),
                                      ),
                                    );
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Copied "$key" to clipboard',
                                          ),
                                          duration: const Duration(seconds: 2),
                                        ),
                                      );
                                    }
                                  },
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _OverrideBadge extends StatelessWidget {
  const new({required this.colorScheme});

  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        'OVERRIDDEN',
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.bold,
          color: colorScheme.onPrimaryContainer,
        ),
      ),
    );
  }
}

class _OverrideValueDialog extends StatefulWidget {
  const new({required this.configKey, required this.initialValue});

  final String configKey;
  final String initialValue;

  @override
  State<_OverrideValueDialog> createState() => _OverrideValueDialogState();
}

class _OverrideValueDialogState extends State<_OverrideValueDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Override "${widget.configKey}"'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(
          labelText: 'Override value',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: const Text('Apply'),
        ),
      ],
    );
  }
}
