# OneDrive Watchdog (macOS)

macOS'ta OneDrive bazen (özellikle yoğun eşitleme sırasında) çökme raporu bırakmadan kendi kendine kapanıyor ve tekrar açılmıyor. Bu küçük araç OneDrive'ı her 60 saniyede bir kontrol eder, kapanmışsa arka planda (öne getirmeden) yeniden açar, bildirim gösterir ve olayı günlüğe yazar.

## Kurulum

```sh
./install.sh
```

## Kullanım

| İş | Komut |
|---|---|
| Geçici olarak duraklat (OneDrive'ı bilerek kapalı tutmak için) | `touch ~/.onedrive-watchdog-pause` |
| Devam ettir | `rm ~/.onedrive-watchdog-pause` |
| Günlüğü gör | `cat ~/Library/Logs/OneDriveWatchdog.log` |
| Kaldır | `./uninstall.sh` |

## Nasıl çalışır

- `watchdog.sh`: `pgrep -x OneDrive` ile ana süreci arar; yoksa `open -g -j /Applications/OneDrive.app` ile gizli açar, 15 sn sonra doğrular.
- `com.local.onedrive-watchdog.plist.template`: launchd LaunchAgent; girişte ve her 60 sn'de betiği çalıştırır. `install.sh` `__HOME__` yerine kullanıcının ev dizinini yazar.
- Günlük 1 MB'ı geçince son 500 satıra kırpılır.

## Sınırlar

- OneDrive açık olduğu halde takılırsa (eşitlemeyi durdurursa) fark etmez; yalnızca tamamen kapanmayı yakalar.
- Kapanmalar sık sürerse OneDrive'ın kendi sıfırlama aracı denenebilir:
  `/Applications/OneDrive.app/Contents/Resources/ResetOneDriveAppStandalone.command`
