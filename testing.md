# Solaris 7 SPARC testing

The CUPS 2.4.19 SVR4 package and its ten dependency packages installed with `pkgadd` in an isolated Solaris 7 SPARC root under QEMU. The installed `cups-config --version` reported 2.4.19. The scheduler started on loopback, and the packaged `lpstat -r` reported that it was running.

The packaged `ipptool` submitted a 64,815-byte PDF to the scheduler. The socket backend delivered it to a capture listener. All three IPP checks passed, the job reached the completed state, and the captured bytes matched the input. Both files had SHA-256 `ee738c8e1141bc773d4b51c91ad6760380a2eb5e3be22dbdaedca66bfa9cf4f1`.

The file-backed queue reported completion without producing the expected file. Physical printer output remains untested.
