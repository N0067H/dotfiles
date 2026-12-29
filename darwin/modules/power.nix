# Desktop Mac mini: never sleep, and keep the display on even on the lock screen.
{ config, ... }:

{
  power = {
    sleep = {
      computer = "never";
      display = "never";
      harddisk = "never";
    };
    restartAfterPowerFailure = true;
  };

  launchd.user.agents.caffeinate.serviceConfig = {
    ProgramArguments = [ "/usr/bin/caffeinate" "-d" ];
    RunAtLoad = true;
    KeepAlive = true;
  };

  # The screen saver would otherwise cover (and then blank) an idle or locked screen.
  # idleTime is a per-host preference, which system.defaults cannot write.
  system.activationScripts.postActivation.text = ''
    /usr/bin/sudo -u ${config.system.primaryUser} /usr/bin/defaults -currentHost write com.apple.screensaver idleTime -int 0
  '';
}
