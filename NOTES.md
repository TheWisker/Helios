# Helios / Stellarch<vortex> Implementation Notes

Persistent cross-component constraints and reminders so nothing is lost across context compactions.

## Hardware (`Stellarch<vortex>`)
- **CPU**: AMD Ryzen 9 9900X (Zen 5, 12C/24T, dual-CCD, 2-CU RDNA 2 iGPU) — uses CachyOS `znver4` repos (`x86_64_v4`).
- **RAM**: 32 GB DDR5 (+ 16 GB BTRFS swapfile `/var/swap/swapfile` with LZ4 zswap + zsmalloc).
- **Motherboard**: ASUS TUF Gaming B850M-Plus WiFi7 W (Realtek 2.5GbE, MediaTek Wi-Fi 7 + BT, Realtek ALC1220P).
- **GPU**: Gigabyte Radeon RX 9070 Gaming OC 16GB (RDNA 4 / `gfx1201`) — supports hardware AV1 decode/encode and VA-API via Mesa.
- **Monitors**: Main `HDMI-A-1` Samsung `C24F390` (`1920x1080`, `60Hz`/`71.91Hz` FreeSync, `hdr: no`); Secondary `DP-1` LG `W2246` (`1920x1080@60Hz`, `hdr: no`).
- **Storage**: Kingston NV2 1TB NVMe PCIe 4.0 (DRAMless -> `vm.dirty_bytes=256M`, `vm.dirty_background_bytes=64M`), 2.5" SATA SSD (Windows—do not touch), 3.5" HDD (`/var/bak`), 2x external USB HDDs (`device_ex1`, `device_ex2`).

## Kernel (`linux-stellarch-vortex`)
- CachyOS `7.3.6-3` + BORE scheduler (`packages/linux-stellarch-vortex/`), no `-headers` split package (dropped from `flavors/stellarch<vortex>.helios` `pkgbuild_pkgs`).
- `sysroots/sysroot/etc/sysctl.d/network.conf` sets `net.core.default_qdisc = fq` and `-net.ipv4.tcp_congestion_control = bbr3` (matches `cachyos-7.3.6-3` `tcp_bbr3.c` `.name = "bbr3"`, `CONFIG_TCP_CONG_BBR3=y`, `CONFIG_DEFAULT_BBR3=y`, `CONFIG_NET_SCH_FQ=y`; leading `-` avoids failure on `linux`/`linux-hardened`).
- `sysroots/sysroot/etc/udev/rules.d/99-io-schedulers.rules` uses `bfq` and `mq-deadline` (`CONFIG_IOSCHED_BFQ=y`, `CONFIG_MQ_IOSCHED_DEADLINE=y`).
- `sysroots/sysroot/etc/kernel/cmdline/hardened` is intentionally strict (`nosmt=force`, `module.sig_enforce=1`, `lockdown=confidentiality`, `kernel.unprivileged_userns_clone=0`) for a dedicated security-only UKI boot entry.
- `sysroots/sysroot/etc/kernel/cmdline/stellarch-desktop` & `stellarch-gaming` use `amdgpu.freesync_video=1` (`pcie_aspm=off` in gaming), `preempt=lazy`/`full`, `zswap` LZ4 + `zsmalloc`.

## Sysroot & Packaging
- **Do NOT delete `sysroots/sysroot/var/local/fusion/.idea`**: it is a personal text file of the user.
- **Display/session manager (`lemurs`)**: Uses `lemurs` (`[extra]`), which reads `/usr/share/wayland-sessions/*.desktop` (`wayland_sessions_path`) directly and passes `Exec=` to `/bin/sh -l -c`. Configured by user in `sysroots/sysroot/etc/lemurs/config.toml`.
- **`btrbk@.timer`**: `%i` is the timer interval (e.g. `btrbk@1h.timer`), while `Unit=btrbk@home.service` is intentionally fixed to the `home` btrbk group.
- **Btrfs subvolumes**: `@snap` mounts at `/var/snap` (snapshots named `system+pre` / `system+post` via pacman hooks); `@shr` mounts at `/media/Share`.
- **Idle / Sleep**: `hypridle` manages lock, DPMS, and suspend (deferring suspend while `pacman`/`paru` runs); `logind.conf` has `IdleAction=ignore` so it does not interfere.
- **Scripts**: `novacast` (Syncthing-based RCE/messaging), `usyncb` (Unison USB auto-sync), and `optimus` (periodic cleanup/optimization) are user scripts under `/usr/local/bin/`.
- **Packages submodule**: Restored `packages/` as a real `160000` gitlink (`TheWisker/Packages` at `20beeed`) backed by `.git/modules/packages`, with working-tree edits preserved locally inside `packages/`.
- **VM tuning (`swappiness.conf`)**: `vm.swappiness = 20` on 32 GB DDR5 + LZ4 zswap + MGLRU so disposable page cache drops before compressing cold anon pages under genuine pressure.
- **GRUB & HyperFluent**: Uses `hyperfluent-grub-theme` (`arch` variant -> `/usr/share/grub/themes/fluent/theme.txt`), `STELLARCH` (<=11 chars) FAT32 ESP label alongside `StellarchESP` GPT `PARTLABEL`, `grub-probe --target=fs_uuid /boot` (with EFI file fallback) in `05_uki_boot`, and quoted `'EOF'` + `fwsetup --is-supported` in `50_uefi_settings`.
- **Kernel copy**: `91-vmlinuz-install.hook` (PostTransaction, before `92-mkinitcpio.hook`) copies `usr/lib/modules/*/vmlinuz` to `/boot/vmlinuz-<pkgbase>` (reads `pkgbase` file) since stock `90-mkinitcpio-install.hook` is masked. Cleanup on removal is done by the unmasked stock `60-mkinitcpio-remove.hook` (no matching preset -> default filelist removes `/boot/vmlinuz-<pkgbase>`).
- **NoExtract**: `etc/grub.d/*` (except `00_header`, `30_os-prober`) and the stock 90 mkinitcpio hook in `pacman.conf`, because the install reinstalls native pkgs in chroot and upgrades would restore them.
