import 'package:creativetrainclient/Handler/app_state.dart';
import 'package:creativetrainclient/Wrappers/ProfileWrapper.dart';
import 'package:creativetrainclient/configs/UI/standartm3edesign.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void resetCurrentConfig(BuildContext context) {
  app_state.resetConfigToDefaults();
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(const SnackBar(content: Text('Settings have been reset')));
}

void handleCreateProfile(BuildContext context, String pInputValue) {
  if (pInputValue == "") return;
  final ProfileWrapper currentConfig = ProfileWrapper(
    generalConfig: app_state.generalConfig.value,
    roleConfigData: app_state.roleConfig.value,
    profileName: pInputValue,
  );

  ProfileManager.saveProfile(currentConfig);
}
