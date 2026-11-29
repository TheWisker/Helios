# Private Key Directory

Private keys put in this directory will be automatically imported to the target system GPG keyring, thus, they must be unencrypted as to avoid password prompts.

> Passwords written in *keys/priv/.passwds* will be deleted after successful installation. No traces will be left.

## Flavors

Here, specific private keys required by each flavour to work as intended will be outlined to serve as a reminder as they must be manually copied from secure storage before flavour installation.

### Stellarch\<Vortex\>

Needs at least:

- *stellarch.sec.asc*: Private subkey derived from the Stellarch (Distro Master Key), as its used by Paru to sign packages and Pacman verifies for this signature.
- *novacast.sec.asc*: Private subkey derived from the Novacast (RCE Trust Chain), as its used by Novacast to sign command files as to increase its security.
- *thewisker.sec.asc*: Private subkey derived from the TheWisker (Developer Master Key), as its used by me to sign my Git commits.
    - Needs its password written on *keys/priv/.passwds* before executing installation as *thewisker.sec.asc=\<passwd\>*.
- *aur\<thewisker\>.sec.asc*: Private subkey derived from the TheWisker (AUR Master Key), as its used by me to sign my AUR-related git commits.
    - Needs its password written on *keys/priv/.passwds* before executing installation as *aur\<thewisker\>.sec.asc=\<passwd\>*.

### Stellarch\<Spectre\>

Needs at least:

- *stellarch.sec.asc*: Private subkey derived from the Stellarch (Distro Master Key), as its used by Paru to sign packages and Pacman verifies for this signature.
- *novacast.sec.asc*: Private subkey derived from the Novacast (RCE Trust Chain), as its used by Novacast to sign command files as to increase its security.
- *thewisker.sec.asc*: Private subkey derived from the TheWisker (Developer Master Key), as its used by me to sign my Git commits.
    - Needs its password written on *keys/priv/.passwds* before executing installation as *thewisker.sec.asc=\<passwd\>*.
- *aur\<thewisker\>.sec.asc*: Private subkey derived from the TheWisker (AUR Master Key), as its used by me to sign my AUR-related git commits.
    - Needs its password written on *keys/priv/.passwds* before executing installation as *aur\<thewisker\>.sec.asc=\<passwd\>*.