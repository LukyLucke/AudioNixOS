{ ... }:
{
  # Automatically merge identical files in the Nix store to save disk space
  nix.optimise.automatic = true;
  # Garbage collection: automatically deletes unused old packages
  nix.gc = {
    automatic = true;
    # How often it runs
    dates = "weekly";
    # Remove generations older than 30 days (keeps the last month so you can roll back)
    options = "--delete-older-than 30d";
  };
}
