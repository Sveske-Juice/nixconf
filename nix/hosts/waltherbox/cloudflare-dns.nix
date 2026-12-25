let
  primaryIpv4 = "80.248.139.59";
in {
  cloudflare.zones."waltherbox.org".zoneId = "f2cdfb161e8aeb17df45b402c91a43fa";
  cloudflare.zones."waltherbox.org".records = {
    mainIpv4 = {
      name = "@";
      type = "A";
      content = primaryIpv4;
      comment = "Primary";
    };
    radicaleIpv4 = {
      name = "radicale";
      type = "A";
      content = primaryIpv4;
      comment = "Radicale";
    };
    jellyfinIpv4 = {
      name = "jellyfin";
      type = "A";
      content = primaryIpv4;
      comment = "Jellyfin";
    };
    seerrIpv4 = {
      name = "seerr";
      type = "A";
      content = primaryIpv4;
      comment = "Seerr";
    };
    immichIpv4 = {
      name = "immich";
      type = "A";
      content = primaryIpv4;
      comment = "Immich";
    };
    netbirdIpv4 = {
      name = "netbird";
      type = "A";
      content = primaryIpv4;
      comment = "Netbird";
    };
    ntfyIpv4 = {
      name = "ntfy";
      type = "A";
      content = primaryIpv4;
      comment = "ntfy";
    };
  };
}
