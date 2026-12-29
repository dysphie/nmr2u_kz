# [NMRiH2: Unchained] KZ

A No More Room in Hell 2 mod that adds a timer, checkpoints and teleports for KZ maps.


## Installing

This needs [Source Movement](https://github.com/dysphie/nmr2u_source-movement) and [Source Maps](https://github.com/dysphie/nmr2u_source-maps), so install and tick those first.

1. Get [Unchained](https://github.com/dysphie/nmrih2_unchained) if you don't have it
2. Download `kz.zip` from the [latest release](https://github.com/dysphie/nmr2u_kz/releases/latest) and leave it zipped
3. In the game, go to **MODS > ADD MOD**, pick `kz.zip`, press **INSTALL**
4. Tick **KZ**

To update, do the same with the newer zip. Your settings stay. To remove it, select it in **MODS** and press **REMOVE**.


## Playing

- F1: set a checkpoint
- F2: teleport to it
- F3, F4: previous and next checkpoint
- F5: back to the start

The timer starts when you leave the start zone.


## Adding maps

KZ maps are their own mods. [Source Maps](https://github.com/dysphie/nmr2u_source-maps#sharing-a-map-as-a-mod) says how to make one.

Then put `maps\<name>_zones.txt` next to the `.bsp`, with two opposite corners for each zone:

```
start x y z x y z
end x y z x y z
```


## License

Do whatever you want with it as long as you don't make money from it. The long version is in [LICENSE](LICENSE).
