class RoleConfigData {
  List<RoleConfig> roleConfig;

  RoleConfigData(this.roleConfig);

  Map<String, dynamic> toJson() {
    return {"roleConfig": roleConfig.map((e) => e.toJson()).toList()};
  }

  factory RoleConfigData.fromJson(Map<String, dynamic> json) {
    return RoleConfigData(json['roleConfig'] as List<RoleConfig>);
  }
}

class RoleConfig {
  String name;

  bool enabled;
  bool passiveIncome;
  int taskIncome;
  List<InventoryItem> baseInventory;
  List<ShopItemConfig> itemShop;

  RoleConfig({
    required this.name,
    this.enabled = true,
    required this.passiveIncome,
    required this.taskIncome,
    this.baseInventory = const [],
    this.itemShop = const [],
  });

  RoleConfig copyWith({
    String? name,
    bool? enabled,
    bool? passiveIncome,
    int? taskIncome,
    List<InventoryItem>? baseInventory,
    List<ShopItemConfig>? itemShop,
  }) {
    return RoleConfig(
      name: name ?? this.name,
      enabled: enabled ?? this.enabled,
      passiveIncome: passiveIncome ?? this.passiveIncome,
      taskIncome: taskIncome ?? this.taskIncome,
      baseInventory: baseInventory ?? this.baseInventory,
      itemShop: itemShop ?? this.itemShop,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "name": name,
      "enabled": enabled,
      "passiveIncome": passiveIncome,
      "taskIncome": taskIncome,
      "baseInventory": baseInventory.map((e) => e.toJson()).toList(),
      "itemShop": itemShop.map((e) => e.toJson()).toList(),
    };
  }

  factory RoleConfig.fromJson(Map<String, dynamic> json) {
    return RoleConfig(
      name: json['name'] as String,
      enabled: json['enabled'] as bool? ?? true,
      passiveIncome: json['passiveIncome'] as bool,
      taskIncome: json['taskIncome'] as int,
      baseInventory:
          (json['baseInventory'] as List<dynamic>?)
              ?.map(
                (item) => InventoryItem.fromJson(item as Map<String, dynamic>),
              )
              .toList() ??
          const [],
      itemShop:
          (json['itemShop'] as List<dynamic>?)
              ?.map(
                (item) => ShopItemConfig.fromJson(item as Map<String, dynamic>),
              )
              .toList() ??
          const [],
    );
  }
}

class InventoryItem {
  String name;

  InventoryItem(this.name);

  Map<String, dynamic> toJson() {
    return {"name": name};
  }

  factory InventoryItem.fromJson(Map<String, dynamic> json) {
    return InventoryItem(json['name'] as String);
  }
}

class ShopItemConfig {
  String name;
  int price;
  int? cooldownInSeconds;

  ShopItemConfig(this.name, this.price, {this.cooldownInSeconds});

  Map<String, dynamic> toJson() {
    return {
      "name": name,
      "price": price,
      if (cooldownInSeconds != null) "cooldownInSeconds": cooldownInSeconds,
    };
  }

  factory ShopItemConfig.fromJson(Map<String, dynamic> json) {
    return ShopItemConfig(
      json['name'] as String,
      json['price'] as int,
      cooldownInSeconds: json['cooldownInSeconds'] as int?,
    );
  }
}
