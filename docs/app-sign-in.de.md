# Anmeldung in der App

In der App meldest du dich mit deinem NeoPBX-Konto an. Unter **Dein Konto › Sitzungen**
siehst du die installierten Apps, ihre letzte Nutzung und die Möglichkeit, sie abzumelden.
Admins mit der Berechtigung `account.sessions` können die Sitzungen der Konten verwalten,
für die sie zuständig sind.

## Handy einrichten

1. Öffne im Webtelefon, in der Desktop-App oder unter **Dein Konto** den Abschnitt
   **Handy-App einrichten**. Wähle **QR-Code anzeigen**.
2. Scanne den Code in der NeoPBX-App. Du kannst auch den Link kopieren oder die
   Einrichtungsdatei herunterladen und auf dem Handy öffnen.
3. Prüfe die Serveradresse, bevor du sie bestätigst. Der Link funktioniert einmal und
   läuft nach fünf Minuten ab. Sobald die App angemeldet ist, verschwindet der QR-Code
   sofort von der Seite. Mit **Ersetzen** erzeugst du einen neuen Code und machst den
   alten sofort ungültig; mit **Ausblenden** entfernst du den Code und brichst ihn auf
   dem Server ab.

Admins können keinen Einrichtungslink für ein anderes Konto erstellen. Sonst könnten sie
über den Link eine Sitzung mit den Berechtigungen dieser Person beginnen.

## Andere Anmeldemethoden

1. Gib die HTTPS-Adresse deines NeoPBX-Servers ein. Prüfe, ob die Adresse zu deiner
   Telefonanlage gehört.
2. Wähle die Anmeldung mit deinem Passwort, einem Passkey oder einem Identitätsanbieter.
   Wenn du dich mit einem Passwort anmeldest und einen zweiten Faktor eingerichtet hast,
   gib danach den Code aus deiner Authenticator-App oder einen Wiederherstellungscode ein.
3. Beim Identitätsanbieter öffnet sich dein Systembrowser, und du meldest dich dort neu an.
   Danach zeigt NeoPBX eine Seite mit dem Namen des Geräts, deinem Konto und dem Server.
   Wähle **Anmelden** nur, wenn du diese Anmeldung selbst auf diesem Gerät gestartet hast,
   sonst **Abbrechen**. Danach kehrst du zur App zurück. Mit einem Passkey bestätigst du
   dich auf deinem Gerät.

## Zugriff entziehen

Melde eine verlorene App in der Konsole unter **Dein Konto › Sitzungen** oder unter
**Deine Geräte** ab. Dabei werden auch das verknüpfte Gerät und seine Push-Registrierung
sofort entfernt, sodass das Gerät keine weiteren Weckrufe erhält. Ein Passwortwechsel, das
Deaktivieren deines Kontos und **Überall abmelden** beenden die App-Sitzungen ebenfalls.
Die App speichert die Anmeldedaten im geschützten Speicher deines Geräts. Wichtige
Änderungen erfordern eine erneute Bestätigung.

Die [englische Dokumentation](app-sign-in.md) beschreibt die Schnittstellen, das Format
des Einrichtungslinks, die Token und die Einstellungen für eigene App-Builds.
