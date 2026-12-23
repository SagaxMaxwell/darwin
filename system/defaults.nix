{
  system = {
    stateVersion = 7;
    primaryUser = "maxwellsagax";
    defaults = {
      CustomUserPreferences."com.apple.desktopservices" = {
        DSDontWriteNetworkStores = true;
        DSDontWriteUSBStores = true;
      };
      WindowManager.GloballyEnabled = false;
      dock = {
        orientation = "right";
        autohide = true;
        autohide-delay = 0.5;
        tilesize = 48;
        mru-spaces = false;
        show-recents = false;
        showMissionControlGestureEnabled = true;
        showAppExposeGestureEnabled = true;
      };

      # Use four fingers for Mission Control.
      trackpad.TrackpadThreeFingerVertSwipeGesture = 0;
      trackpad.TrackpadFourFingerVertSwipeGesture = 2;
      finder.FXPreferredViewStyle = "clmv";
      NSGlobalDomain.AppleShowAllExtensions = true;

      # Keep the desktop menu bar visible.
      NSGlobalDomain._HIHideMenuBar = false;

      # Preserve system transparency.
      universalaccess.reduceTransparency = false;

      # Switch appearance automatically.
      NSGlobalDomain.AppleInterfaceStyleSwitchesAutomatically = true;
    };
  };
}
