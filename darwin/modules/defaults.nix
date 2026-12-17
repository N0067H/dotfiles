# citrusinesis/dotfiles 의 macOS 기본값 중 골라서 적용한 것
# (화면 잠금 즉시 요구는 sysadminctl -screenLock immediate 로 따로 적용함)
{
  system.defaults = {
    dock = {
      autohide = true;
      autohide-delay = 0.0;
      autohide-time-modifier = 0.15;
      show-recents = false;
    };

    NSGlobalDomain = {
      # 키 반복
      ApplePressAndHoldEnabled = false;
      InitialKeyRepeat = 15;
      KeyRepeat = 3;
      AppleKeyboardUIMode = 2;

      # 자동 교정
      NSAutomaticCapitalizationEnabled = false;
      NSAutomaticDashSubstitutionEnabled = false;
      NSAutomaticInlinePredictionEnabled = false;
      NSAutomaticPeriodSubstitutionEnabled = false;
      NSAutomaticQuoteSubstitutionEnabled = false;
      NSAutomaticSpellingCorrectionEnabled = false;

      # 저장
      NSDocumentSaveNewDocumentsToCloud = false;
      NSNavPanelExpandedStateForSaveMode = true;
      NSNavPanelExpandedStateForSaveMode2 = true;

      # 기타 / 메뉴바
      "com.apple.sound.beep.feedback" = 0;
      AppleICUForce24HourTime = true;
      AppleInterfaceStyle = "Dark";
    };

    CustomUserPreferences = {
      ".GlobalPreferences" = {
        WebKitDeveloperExtras = true;
        AppleAccentColor = -1;
        AppleHighlightColor = "0.847059 0.847059 0.862745 Graphite";
        AppleIconAppearanceTheme = "ClearLight";
        NSGlassTintAmount = 0.0;
      };
      "com.apple.AdLib".allowApplePersonalizedAdvertising = false;
      "com.apple.HIToolbox".AppleGlobalTextInputProperties.TextInputGlobalPropertyPerContextInput = true;
      "com.apple.ImageCapture".disableHotPlug = true;
    };

    controlcenter.BatteryShowPercentage = true;

    menuExtraClock = {
      ShowAMPM = false;
      ShowDate = 2;
      ShowDayOfWeek = false;
    };

    screencapture = {
      type = "png";
      location = "/Users/noobth/Pictures/Screenshots";
    };

    screensaver = {
      askForPassword = true;
      askForPasswordDelay = 0;
    };

    SoftwareUpdate.AutomaticallyInstallMacOSUpdates = true;
  };
}
