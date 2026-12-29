# Changelog

## 1.3.0

### New

- Baddel now notices many more everyday Arabic and Tunisian phrases typed on the English layout, such as «كيف حالك اليوم» and «نحب نخرج معاك غدوة». Before, it knew only 21 Arabic words.
- A button at the bottom of the dashboard tells you when a new version is available.

### Fixed

- Corrections are pasted using the keyboard layout you chose. French AZERTY and phonetic users could get different text from what the popup showed.
- M and the punctuation keys are converted correctly on French AZERTY.
- The ذ key works, so words like «هذا» and «ماذا» can be corrected.
- Detection keeps working after 1,000 characters of continuous typing.
- The dashboard shows the right version number.

### Privacy

- Baddel watches only the exact apps you select. Before, turning on Notepad also watched Notepad++. **If you want Notepad++, add it from the dashboard.**
- Dashlane, Enpass, NordPass and Proton Pass are now always excluded.
- Before this version, the debug log recorded key presses from every app while protection was on, including password managers. The log stayed in memory and was never saved or sent, but it could be copied from the dashboard. Keys are now logged only in developer mode, and only for apps you have turned on.
