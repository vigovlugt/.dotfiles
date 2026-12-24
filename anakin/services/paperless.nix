{ ... }:

{
  services.paperless = {
    enable = true;
    domain = "paperless.vigovlugt.com"; # sets PAPERLESS_URL
    database.createLocally = true; # use the shared PostgreSQL instead of SQLite
    # Keep all Tesseract languages so paperless comes from the binary cache;
    # restricting them (the default when PAPERLESS_OCR_LANGUAGE is set) rebuilds it from source
    tesseractLanguages = null;
    settings = {
      PAPERLESS_OCR_LANGUAGE = "nld+eng";
      PAPERLESS_TIME_ZONE = "Europe/Amsterdam";
    };
  };

  services.caddy.virtualHosts."paperless.vigovlugt.com".extraConfig = ''
    reverse_proxy :28981
  '';
}
