# Fiszki Simple (Flutter + Symfony 8 + Docker + Nginx)

Aplikacja do nauki fiszek z integracją plików `.txt`, wyborem i tworzeniem kategorii, celem dziennym oraz edycją zestawów — bez kont użytkowników.

## Szybki start

```bash
make full-install
```

Po zakończeniu aplikacja jest dostępna pod adresem:
- **http://localhost:8080** (lub port z `.env` `NGINX_PORT`)

## Najważniejsze komendy `Makefile`

- `make help` – lista dostępnych komend
- `make up` / `make down` / `make restart` – zarządzanie kontenerami Docker (`app`, `nginx`, `db`)
- `make flutter-build` – buduje aplikację Flutter Web do `frontend/build/web` (serwowaną przez Nginx)
- `make migrate` / `make fixtures` / `make db-reset` – migracje i przykładowe fiszki w MariaDB
- `make test` – testy PHPUnit (unit + API)
- `make flutter-test` – testy Fluttera

## Format pliku `.txt`

```txt
# Temat: Niemiecki A1
Guten Morgen ; Dzień dobry
Danke schön - Dziękuję bardzo
```
