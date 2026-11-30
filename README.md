# Fiszki — Standalone Flutter Flashcards App

A lightweight, **100% offline** flashcard learning app built with Flutter. All categories, flashcards, daily progress, streaks, and reminder settings are stored directly on your device (`SharedPreferences`) — no backend server or user account required.

## 📲 Download & Install on Your Phone (1 Click)

Open this repository on your Android phone and tap the link below to download the ready-to-install `.apk` file:

👉 **[Download `fiszki-simple.apk` (Direct Link)](https://github.com/Dagsi27/flash-card/raw/main/release/fiszki-simple.apk)**

1. Tap the link above on your Android phone.
2. Open the downloaded **`fiszki-simple.apk`** file and tap **Install** (allow *Install from unknown sources* if Android asks).
3. Launch **Fiszki** — on first launch the app asks for notification permission so daily study reminders can fire automatically!

---

![App Preview](docs/preview.svg)

---

## ✨ Key Features & How to Use the App

### 1. Study, Daily Goal & Streak (`Fiszki`)
- **Custom Fish Logo & Header Badges**: The top bar displays the right-facing fish logo alongside two live status pills:
  - **`🔥 X`** — your current **daily streak** (consecutive days you completed your daily goal).
  - **`⚑ Cel: X/Y`** — your **daily goal progress** for today.
- **Filter by Category**: Tap any category chip at the top (`Wszystkie` for all decks or a specific topic like `Angielski B2`, `Historia`, `Niemiecki A1`).
- **Flip 3D Card**: Tap the 3D card to flip smoothly between the **Question** (front) and **Answer** (back).
- **Track Progress & Confetti Celebration**:
  - Tap **`Jeszcze raz`** (*Repeat*) to move the card to the end of the current deck.
  - Tap **`Już pamiętam`** (*Got it*) to advance to the next card and increment your daily counter.
  - **Goal Celebration**: As soon as you reach your daily goal (`X/Y`), colorful confetti bursts from both the left and right sides of the screen together with a celebration card displaying your updated **daily streak** (`Aktualny streak: X dni z rzędu`).
  - Tap the **Shuffle** icon to randomize the current deck at any time.

### 2. Add Cards or Import `.txt` (`Dodaj / TXT`)
- **Categories**: Select an existing category from the dropdown or tap **`Nowa kategoria`** to create a new category on the fly.
- **Manual Mode (`Wpisz ręcznie`)**: Enter the Question and Answer and tap **`Zapisz i dodaj kolejną`**.
- **TXT Import Mode (`Wgraj plik .txt`)**: Pick a `.txt` file from your phone or paste content directly into the editor.
  - Tap the **`Kopiuj`** button in the top-right corner of the **`Prosty format pliku TXT`** helper card to copy a ready-to-use `.txt` template to your clipboard in one click.
  - Multiple categories (`# Temat: ...`) and separators (`;` or ` - `) are recognized automatically with a live card counter:
  ```txt
  # Temat: Niemiecki A1
  Guten Morgen ; Dzień dobry
  Danke schön - Dziękuję bardzo

  # Temat: Historia
  Bitwa pod Grunwaldem ; 15 lipca 1410 roku
  ```

### 3. Settings, Notifications & Category Management (`Ustawienia`)
- **Daily Goal (`Twój cel dzienny`)**: Choose between `5`, `10`, `15`, or `20` flashcards per day.
- **Daily Reminder Notifications (`Codzienne przypomnienie`)**:
  - Prompts for notification permission on first launch (Android 13+ & Web).
  - Schedules native daily notifications on Android (`AlarmManager` + `NotificationChannel`, preserved across device reboots) as well as browser/in-app reminders on Web.
  - Toggle reminders on/off, tap the time button (`08:00`) to pick your preferred hour, or tap **`Wyślij testowe powiadomienie teraz`** to test notifications immediately.
- **Edit & Delete Flashcards or Entire Categories (`Zarządzaj i edytuj fiszki`)**:
  - Filter cards by category using the category chips.
  - **Delete Entire Category**: When a specific category chip is selected, a dedicated category summary card appears right below the chips showing the folder name, card count, and an **`Usuń kategorię`** button with a confirmation dialog that removes the category along with all its flashcards.
  - **Edit / Delete Single Card**: Tap any flashcard (or the **`Edytuj`** button) to change its category, question, or answer, or tap the trash icon to delete that card.

---

## 🛠️ Development & Browser Preview (Computer)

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
