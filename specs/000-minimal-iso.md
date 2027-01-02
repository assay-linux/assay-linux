## Stage 0 — Minimal Assay Linux live ISO

Build the upstream Arch releng x86_64 profile in an Arch container on Fedora
with a small branding overlay. Keep upstream tools and console root login.
Add Fastfetch only. Exclude custom diagnostics, repair tooling and desktops.

- make build produces out/assay-linux-YYYY.MM.DD-x86_64.iso (UTC).
  Build in disposable storage, stop on errors and publish only completed images.
- Brand BIOS and UEFI live entries and set NAME and PRETTY_NAME to Assay Linux,
  ID=assay, ID_LIKE=arch and hostname assay. Install the supplied Fastfetch
  configuration and logo. Show Fastfetch on interactive live console login.
  The login message in /etc/motd contains only the product name.
- make run exposes the VM display via loopback-only VNC for SSH forwarding.
  make run-serial provides terminal access. Support VGA and serial login.
- make test boots BIOS and UEFI headlessly with bounded waits, checks identity,
  hostname and Fastfetch output and saves display captures for visual inspection.
  Fail on timeout or missing checks. Use disposable firmware state.
- Attach only the ISO as guest media. Never mount host disks automatically,
  expose remote root login or enable repair actions. Keep upstream disk safety.
