# Push für die Handy-App

NeoPBX weckt die Handy-App bei Anrufen, Chatnachrichten und neuen Sprachnachrichten. Die App
liest die Details von deiner Telefonanlage. Unter Einstellungen → Allgemein → Push für die
Handy-App kannst du den Dienst ausschalten oder ein eigenes Relay auswählen. Standardmäßig
verwendet NeoPBX `https://push.neopbx.org`. Auf der Seite Telefonanlage siehst du die Registrierung
und die Zustellzahlen seit dem Start der Telefonanlage.

## Datenschutz

Das Relay erhält das Push-Token des Geräts, die Plattform, die Art des Wecksignals und eine
zufällige Kennung. Apple und Google erhalten das Push-Token und ein Signal mit der zufälligen
Kennung. Name und Nummer der anrufenden Person, Chattexte und Sprachnachrichten bleiben auf
deiner Telefonanlage. Das Relay protokolliert bei Zustellfehlern einen kurzen Hash des Tokens.
Die Kennung allein berechtigt niemanden, Daten von deiner Telefonanlage abzurufen. Da das Relay
keine Geräteliste führt, kann ein registrierter Server ein ihm bekanntes Push-Token nur mit seiner
eigenen Server-Kennung und innerhalb seines Ratenlimits ansprechen. NeoPBX speichert Push-Tokens
versiegelt und gibt sie nie über die API zurück; die App verwirft Wecksignale unbekannter Server.

Bei einem Anruf meldet die iOS-App CallKit sofort einen Anruf mit einer allgemeinen Bezeichnung.
Danach liest sie die Anrufdaten von deiner Telefonanlage und aktualisiert die Anzeige. Eine
App mit bestehender SIP-Registrierung klingelt über SIP. Wenn ein anderes Gerät den Anruf
annimmt oder die anrufende Person auflegt, schickt NeoPBX ein zweites Signal. Auf iOS kann das
System dieses Signal verzögern. Die App prüft deshalb den Anrufstatus auch bei der Verbindung
zur Telefonanlage.

## Eigenes Relay

Baue das Image mit `docker build -t neopbx-relay relay` oder kompiliere die Go-Anwendung im Ordner
`relay`. Für einen eigenen App-Build brauchst du eine Apple-Push-Signaturdatei oder ein
Dienstkonto für Firebase Cloud Messaging, passend zu deiner App-Kennung. Verwende für die
Schlüssel Dateien, auf die nur der Betreiber und der Relay-Dienst zugreifen können. Das Relay
startet auch ohne Provider-Schlüssel und zeigt in `/health`, welche Plattformen aktiv sind.

Das [Compose-Beispiel](examples/neopbx-relay.compose.yml) veröffentlicht das Relay nur lokal.
Stelle es über HTTPS mit einem Reverse-Proxy bereit. Alternativ kannst du die
[systemd-Unit](examples/neopbx-relay.service) verwenden und Zertifikat und Schlüssel direkt
angeben. Wähle anschließend in der Telefonanlage Eigenes Relay, gib seine HTTPS-Adresse ein
und registriere den Server. Bei geschlossener Registrierung brauchst du den Registrierungsschlüssel.
Ein Browser verlangt für diese Änderung eine erneute Anmeldung.

Die [englische Dokumentation](push-relay.md) beschreibt die Umgebungsvariablen, das Protokoll,
die Schlüsselrotation und die Schnittstellen der App.
