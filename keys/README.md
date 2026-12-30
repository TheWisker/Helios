# Public Key Directory

Public keys put in this directory will be automatically trusted by the target system Pacman GPG keyring.

> Each *.pub.asc* file must only have one key, otherwise, *sparker.sh* will fail to parse the keys *key_id*.

## Flavors

Here, specific public keys required by each flavour to work as intended will be outlined to serve as a reminder.

### Stellarch\<Vortex\>

Needs at least:

- *stellarch.pub.asc*: Public master key Stellarch (Distro Master Key), as its used by Pacman to verify packages made by Paru.
- *novacast.pub.asc*: Public master key Novacast (RCE Trust Chain), as its used by Novacast to verify signed command files as to increase its security.
- *novacast-\<host\>.pub.asc*: Public per-host Novacast signing subkeys (`novacast-vortex.pub.asc`, `novacast-spectre.pub.asc`); all matching files are automatically imported into `~/.config/novacast/gnupg` on install so peers can verify each other's signatures.
- *thewisker.pub.asc*: Public master key TheWisker (Developer Master Key), as its used by me to verify my signed Git commits.
- *aur\<thewisker\>.pub.asc*: Public master key TheWisker (AUR Master Key), as its used by me to verify my signed AUR-related git commits.

### Stellarch\<Spectre\>

Needs at least:

- *stellarch.pub.asc*: Public master key Stellarch (Distro Master Key), as its used by Pacman to verify packages made by Paru.
- *novacast.pub.asc*: Public master key Novacast (RCE Trust Chain), as its used by Novacast to verify signed command files as to increase its security.
- *novacast-\<host\>.pub.asc*: Public per-host Novacast signing subkeys (`novacast-vortex.pub.asc`, `novacast-spectre.pub.asc`); all matching files are automatically imported into `~/.config/novacast/gnupg` on install so peers can verify each other's signatures.
- *thewisker.pub.asc*: Public master key TheWisker (Developer Master Key), as its used by me to verify my signed Git commits.
- *aur\<thewisker\>.pub.asc*: Public master key TheWisker (AUR Master Key), as its used by me to verify my signed AUR-related git commits.