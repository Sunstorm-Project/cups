# Solaris 7 SPARC testing

The CUPS 2.4.19 SVR4 package and its ten dependency packages installed with `pkgadd` in an isolated Solaris 7 SPARC root under QEMU. The installed `cups-config --version` reported 2.4.19. The scheduler started on loopback, and the packaged `lpstat -r` reported that it was running.

The packaged `ipptool` submitted a 64,815-byte PDF to the scheduler. The socket backend delivered it to a capture listener. All three IPP checks passed, the job reached the completed state, and the captured bytes matched the input. Both files had SHA-256 `ee738c8e1141bc773d4b51c91ad6760380a2eb5e3be22dbdaedca66bfa9cf4f1`.

The file-backed queue reported completion without producing the expected file.

On a physical SPARCstation 4, the released SPARC client and libcups ran from a temporary directory. The client submitted one labeled PCL page by IPP directly to a Brother HL-3170CDW. The printer accepted the job and reported it completed. This test covered direct client printing. The operator confirmed that the physical page printed.

The SPARCstation also submitted a full Letter page of six Solaris CDE backdrop patterns to the same printer. A Mac rendered the page as 600 dpi color PCL XL. The released SPARC client sent it over IPP, and the printer reported the job completed. The operator inspected the printed sheet and confirmed the graphics looked correct.
