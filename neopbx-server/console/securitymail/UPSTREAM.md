# Where this comes from

NeoDesk's `neodesk-server/console/securitymail` and the browser notice of
`neodesk-server/console/routes/auth/browser.go`, at commit 48f6d3f3d.

What changed:

- The notices write their mail into the queue in the transaction of the change instead of sending
  in the background, so a notice is neither lost on a restart nor sent for a change that was rolled
  back.
- The same package writes the welcome, password link and password reset mails.
- One switch per notice is stored with the mail settings; NeoDesk keeps four server_config rows.
- Left out: the notices about the email address changing, recovery codes used up, SAML password
  sign-in and the people module's language guess from the last sign-in.
- The browser cookie is `neopbx_browser`; the first sign-in of an account sends no notice.
