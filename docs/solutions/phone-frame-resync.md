# Phone probe: recovery after a damaged frame

After a checksum failure, payload bytes can look like a frame header with a
length of 65535. Waiting for that apparent frame indefinitely prevents the
reader from delivering a valid frame already following it. While recovering,
the reader searches beyond incomplete candidates for a complete frame with a
valid checksum and retains incomplete candidates across reads. Normal framing
still waits for the full advertised length before searching inside a payload.

The protocol has no protected header, so after corruption an accidental valid
frame inside the damaged data cannot be ruled out. A valid checksum establishes
framing, not authenticity. The unit test covers a fragmented stream with a bad
checksum and a false long header; this recovery has not been tested on a band.
