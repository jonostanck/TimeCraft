# Phone test 0.7 — cloud-key diagnostics

The 0.5 build found the paired Band 10 and returned from the Xiaomi login screen,
but it reported all subsequent failures as one generic message. That observation
does not identify the failing request or show that the cloud session was valid.

Install `dist/TimeCraft_Phone_Test_0.7.apk` over the previous debug build. Use
**Pobierz klucz z konta Xiaomi**, complete Xiaomi's login and enter the one-time
code only on Xiaomi's page. Do not reset or unbind the band.

After **Kontynuuj**, if the key lookup fails, report the line beginning
`Nie udało się pobrać klucza. Etap:`. The fixed diagnostic labels indicate the
step, a failure category and possibly an HTTP status or presence/absence flags.
They do not contain the account ID, MAC address, key, password, code, cookies,
full URLs, server body, or exception text. If any other line or screenshot
contains those secrets, do not share it. The Xiaomi page diagnostic line from
0.6 remains present.

This build is a diagnostic aid, not a confirmed fix or a production installer.
Unit tests use synthetic responses and do not verify Xiaomi or the physical band.
