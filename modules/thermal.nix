{ ... }:
{
  # thermald keeps the CPU from overheating (Intel thermal daemon)
  services.thermald.enable = true;
  # TLP laptop power management; 0 below = turbo boost off, so the laptop runs cooler and quieter
  services.tlp.settings = {
    # Turbo boost off while plugged in
    CPU_BOOST_ON_AC = 0;
    # Turbo boost off on battery
    CPU_BOOST_ON_BAT = 0;
  };
}
