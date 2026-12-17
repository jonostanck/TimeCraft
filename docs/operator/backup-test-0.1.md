# Backup test 0.1 (on-band checklist)

Builds: `experiments/backup_probe/build.sh` → `dist/TimeCraft_Backup_Test_0.1.face` (face, id 726310990)
and `dist/TimeCraft_Backup_Test_0.1.rpk` (quick app `com.timecraft.backupprobe`, debug-signed).
Plan and meaning of each test: `docs/research/phone-backup-routes.md` §10. Nothing touches the game's save.

1. Install the `.rpk` (Notify if it offers apps; else AstroBox or Gadgetbridge). Result: the app "TC Backup Test" is in the app list. (test 1)
2. Open the app. Photograph all its lines (scroll). (tests 2-5: write, list, read the face's file, absolute save paths, phone link)
3. Install and select the `.face`. Photograph its lines. (tests 2, 3, 6, 9)
4. Open the app again, then the face again (tap = rerun). Photograph both: now each should see the other's file.
5. Optional (test 9): export the device log with AstroBox and search it for `TCMARK-4729`.
6. Switch back to the TimeCraft face; uninstall the test face and app if wanted.
