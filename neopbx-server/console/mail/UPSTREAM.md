# Where this comes from

NeoDesk's `neodesk-server/console/mail` (with `mail/message` and `mail/smtpwire`) and the SMTP part
of its settings routes, at commit 48f6d3f3d.

What changed:

- Written new. NeoDesk's package reproduces what the old Node console and nodemailer did, byte for
  byte: JavaScript values for the stored settings, nodemailer's MIME layout and SMTP dialogue. None
  of that is here. The message is built with `mime/multipart` and `mime/quotedprintable`, and it
  goes out with `net/smtp`.
- Kept from NeoDesk: the password sealed in the store and never answered, the refusal of
  link-local mail server addresses, the test mail that reports the mail server's refusal, and the
  idea of one transport interface that tests replace.
- New: the queue in the store with retries (NeoDesk sends in the background and forgets a mail on
  a restart), the outbox list, STARTTLS or TLS only (no plain login), the sink for the test stack
  and `mailtest`, an SMTP server inside the test process.
- Left out: alert mails, help request mails, unsubscribe links, mail threads, the environment
  variables `SMTP_*` (the settings live in the console only).
