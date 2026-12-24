# iphone-clic

Connect an iPhone to Linux with one click. Click again to disconnect it.

*[Italiano più sotto](#italiano)*

Also on / anche su: [GitHub](https://github.com/ugeen65/iphone-clic) · [Codeberg](https://codeberg.org/eugeada6V/iphone-clic)

- **First click:** mounts the iPhone on `~/iphone` and opens the folder. Photos are in `DCIM`.
- **Second click:** unmounts it and tells you that the cable can be removed.
- **Cable pulled out too early?** The hanging mount (`Input/output error`) is cleaned up at the next click.

Click the icon:

![The iPhone icon in the dock](docs/icon.png)

The iPhone is connected and its folder opens:

![The iPhone folder open, with the message that it is connected](docs/connected.png)

Click again, and it is disconnected:

![The message that the cable can be removed](docs/disconnected.png)

The screenshots are in Italian; the messages follow the language of your system
(English or Italian).

It is a single Bash script around [ifuse](https://github.com/libimobiledevice/ifuse) and
[libimobiledevice](https://libimobiledevice.org/), which do the real work.

## Install

    git clone https://github.com/ugeen65/iphone-clic.git
    cd iphone-clic
    bash iphone-clic.sh --install

Then look for **iPhone** in the applications menu. To remove it: `bash iphone-clic.sh --uninstall`.

No root needed: everything goes in your home folder, so it also suits immutable systems.

## Requirements

`ifuse`, `idevice_id`, `idevicepair` and `usbmuxd`.

- Debian, Ubuntu, Linux Mint: `sudo apt install ifuse libimobiledevice-utils usbmuxd`
- Fedora: `sudo dnf install ifuse libimobiledevice-utils usbmuxd`
- Bluefin: already included in recent versions

`notify-send` is used for the messages on screen, if present.

## Good to know

- `~/iphone` shows the files **on the phone**: deleting them there deletes them from the iPhone.
- The script itself never deletes anything.
- Keep the iPhone unlocked while copying.
- One iPhone at a time.

## Status

Works on a ThinkPad T470 with Bluefin (GNOME) and an iPhone 17. Reports from
other phones and distributions are welcome in the issues.

---

## Italiano

Collega l'iPhone a Linux con un clic. Un altro clic lo stacca.

- **Primo clic:** collega l'iPhone in `~/iphone` e apre la cartella. Le foto sono in `DCIM`.
- **Secondo clic:** lo stacca e ti avvisa che puoi togliere il cavo.
- **Cavo tolto troppo presto?** Il collegamento rimasto appeso (`Input/output error`) viene sistemato al clic successivo.

### Installazione

    git clone https://github.com/ugeen65/iphone-clic.git
    cd iphone-clic
    bash iphone-clic.sh --installa

Poi cerca **iPhone** nel menu delle applicazioni. Per toglierlo: `bash iphone-clic.sh --rimuovi`.
Non servono permessi di amministratore. I programmi necessari sono elencati in [Requirements](#requirements).

**Attenzione:** `~/iphone` mostra i file **che stanno sul telefono**. Se li cancelli lì, li cancelli dall'iPhone.

Provato su un ThinkPad T470 con Bluefin (GNOME) e un iPhone 17. Se lo provi con altri telefoni
o altre distribuzioni, scrivilo nelle issue.

---

## License

GNU General Public License v3.0 or later (GPL-3.0-or-later), see [LICENSE](LICENSE).
