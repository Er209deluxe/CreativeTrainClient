import 'dart:convert';

import 'package:creativetrainclient/Handler/app_state.dart';
import 'package:creativetrainclient/Handler/handle_roleconfiguration.dart';
import 'package:creativetrainclient/UI/render_registerconfig.dart';
import 'package:creativetrainclient/Wrappers/GeneralConfig.dart';
import 'package:creativetrainclient/Wrappers/RoleConfigData.dart';
import 'package:creativetrainclient/configs/UI/standartm3edesign.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:m3e_buttons/m3e_buttons.dart';
import 'package:creativetrainclient/Wrappers/ProfileWrapper.dart';

import '../Handler/handle_client_api_requests.dart';

class RenderRoleconfiguration extends StatefulWidget {
  const RenderRoleconfiguration({super.key});

  @override
  State<RenderRoleconfiguration> createState() =>
      _RenderRoleconfigurationState();
}

class _RenderRoleconfigurationState extends State<RenderRoleconfiguration> {
  String _section = 'roles';
  String _previousSection = 'roles';
  String _selectionProfileDropdown = 'p1';
  late Map<String, dynamic> _profiles;
  final _profileNameController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Role Configuration'),
        backgroundColor: Colors.deepPurpleAccent,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          GradientHomeBG(),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 25,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: _SectionToggleGroup(
                            value: _section,
                            onChanged: (value) {
                              setState(() {
                                _previousSection = _section;
                                _section = value;
                              });
                            },
                          ),
                        ),
                      ),
                      M3EButton(
                        onPressed: () => resetCurrentConfig(context),
                        decoration: M3EButtonDecoration.styleFrom(
                          backgroundColor: Colors.blueAccent,
                        ),
                        size: M3EButtonSize.md,
                        child: Text('Reset config'),
                      ),
                      const SizedBox(width: 10),
                      _ProfileDropdown(
                        value: _selectionProfileDropdown,
                        onChanged: (value) {
                          setState(() => _selectionProfileDropdown = value);
                        },
                        profileNameController: _profileNameController,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 5),
                Expanded(
                  child: ClipRect(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, animation) {
                        final isCurrent =
                            child.key == ValueKey<String>(_section);
                        final movedDown =
                            _sectionOrder(_section) >=
                            _sectionOrder(_previousSection);

                        final Offset enterFrom;
                        if (isCurrent) {
                          enterFrom = movedDown
                              ? const Offset(1, 0)
                              : const Offset(-1, 0);
                        } else {
                          enterFrom = movedDown
                              ? const Offset(-1, 0)
                              : const Offset(1, 0);
                        }

                        return SlideTransition(
                          position: Tween<Offset>(
                            begin: enterFrom,
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        );
                      },
                      child: KeyedSubtree(
                        key: ValueKey<String>(_section),
                        child: ValueListenableBuilder<GeneralConfig>(
                          valueListenable: app_state.generalConfig,
                          builder: (context, generalConfigData, _) {
                            if (_section == 'general') {
                              return _GeneralConfigEditor(
                                config: generalConfigData,
                              );
                            }
                            return _RoleConfigEditor(
                              config: app_state.roleConfig.value,
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionToggleGroup extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;

  const _SectionToggleGroup({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return M3EToggleButtonGroup(
      type: M3EButtonGroupType.connected,
      size: M3EButtonSize.md,
      selectedIndex: _sectionOrder(value),
      onSelectedIndexChanged: (index) {
        if (index == null) return;
        onChanged(index == 0 ? 'roles' : 'general');
      },
      decoration: M3EToggleButtonDecoration.styleFrom(
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        checkedBackgroundColor: Colors.lightBlue,
        checkedForegroundColor: Colors.white,
      ),
      actions: const [
        M3EToggleButtonGroupAction(
          label: Text('Role Config', style: TextStyle(fontSize: 16)),
        ),
        M3EToggleButtonGroupAction(
          label: Text('General Config', style: TextStyle(fontSize: 16)),
        ),
      ],
    );
  }
}

class _ProfileDropdown extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  final TextEditingController _profileNameController;

  const _ProfileDropdown({
    required this.value,
    required this.onChanged,
    required this._profileNameController,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<ProfileWrapper>>(
      future: ProfileManager.getAllProfiles(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Text('Could not load profiles');
        }

        if (snapshot.connectionState != ConnectionState.done) {
          return const CircularProgressIndicator();
        }

        final profiles = snapshot.data ?? <ProfileWrapper>[];

        final items = <DropdownMenuItem<String>>[
          const DropdownMenuItem(
            value: 'pDefault',
            child: Text(
              'Default Profile',
              style: TextStyle(color: Colors.white),
            ),
          ),
          for (int i = 0; i < profiles.length; i++)
            DropdownMenuItem(
              value: 'profile_$i',
              child: Text(
                profiles[i].toString(),
                style: const TextStyle(color: Colors.white),
              ),
            ),
          const DropdownMenuItem(
            value: 'pNew',
            child: Text(
              'Add new Profile',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ];

        final selectedValue = items.any((item) => item.value == value)
            ? value
            : 'pDefault';

        return DropdownButton<String>(
          value: selectedValue,
          isDense: true,
          underline: const SizedBox.shrink(),
          iconEnabledColor: Colors.white,
          dropdownColor: const Color(0xFF223E5F),
          style: const TextStyle(color: Colors.white, fontSize: 18),
          borderRadius: BorderRadius.circular(27),
          items: items,
          onChanged: (v) {
            if (v == "pNew") {
              showDialog(
                context: context,
                builder: (BuildContext dialogContext) {
                  return Dialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.0),
                    ),
                    elevation: 16.0,
                    backgroundColor: const Color.fromARGB(255, 34, 68, 117),
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          M3EHeader(headerText: 'Create your New Profile'),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: 140,
                            child: TextField(
                              style: TextStyle(color: Colors.white),
                              maxLength: 20,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[a-zA-Z.0-9]'),
                                ),
                              ],
                              controller: _profileNameController,
                              decoration: InputDecoration(
                                labelStyle: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                                counterText: '',
                                filled: true,
                                fillColor: Colors.white.withValues(alpha: 0.12),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          M3EButton(
                            onPressed: () => handleCreateProfile(
                              context,
                              _profileNameController.text,
                            ),
                            decoration: M3EButtonDecoration.styleFrom(
                              backgroundColor: Colors.green.shade600,
                            ),
                            size: M3EButtonSize.custom(width: 140, height: 50),
                            child: Text(
                              'Create',
                              style: TextStyle(fontSize: 20),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }

            if (v != null && v != "pNew") {
              onChanged(v);
            }
          },
        );
      },
    );
  }
}

int _sectionOrder(String section) => section == 'general' ? 1 : 0;

Color _hexToColor(String? hex) {
  final cleaned = (hex ?? '').replaceFirst('#', '');
  final value = int.tryParse(cleaned, radix: 16);
  return value != null ? Color(0xFF000000 | value) : Colors.grey;
}

class _RoleConfigEditor extends StatefulWidget {
  final RoleConfigData config;

  const _RoleConfigEditor({required this.config});

  @override
  State<_RoleConfigEditor> createState() => _RoleConfigEditorState();
}

class _RoleConfigEditorState extends State<_RoleConfigEditor> {
  int _selectedRole = 0;
  int _previousSelectedRole = 0;

  List<Map<String, dynamic>> _roles = [];

  @override
  void initState() {
    super.initState();
    _loadRoles();
  }

  Future<void> _loadRoles() async {
    try {
      final roles = await getAllRoles();

      if (!mounted) return;

      setState(() {
        _roles = roles;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to load roles: $e')));
    }
  }

  int get _effectiveSelectedRole {
    if (_roles.isEmpty) return 0;

    return _selectedRole.clamp(0, _roles.length - 1).toInt();
  }

  Map<String, dynamic>? get _selectedRoleMap {
    if (_roles.isEmpty) return null;

    return _roles[_effectiveSelectedRole];
  }

  bool _isRoleDisabled(int index) {
    final roleName = _roles[index]['name'] as String?;

    if (roleName == null) return false;

    for (final config in widget.config.roleConfig) {
      if (config.name == roleName) {
        return !config.enabled;
      }
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    if (_roles.isEmpty) {
      return const Center(
        child: Text(
          'No roles configured',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
      );
    }

    final roleInfo = _selectedRoleMap!;

    final roleName = roleInfo['name'] as String? ?? 'Unknown Role';
    final roleHex = roleInfo['hex'] as String?;

    /*
     * Find the editable configuration for this role.
     *
     * app_state.roleConfig contains:
     *
     * RoleConfigData
     *   └── List<RoleConfig>
     *
     * We match it using the role name.
     */
    RoleConfig? roleConfig;

    for (final config in widget.config.roleConfig) {
      if (config.name == roleName) {
        roleConfig = config;
        break;
      }
    }

    /*
     * The role exists in allRoles but doesn't have configuration yet.
     */
    if (roleConfig == null) {
      roleConfig = RoleConfig(
        name: roleName,
        passiveIncome: false,
        taskIncome: 0,
      );

      widget.config.roleConfig.add(roleConfig);
    }

    final role = roleConfig;

    final actions = <M3EToggleButtonGroupAction>[
      for (var i = 0; i < _roles.length; i++)
        M3EToggleButtonGroupAction(
          label: Text(
            (_roles[i]['name'] as String?) ?? 'Role $i',
            style: const TextStyle(fontSize: 14),
          ),
          decoration: M3EToggleButtonDecoration.styleFrom(
            backgroundColor: _isRoleDisabled(i)
                ? Colors.grey
                : _hexToColor(_roles[i]['hex'] as String?),
            foregroundColor: Colors.white,
            checkedBackgroundColor: Colors.lightBlue,
            checkedForegroundColor: Colors.white,
          ),
        ),
    ];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25),
          child: M3EToggleButtonGroup(
            type: M3EButtonGroupType.standard,
            size: M3EButtonSize.md,
            overflow: M3EButtonGroupOverflow.scroll,
            selectedIndex: _effectiveSelectedRole,
            onSelectedIndexChanged: (index) {
              setState(() {
                _previousSelectedRole = _effectiveSelectedRole;
                _selectedRole = index ?? 0;
              });
            },
            actions: actions,
          ),
        ),

        const SizedBox(height: 20),

        Expanded(
          child: ClipRect(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                final isCurrent =
                    child.key == ValueKey<int>(_effectiveSelectedRole);
                final movedRight =
                    _effectiveSelectedRole >= _previousSelectedRole;

                final Offset enterFrom;
                if (isCurrent) {
                  enterFrom = movedRight
                      ? const Offset(1, 0)
                      : const Offset(-1, 0);
                } else {
                  enterFrom = movedRight
                      ? const Offset(-1, 0)
                      : const Offset(1, 0);
                }

                return SlideTransition(
                  position: Tween<Offset>(
                    begin: enterFrom,
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                );
              },
              child: KeyedSubtree(
                key: ValueKey<int>(_effectiveSelectedRole),
                child: ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 25,
                    vertical: 8,
                  ),
                  children: [
                    Text(
                      roleName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    _LabeledSwitch(
                      label: 'Enabled',
                      value: role.enabled,
                      onChanged: (v) {
                        setState(() {
                          role.enabled = v;
                        });
                      },
                    ),

                    _LabeledSwitch(
                      label: 'Passive Income',
                      value: role.passiveIncome,
                      onChanged: (v) {
                        setState(() {
                          role.passiveIncome = v;
                        });
                      },
                    ),
                    const SizedBox(height: 20),

                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Task Income',
                            style: TextStyle(color: Colors.white, fontSize: 18),
                          ),
                        ),

                        NumberInput(
                          label: 'Task Income',
                          value: role.taskIncome,
                          onChanged: (v) {
                            setState(() {
                              role.taskIncome = v;
                            });
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    _ItemListEditor(
                      header: 'Base Inventory',
                      items: role.baseInventory,
                      showPrice: false,
                      onChanged: () {
                        setState(() {});
                      },
                    ),

                    const SizedBox(height: 24),

                    _ItemListEditor(
                      header: 'Item Shop',
                      items: role.itemShop,
                      showPrice: true,
                      onChanged: () {
                        setState(() {});
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LabeledSwitch extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _LabeledSwitch({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 18),
          ),
        ),
        Switch(
          value: value,
          activeTrackColor: Colors.green,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _ItemListEditor extends StatelessWidget {
  static const _names = ['Knife', 'Gun', 'Food'];

  final String header;
  final List<dynamic> items;
  final bool showPrice;
  final VoidCallback onChanged;

  const _ItemListEditor({
    required this.header,
    required this.items,
    required this.showPrice,
    required this.onChanged,
  });

  void _addItem() {
    final isShop = items.any((item) => item is ShopItemConfig);

    if (isShop) {
      items.add(ShopItemConfig('Knife', 10));
    } else {
      items.add(InventoryItem('Knife'));
    }
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          header,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 8),

        for (var i = 0; i < items.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _buildItemRow(i),
          ),

        M3EButton(
          onPressed: _addItem,
          decoration: M3EButtonDecoration.styleFrom(
            backgroundColor: Colors.blueAccent,
          ),
          size: M3EButtonSize.sm,
          child: const Text('Add Item'),
        ),
      ],
    );
  }

  Widget _buildItemRow(int index) {
    if (showPrice) {
      final item = items[index] as ShopItemConfig;

      return Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _FieldDropdown(
              label: 'name',
              value: item.name,
              options: _names,
              onChanged: (v) {
                item.name = v;
                onChanged();
              },
            ),

            NumberInput(
              label: 'price',
              value: item.price,
              onChanged: (v) {
                item.price = v;
                onChanged();
              },
            ),

            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              tooltip: 'Remove item',
              onPressed: () {
                items.removeAt(index);
                onChanged();
              },
            ),
          ],
        ),
      );
    } else {
      final item = items[index] as InventoryItem;

      return Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _FieldDropdown(
              label: 'name',
              value: item.name,
              options: _names,
              onChanged: (v) {
                item.name = v;
                onChanged();
              },
            ),

            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              tooltip: 'Remove item',
              onPressed: () {
                items.removeAt(index);
                onChanged();
              },
            ),
          ],
        ),
      );
    }
  }
}

class _FieldDropdown extends StatelessWidget {
  final String label;
  final String? value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  const _FieldDropdown({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final selected = options.contains(value) ? value : null;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          Theme(
            data: ThemeData.dark(useMaterial3: true),
            child: DropdownButton<String>(
              value: selected,
              isDense: true,
              underline: const SizedBox.shrink(),
              iconEnabledColor: Colors.white,
              dropdownColor: const Color(0xFF223E5F),
              style: const TextStyle(color: Colors.white, fontSize: 14),
              items: [
                for (final o in options)
                  DropdownMenuItem(
                    value: o,
                    child: Text(o, style: const TextStyle(color: Colors.white)),
                  ),
              ],
              onChanged: (v) {
                if (v != null) onChanged(v);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _GeneralConfigEditor extends StatefulWidget {
  final GeneralConfig config;

  const _GeneralConfigEditor({required this.config});

  @override
  State<_GeneralConfigEditor> createState() => _GeneralConfigEditorState();
}

class _GeneralConfigEditorState extends State<_GeneralConfigEditor> {
  @override
  Widget build(BuildContext context) {
    final general = widget.config;
    final depressionData = general.depressionData;

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 8),
      children: [
        const Text(
          'General Config',
          style: TextStyle(
            color: Colors.white,
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),

        _GeneralNumberInput(
          label: 'Base Timer (mins)',
          value: general.baseTimerMins,
          onChanged: (v) {
            general.baseTimerMins = v;
          },
        ),

        _GeneralNumberInput(
          label: 'Base Timer (secs)',
          value: general.baseTimerSecs,
          onChanged: (v) {
            general.baseTimerSecs = v;
          },
        ),

        _GeneralNumberInput(
          label: 'Increment Timer On Kill (s)',
          value: general.incrementTimerOnKillInSeconds,
          onChanged: (v) {
            general.incrementTimerOnKillInSeconds = v;
          },
        ),

        _GeneralNumberInput(
          label: 'Kill Reward',
          value: general.killReward,
          onChanged: (v) {
            general.killReward = v;
          },
        ),

        _GeneralNumberInput(
          label: 'Passive Income',
          value: general.passiveIncome,
          onChanged: (v) {
            general.passiveIncome = v;
          },
        ),

        const SizedBox(height: 16),

        const Text(
          'Depression Data',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 8),

        _GeneralNumberInput(
          label: 'Base Depression',
          value: depressionData.baseDepression,
          onChanged: (v) {
            depressionData.baseDepression = v;
          },
        ),

        _GeneralNumberInput(
          label: 'Base Sanity',
          value: depressionData.baseSanity,
          onChanged: (v) {
            depressionData.baseSanity = v;
          },
        ),
      ],
    );
  }
}

class _GeneralNumberInput extends StatelessWidget {
  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  const _GeneralNumberInput({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Colors.white, fontSize: 18),
            ),
          ),
          NumberInput(label: label, value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
