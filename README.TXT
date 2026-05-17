                       AHCI CD/DVD DOS DRIVER

                             Version 2.0

                              2026-04-28

                       Copyright (C) 2018-2019
                          By Rudolph R. Loew

                    Optimizations & Enhancements
                          By PluMGMK, 2026
                             
                             

The AHCI CD/DVD DOS Driver provides support for Optical Drives (CD, DVD or
Blu-Ray) in DOS when using active AHCI Disk Drive Controllers.

This Driver can be added to a Windows or other DOS based Installation CD to
support Installation on Computers in AHCI Mode.



REQUIREMENTS

DOS
MSCDEX.EXE (part of DOS) or alternative
AHCI capable Motherboard and/or Card(s).



CONTENTS

AHCICDA.SYS     AHCI CD/DVD Driver with Audio Support
README.TXT      This File



USAGE

This Driver a standard DOS Driver and performs similarly to standard CD
Drivers such as OAKCDROM (Legacy Mode) or GCDROM (Native Mode).

The Driver is loaded by a DEVICEHIGH= or DEVICE= Entry in an A:\CONFIG.SYS or
C:\CONFIG.SYS File. MSCDEX is linked to it through a common Device Name
usually through an A:\AUTOEXEC.BAT or C:\AUTOEXEC.BAT File.

The C: Drive is used for most Installations using a Hard Drive.
The A: Drive would be used for a Floppy Disk or some USB Boot Devices.
If the Driver is being added to a Windows Installation Disk, it would be
placed in the Emulated Floppy Boot Section and would be accessed via A:.


A Drive Letter is then assigned by MSCDEX which can be used to access the CD,
DVD or Blu-Ray.

AHCICDA has not been tested with alternative Drivers such as SHSUCDX.



INSTALLATION

Place the AHCICDA.SYS File in a known accessible place such as the root
folder of the A: or C: Drive.

Edit the appropriate CONFIG.SYS File and add the following line after the
other DEVICEHIGH= or DEVICE= Lines:

DEVICEHIGH=<path>AHCICDA.SYS /D:name [/C:#]

or

DEVICE=<path>AHCICDA.SYS /D:Devname [/C:#]

<path> is the Path to the File. Only required if the File is not in the Root
of the same Drive.

Devname is the Driver Name that will be used later by MSCDEX. Standard
practice is to use OEMCD001. If you have other DOS CD Drivers that might also
get loaded, use a different Devname such as OEMCD002. Devname is not case
sensitive.

[/C:#] is an optional argument to specify a particular AHCI Controller if
there are more than one. If omitted, the first one will be used (same as
using /C:0). # is the Controller number and is a single digit from 0 thru 9. 
The first Controller is Number 0, the next is Number 1 etc.

Edit the appropriate AUTOEXEC.BAT File.

If there is an existing MSCDEX (or alternative) entry, edit or add the
Devname specified with AHCICDA.SYS.

ex. MSCDEX /D:OEMCD001 /D:OEMCD002 <other options>

If not, enter the following line before any commands that need access to the
CD, otherwise the end, as follows:

<path>MSCDEX /D:Devname <other options>

<path> is the Path to the File. Only required if the File is not in the Root
of the same Drive.

Devname is the Driver Name that was specified by AHCICDA.SYS.
Devname is not case sensitive.

Other Options may be specified such as starting Drive Letter. See MSCDEX
Documentation for further information.



WINDOWS INSTALLATION CD

If you are adding the AHCICDA.SYS Driver to a Windows 95, 98, 98SE, or ME
Installation CD, do the following:

1. Extract the 1.44MB Boot Image from the CD.
2. Extract the Files from the Boot Image, or raw copy the Boot Image to a
   Floppy Disk.
3. Copy the AHCICDA.SYS File to the Folder or Floppy holding the Files.
4. Edit the CONFIG.SYS and AUTOEXEC.BAT as described above where there are
   other DOS CD Drivers present.
5. Rebuild the Boot Image.
6. Burn a new CD using the Boot Image and the rest of the Windows
   Installation CD, plus my Windows 95/98/98SE/ME Drivers if purchased.

You will need CD burning and manipulation tools to do this.



WINDOWS 95, 98, 98SE and ME

You can use the AHCI CD/DVD DOS Driver to support Optical Drives in Windows
using the methods described above but performance will be limited as you
will be running the Optical Drive in "Compatibility Mode".

If you want full performance for the Optical Drive(s) and any Hard Drives
also connected to the AHCI Controller, you will need to purchase my Windows
95/98/98SE/ME AHCI Driver Package (see below).



LIMITATIONS

AHCICDA.SYS will not work with BIOSes that do not activate the AHCI Protocol
when set to AHCI Mode. Contact Author for further information.

Only DMA-mode data transfer is supported, which shouldn't be a problem for
SATA devices, but may cause hangs or inconsistent behaviour when using very
old PIO-only IDE devices via a SATA-IDE adapter.

Not tested with MSCDEX alternatives or with FREEDOS.

Do not use with the AHCI.SYS Driver from HP or Intel.



RELATED PRODUCTS

Windows 95/98/98SE/ME AHCI Driver.

This Driver provides support for AHCI Controllers to Windows 95, 98, 98SE,
and ME. This eliminates "Compatibility Mode" operation for Hard Drives and
Optical Drives connected to AHCI Controllers. Performance is significantly
increased and stability in improved.

It is best to download the patched version from the "ahci.zip" link here:
http://sweetlow.orgfree.com/download/



PluM - A NOTE ON MY WORKFLOW

This is the first project I've worked on using Git running directly on
Windows 98! How did I do that? Well, first I got cygwin-legacy, from:
http://www.crouchingtigerhiddenfruitbat.org/cygwin/timemachine.html
Note that as well as the "-X" option, I needed to pass "-O" to the setup
program, otherwise it would hang trying to download the mirrors list.

Unfortunately, simply installing git from the cygwin repo wasn't good
enough, because several commands (including "commit") would just crash
with an "mmap failed" message. I needed to download the source package
(also using the setup program), extract it and apply the patches, and
compile it myself with the NO_MMAP option.

To compile it, I needed to install the "binutils", "make" and "gcc4"
packages in cygwin, and then I ran this command in bash, in the source
directory of git itself:

/usr/bin/make prefix=/usr NO_MMAP=1 CC=gcc-4

This generated a git.exe file, and accompanying DLLs, which worked!

That said, I didn't attempt to set up pushing to GitHub - for that I just
reboot into Linux and run "git remote" and "git push" commands from the
repo directory!



QUESTIONS AND COMMENTS

Please direct any questions or comments about the Program or the
Documentation to PluMGMK, by raising an issue on the GitHub repo.
