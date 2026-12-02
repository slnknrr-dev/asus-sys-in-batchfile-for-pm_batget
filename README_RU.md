# asus

Скрипты ASUS для banix: подсветка клавиатуры ноутбуков TUF через ATKACPI, без программ ASUS.

| field | value |
|---|---|
| kind | sys |
| version | 0.1.0 |
| category | vendor |
| vendor | asus |
| files | `asus/kbcolors.ps1` |
| depends | [vendor][] |
| license | MIT |

Ставит `asus\kbcolors.ps1` в корень banix. [vendor][] запускает его, когда `vendor` сообщает `asus`. Скрипт обращается прямо к драйверу ASUS System Control Interface (`DeviceIoControl` к `\\.\ATKACPI`): яркость 0 выключает подсветку, иначе цвет масштабируется яркостью и сохраняется в прошивке, а с `-Temporary` — до перезагрузки.

Пакет [banix](https://github.com/slnknrr-dev/banix-system-in-batchfile-for-sysadmin) — Unix-подобного окружения для Windows на batch.

## Установка

```bat
batget install asus
```

## Состояние

Работает. Код следует второму соглашению о вызове banix; вывод и коды выхода совпадают с первой версией.

## Лицензия

MIT, см. [LICENSE.md](LICENSE.md). English: [README.md](README.md).

[vendor]: https://github.com/slnknrr-dev/vendor-cli-in-batchfile-for-pm_batget
