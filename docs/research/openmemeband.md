# OpenMemeBand as an independent Band 10 implementation

Source inspected: [TouchTechClub/openmemeband](https://github.com/TouchTechClub/openmemeband),
commit `9ec34a80d93cffe08bc279eb08b47803f8f566f7`, checked out under
`tmp/ref/openmemeband`. The repository's code is MIT licensed; retain its
copyright and license when copying substantial parts. Other bundled assets have
their own licenses. Its author reports real Band 10 tests; these are not tests
on the TimeCraft owner's device.

- The pure Kotlin `protocol` module covers framing, session/authentication,
  watchfaces, RPK messages, and upload formats. Its Android app implements SPP,
  face/RPK installation and two-way quick-app interconnect. The project's
  `docs/protocol/spec-watchfaces-apps.md` marks those flows confirmed on a Band
  10. Identify the smallest reusable pieces and retain their license; do not
  blindly import its unrelated health and UI features.
- The project's `docs/protocol/pairing-and-auth.md` documents a **non-root Mi
  Fitness log export** containing the `encryptKey` of a previously paired band,
  and says it was confirmed on a Band 10. This could unblock our existing-owner
  test 0.2 B without resetting the band or using a Xiaomi cloud login. The
  export may contain sensitive keys and personal data: keep it private, do not
  put it in logs, the repository or a chat message. It requires Mi Fitness for
  the initial export, so it is a developer/optional migration path, not a
  replacement for the owner's standalone first-run requirement.
- Its transport notes say an ACK carries the sequence of the received frame;
  our probe currently sends the next expected sequence. Resolve this discrepancy
  with source vectors and a regression test before using the probe for uploads;
  no TimeCraft on-band test has established which behavior works.
- OpenMemeBand does not currently bind a fresh band. Its local bind is described
  as unverified, so it does not resolve standalone first-time onboarding.
