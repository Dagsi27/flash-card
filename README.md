# Fiszki Simple — Standalone Flutter Flashcards App

A lightweight, **100% offline** flashcard learning app built with Flutter. All categories, flashcards, daily progress, and settings are stored directly on your device (`SharedPreferences`) — no backend server or user account required.

## 📲 Download & Install on Your Phone (1 Click)

Open this repository on your Android phone and tap the link below to download the ready-to-install `.apk` file:

👉 **[Download `fiszki-simple.apk` (Direct Link)](https://github.com/Dagsi27/flash-card/raw/main/release/fiszki-simple.apk)**

1. Tap the link above on your Android phone.
2. Open the downloaded **`fiszki-simple.apk`** file and tap **Install** (allow *Install from unknown sources* if Android asks).
3. Launch **Fiszki Simple** — it works completely offline!

---

![App Preview](docs/preview.svg)

---

## How to Use the App

### 1. Study (`Fiszki`)
- **Filter by Category**: Tap any category chip at the top (`Wszystkie` for all decks or a specific topic like `Angielski B2`, `Historia`, `Niemiecki A1`).
- **Flip Card**: Tap the 3D card to flip between the **Question** (front) and **Answer** (back).
- **Track Progress**:
  - Tap **`Jeszcze raz`** (*Repeat*) to move the card to the end of the current deck.
  - Tap **`Już pamiętam`** (*Got it*) to advance to the next card and increment your daily goal counter (`Cel: X/Y` in the top-right corner).
  - Tap the **Shuffle** icon to randomize the current deck.

### 2. Add Cards or Import `.txt` (`Dodaj / TXT`)
- **Categories**: Select an existing category from the dropdown or tap **`+ Nowa kategoria`** to create a new category on the fly.
- **Manual Mode (`Wpisz ręcznie`)**: Enter the Question and Answer and tap **`Zapisz i dodaj kolejną`**.
- **TXT Import Mode (`Wgraj plik .txt`)**: Pick a `.txt` file from your phone (or paste content directly). Multiple categories and separators (`;` or ` - `) are recognized automatically:
  ```txt
  # Temat: Niemiecki A1
  Guten Morgen ; Dzień dobry
  Danke schön - Dziękuję bardzo

  # Temat: Historia
  Bitwa pod Grunwaldem ; 15 lipca 1410 roku
  ```

### 3. Settings & Card Management (`Ustawienia`)
- **Daily Goal (`Twój cel dzienny`)**: Choose between `5`, `10`, `15`, or `20` flashcards per day.
- **Daily Reminder (`Codzienne przypomnienie`)**: Toggle reminders on/off and tap the time button (`08:00`) to pick your preferred hour.
- **Edit & Delete Flashcards (`Zarządzaj i edytuj fiszki`)**: Filter cards by category, tap any card (or the **`Edytuj`** button) to modify its category, question, or answer, or tap the trash icon to delete it.

---

## Development & Browser Preview (Computer)

If you want to preview the app on your computer in a browser or rebuild the `.apk`:

```bash
make full-install
```

Then open **http://localhost:8080**.

| Command | Description |
| :--- | :--- |
| `make apk` | Rebuild `release/fiszki-simple.apk` |
| `make full-install` | Build Flutter Web app and start Nginx on `http://localhost:8080` |
| `make build` | Rebuild Flutter Web (`build/web`) |
| `make up` / `make down` | Start / stop the Nginx preview container |
| `make test` | Run Flutter unit & widget tests |
| `make analyze` | Run Flutter static code analysis |
