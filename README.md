# Fiszki Simple (100% Flutter – Telefon & Web)

Samodzielna aplikacja Flutter do nauki fiszek z integracją plików `.txt`, wyborem i tworzeniem kategorii, celem dziennym oraz edycją zestawów — działa całkowicie lokalnie na urządzeniu (offline, bez serwera i bez kont użytkowników).

## Uruchomienie podglądu Web (Docker + Nginx)

```bash
make full-install
```

Aplikacja będzie dostępna pod adresem **http://localhost:8080**.

## Budowanie instalatora `.apk` na telefon (Android)

```bash
make apk
```

Po zbudowaniu gotowy plik instalacyjny na telefon znajduje się w:
`build/app/outputs/flutter-apk/app-release.apk`

## Komendy `Makefile`

- `make help` – lista komend
- `make full-install` – buduje wersję Web i uruchamia Nginx
- `make build` – buduje wersję Web (`build/web`)
- `make apk` – buduje plik `.apk` do zainstalowania bezpośrednio na telefonie
- `make up` / `make down` / `make restart` – zarządzanie kontenerem Nginx
- `make test` – uruchamia testy Fluttera

## Format pliku `.txt`

```txt
# Temat: Niemiecki A1
Guten Morgen ; Dzień dobry
Danke schön - Dziękuję bardzo
```
