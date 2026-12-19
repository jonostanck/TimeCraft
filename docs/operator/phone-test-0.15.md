# Phone test 0.15: experimental Xiaomi sign-in

This Android debug build exposes the existing Xiaomi WebView session flow and
Band 10 key lookup through the TimeCraft companion UI. It has not been tested
against the owner's account or a physical band in this version. Installation,
Bluetooth authentication, backups, settings sync, updates and billing remain
disabled. The retrieved band key is held in process memory only; it is not shown
or saved, and it disappears when the process ends.

Wait until the Xiaomi account's existing block has actually expired. The app
cannot determine when that external block ends. Open **Konto Xiaomi**, choose
the already-paired Band 10, explicitly choose the Mi Fitness server region and
then start sign-in. Complete verification on Xiaomi's page and press Continue.
There is no automatic login or retry. A locally stored 24-hour cooldown starts
when the sign-in page is opened; cancelling or failing also consumes the attempt.
Clearing app data or reinstalling may erase the local cooldown, and changing the
device clock affects it. The cooldown is a conservative prototype safeguard, not
an asserted Xiaomi policy.

The result reports only status or a bounded diagnostic category. If it fails,
report the stage and error category; do not share passwords, one-time codes,
account or device identifiers, cookies, tokens, keys or raw server responses.
Successful key retrieval does not prove that the band accepts it or that a file
can be installed. Cloud parser changes from 0.8 remain unverified against the
real account and response.
