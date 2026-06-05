# ouroboros_install

Неофициальный установщик [Ouroboros](https://github.com/razzant/ouroboros) на **Ubuntu VPS** (XorekCloud и аналоги).

Скрипт сам скачивает **последний стабильный релиз** с официального репозитория `razzant/ouroboros` и ставит его в `/root/ouroboros`.

## Установка (одна команда на сервере)

После входа по SSH (`ssh root@ВАШ_IP`):

```bash
curl -fsSL "https://raw.githubusercontent.com/SoapMaker101/ouroboros_install/main/install.sh" | bash
```

Аккаунт GitHub **не нужен** — репозиторий публичный.

## Переустановка

```bash
OUROBOROS_REINSTALL=1 curl -fsSL "https://raw.githubusercontent.com/SoapMaker101/ouroboros_install/main/install.sh" | bash
```

## Требования

- Ubuntu 22.04 / 24.04 на VPS
- Минимум **4 ГБ RAM**
- Доступ сервера к `github.com` и `api.github.com`

## После установки

См. полную инструкцию с картинками (Xorek, SSH-туннель, браузер) в комплекте материалов.
