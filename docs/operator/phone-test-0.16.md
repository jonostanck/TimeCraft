# Phone test 0.16: Xiaomi account attempt limit

This version replaces the one-attempt cooldown in phone test 0.15 with up to
five manually started Xiaomi sign-in attempts in a rolling 24-hour window.
Opening the sign-in page counts even when it is cancelled. The app displays the
number remaining and does not retry automatically. The limit is a local testing
policy, not a claim about Xiaomi's lockout threshold.

An existing 0.15 `last_attempt` is counted as one attempt during the first
24 hours; the remaining four are available after installing over the old build.
The app cannot reconstruct attempts older builds did not record and cannot know
when an existing Xiaomi account block expires. Clearing app data or reinstalling
can remove the local history; changing the clock affects the window.

The account login and band-key lookup remain experimental and have not been
verified on the owner's account in this version. Bluetooth authentication,
file installation, backup and billing remain unavailable. Report only the safe
stage and error category if lookup fails, never passwords, one-time codes,
account or device IDs, tokens, cookies, keys, or raw responses.
