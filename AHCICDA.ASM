        .model tiny
	.586p

; constants
SATA_SIG_ATAPI		EQU 0EB140101H
SATACAP_ID		EQU 12H

COOKED_SECTOR_SIZE	EQU 800H	; 2048 bytes
RAW_SECTOR_SIZE		EQU 930H
SUBCHAN_SIZE		EQU 60H		; 96 bytes of subchan data per sector

ATA_SOFTRESET_CMD	EQU 008H	; ATAPI Soft Reset is an ATA command!
ATA_PACKET_CMD		EQU 0A0H
ATA_FEATURE_DMA		EQU 1

TNO_LEADOUT		EQU 0AAH	; track number identifying leadout

HBA_PxCMD_ST		EQU 0001H	; start
HBA_PxCMD_CLO		EQU 0008H	; command list override
HBA_PxCMD_FRE		EQU 0010H	; FIS receive enable
HBA_PxCMD_FR		EQU 4000H	; FIS receive running
HBA_PxCMD_CR		EQU 8000H	; command list running

HBA_PxIS_TFES		EQU 1 SHL 30	; task file error status

FIS_TYPE_REG_H2D	EQU 027H	; Register FIS - host to device
FIS_TYPE_REG_D2H	EQU 034H	; Register FIS - device to host
FIS_TYPE_DMA_ACT	EQU 039H	; DMA activate FIS - device to host
FIS_TYPE_DMA_SETUP	EQU 041H	; DMA setup FIS - bidirectional
FIS_TYPE_DATA		EQU 046H	; Data FIS - bidirectional
FIS_TYPE_BIST		EQU 058H	; BIST activate FIS - bidirectional
FIS_TYPE_PIO_SETUP	EQU 05FH	; PIO setup FIS - device to host
FIS_TYPE_DEV_BITS	EQU 0A1H	; Set device bits FIS - device to host

; FIS size in DWORDs
FIS_SIZE_REG_H2D	EQU (SIZE FIS_REG_H2D) SHR 2

ATAPI_REQUEST_SENSE	EQU 003H	; request sense information
ATAPI_START_STOP	EQU 01BH	; start / stop / eject / load medium
ATAPI_PREVENT_REMOVAL	EQU 01EH	; prevent / allow media removal
ATAPI_CDROM_CAPACITY	EQU 025H	; read CD-ROM capacity
ATAPI_READ		EQU 028H	; read "user data" of sectors
ATAPI_SEEK		EQU 02BH
ATAPI_READ_SUBCHAN	EQU 042H	; read sub-channel info
ATAPI_READ_TOC		EQU 043H
ATAPI_PLAY_AUDIO	EQU 045H
ATAPI_GET_EVTSTAT_NOTIF	EQU 04AH	; get event status notification
ATAPI_PAUSE_RESM	EQU 04BH
ATAPI_STOP_PLAY		EQU 04EH
ATAPI_MODE_SENSE	EQU 05AH
ATAPI_READ_CD		EQU 0BEH	; read CD-ROM sector(s)

ATAPI_SUBCHAN_MSF_BIT	EQU 1		; BIT 1 => use MSF format
ATAPI_SUBCHAN_MSF	EQU 1 SHL ATAPI_SUBCHAN_MSF_BIT
ATAPI_SUBCHAN_SUBQ	EQU 40H
SUBCHAN_FORMAT_CURPOS	EQU 01H
SUBCHAN_FORMAT_CATNO	EQU 02H
SUBCHAN_FORMAT_ISRC	EQU 03H

AUDSTAT			EQU 10H		; bit set if ASCQ field contains AUDSTAT
AUDSTAT_PLAYING		EQU 11H
AUDSTAT_PAUSED		EQU 12H
AUDSTAT_FINISHED	EQU 13H
AUDSTAT_ERROR		EQU 14H
AUDSTAT_NONE		EQU 15H

ATAPI_EVTSTAT_PMGMT	EQU 04H		; power management class events
ATAPI_EVTSTAT_MEDSTAT	EQU 10H		; media status class events
ATAPI_EVTSTAT_DEVBUSY	EQU 40H		; device busy class events
ATAPI_MEDSTAT_NOEVENT	EQU 0		; media status unchanged
ATAPI_MEDSTAT_EJECTREQ	EQU 1		; user has pressed eject button
ATAPI_MEDSTAT_NEWMEDIA	EQU 2		; new media received, ready to access
ATAPI_MEDSTAT_REMOVAL	EQU 3		; media has been removed

ATAPI_PGCODE_CAP_MECHST	EQU 2AH		; capabilities & mechanical status
ATAPI_MEDTYPE_DOOROPEN	EQU 71H		; no media, the drive door is open!

; values for expected sector type for READ / PLAY CD commands
SECTYPE_AUDIO		EQU 04H
SECTYPE_MODE1		EQU 08H
SECTYPE_MODE2		EQU 0CH
SECTYPE_MODE2_FORM1	EQU 10H
SECTYPE_MODE2_FORM2	EQU 14H

; return code bitfields for DOS driver
STATUS_ERROR		EQU 8000H
STATUS_BUSY		EQU 0200H	; basically means audio playing
STATUS_DONE		EQU 0100H
STATUS_ERRCODE_FLD	EQU 00FFH	; lower byte is the error code
; error codes
ERR_WRITE_PROTECT	EQU 00H		; write-protect violation
ERR_UNKNOWN_UNIT	EQU 01H
ERR_NOT_READY		EQU 02H
ERR_UNKNOWN_CMD		EQU 03H
ERR_CRC			EQU 04H
ERR_BAD_STRUC_LEN	EQU 05H
ERR_SEEK		EQU 06H
ERR_UNKNOWN_MEDIA	EQU 07H
ERR_SECTOR_NOTFOUND	EQU 08H
ERR_WRITE_FAULT		EQU 0AH
ERR_READ_FAULT		EQU 0BH
ERR_GENERAL		EQU 0CH
ERR_DISC_CHANGE		EQU 0FH		; invalid disc change (huh?)

; structures
SATACAP	STRUC	; SATA capability registers in PCI config space
	CID	DB SATACAP_ID
	NEXT	DB ?
	REV	DB ?	; upper nibble = maj rev, lower = min rev
		DB ?
	BARINFO	DD ?
SATACAP	ENDS

HBA_MEM	STRUC
	CAP	DD ?	; host capability
	GHC	DD ?	; global host control
	IS	DD ?	; interrupt status
	PI	DD ?	; port implemented
	VS	DD ?	; version
	CCC_CTL	DD ?	; command completion coalescing control
	CCC_PTS	DD ?	; command completion coalescing ports
	EM_LOC	DD ?	; enclosure management location
	EM_CTL	DD ?	; enclosure management control
	CAP2	DD ?	; host capabilities extended
	BOHC	DD ?	; BIOS/OS handoff control and status
	RSV	DB (0A0h - 2Ch) DUP (?)
	VENDOR	DB (100h - 0A0h) DUP (?)
	PORTS	DB ?
HBA_MEM	ENDS

HBA_PRT	STRUC
	CLB	DQ ?	; command list base address, kiB-aligned
	FB	DQ ?	; FIS base address, 256-byte-aligned
	IS	DD ?	; interrupt status
	IE	DD ?	; interrupt enable
	CMD	DD ?	; command and status
	RSV0	DD ?
	TFD	DD ?	; task file data
	SIG	DD ?	; signature
	SSTS	DD ?	; SATA status
	SCTL	DD ?	; SATA control
	SERR	DD ?	; SATA error
	SACT	DD ?	; SATA active
	CI	DD ?	; command issue
	SNTF	DD ?	; SATA notification
	FBS	DD ?	; FIS-based switch control
	RSV1	DD 11 DUP (?)
	VENDOR	DD 4 DUP (?) 
HBA_PRT	ENDS

CMD_HDR	STRUC
	CFL_AWP	DB ?	; first byte is four fields in one
	RBC_PRT	DB ?	; likewise second byte
	PRDTL	DW ?	; PRDT length in entries
	PRDBC	DD ?	; PRD byte count transferred
	CTBA	DQ ?	; command table descriptor base address
	RSV1	DD 4 DUP (?)
CMD_HDR	ENDS

FIS_REG_H2D	STRUC
	FISTYPE	DB FIS_TYPE_REG_H2D
	PMP_C	DB ?	; port multiplier port, upper bit = command (vs control)
	COMMAND	DB ?
	FEAT_L	DB ?	; low byte of feature reg
	LBAL_DV	DD ?	; lower three bytes of LBA, and device reg
	LBAH_FH	DD ?	; upper three bytes of LBA, and upper of feature reg
	COUNT	DW ?
	ICC	DB ?	; isochronous command completion
	CONTROL	DB ?
	RSV1	DD ?
FIS_REG_H2D	ENDS

PRDT_ENTRY	STRUC
	DBA	DQ ?	; data base address
	RSV0	DD ?
	DBC_I	DD ?	; data byte count
PRDT_ENTRY	ENDS

CMD_TBL_HDR	STRUC	; size is 128 bytes, base should be 128-byte-aligned
	CFIS	FIS_REG_H2D <?>	; command FIS
		DD (16 - FIS_SIZE_REG_H2D) DUP (0)
	ACMD	DB 16 DUP (?)	; ATAPI command
	RSV	DB 48 DUP (?)
CMD_TBL_HDR	ENDS

; Here's the thing: we're using command table locations provided by the BIOS.
; We don't know much about how they're organized in memory, but we do know that
; each one has to start on an 80H-byte boundary. That means their packing in
; memory must leave at least enough space for this many PRDT entries:
; (You'll find that the number is sixteen, which is plenty!)
PRDT_SIZE	EQU ((SIZE CMD_TBL_HDR + 80H) AND (NOT 0FH)) / (SIZE PRDT_ENTRY)

CMD_TBL		STRUC
	HDR	CMD_TBL_HDR <?>
	PRDT	PRDT_ENTRY PRDT_SIZE DUP (<?>)
CMD_TBL		ENDS

EDDS_ENTRY	STRUC
	RADDX	DD ?
	RSIZE	DD ?
EDDS_ENTRY	ENDS

EXT_DMA_DESC	STRUC
	RSIZE	DD ?
	ROFF	DD ?
	RSEG	DD ?
	NAVAIL	DW ?	; number of entries available in structure
	NUSED	DW ?	; number of entries used (filled in by INT 4BH call)
	REGIONS	EDDS_ENTRY PRDT_SIZE DUP (<?>)
EXT_DMA_DESC	ENDS

ATAPI_START_STOP_CMD	STRUC
	OPCODE	DB ATAPI_START_STOP
	IMMED	DB ?
		DW ?
	S_LOEJ	DD ?
		DD ?
ATAPI_START_STOP_CMD	ENDS

ATAPI_PREVENT_CMD	STRUC
	OPCODE	DB ATAPI_PREVENT_REMOVAL
		DB 3 DUP (?); padding
	PREVENT	DD ?
		DD ?
ATAPI_PREVENT_CMD	ENDS

ATAPI_READ_CMD		STRUC
	OPCODE	DB ATAPI_READ
		DB ?
	LBA_BE	DD ?	; BIG-ENDIAN logical block address
		DB ?
	LEN_BE	DW ?	; BIG-ENDIAN transfer length in sectors
		DB 3 DUP (?); padding
ATAPI_READ_CMD		ENDS

ATAPI_SEEK_CMD		STRUC
	OPCODE	DB ATAPI_SEEK
		DB ?
	LBA_BE	DD ?	; BIG-ENDIAN logical block address
		DB 6 DUP (?); padding
ATAPI_SEEK_CMD		ENDS

ATAPI_READ_SUBCHAN_CMD	STRUC
	OPCODE	DB ATAPI_READ_SUBCHAN
	MSF	DB ?	; 0 = HSG, 2 = RedBook
	SUBQ	DB ?	; 0 = header only, 40H = include Q subchannel data
	FORMAT	DB ?
		DW 0	; reserved
	TNO	DB ?	; ATAPI spec says "Track Number", probably a misprint
	ALLOCLH	DB ?	; BIG-ENDIAN allocation length - high byte
	ALLOCLL	DB ?	; BIG-ENDIAN allocation length - low byte
		DB 3 DUP (0)
ATAPI_READ_SUBCHAN_CMD	ENDS

ATAPI_SUBCHAN_HDR	STRUC
		DB 0	; reserved
	AUDSTAT	DB ?	; audio status
	DATALEN	DW ?	; BIG-ENDIAN
ATAPI_SUBCHAN_HDR	ENDS

SUBCHAN_CURPOS_DATA	STRUC
	HDR	ATAPI_SUBCHAN_HDR <?>
	FORMAT	DB SUBCHAN_FORMAT_CURPOS
	CTLADR	DB ?
	TNO	DB ?	; track number
	INO	DB ?	; index number
	APOS	DD ?	; BIG-ENDIAN absolute head position
	RPOS	DD ?	; BIG-ENDIAN track-relative head position
SUBCHAN_CURPOS_DATA	ENDS

SUBCHAN_CATNO_DATA	STRUC
	HDR	ATAPI_SUBCHAN_HDR <?>
	FORMAT	DB SUBCHAN_FORMAT_CATNO
		DB 3 DUP (0)
	MCVAL	DB ?	; non-zero to indicate data is valid
	UPC	DB 13 DUP (?)
		DB 0
	AFRAME	DB ?
SUBCHAN_CATNO_DATA	ENDS

SUBCHAN_ISRC_DATA	STRUC
	HDR	ATAPI_SUBCHAN_HDR <?>
	FORMAT	DB SUBCHAN_FORMAT_ISRC
	CTLADR	DB ?
		DW 0	; reserved
	TCVAL	DB ?	; non-zero to indicate data is valid
	ISRC	DB 15 DUP (?)
SUBCHAN_ISRC_DATA	ENDS

ATAPI_READ_TOC_CMD	STRUC
	OPCODE	DB ATAPI_READ_TOC
	MSF	DB ?	; 0 = HSG, 2 = RedBook
	FORMAT	DB ?
		DB 3 DUP (0)
	TNO	DB ?	; Track Number
	ALLOCLH	DB ?	; BIG-ENDIAN allocation length - high byte
	ALLOCLL	DB ?	; BIG-ENDIAN allocation length - low byte
		DB 3 DUP (0)
ATAPI_READ_TOC_CMD	ENDS

ATAPI_TOC_HDR	STRUC
	TOCLEN	DW ?	; BIG-ENDIAN
	LTNO	DB ?	; lowest track number
	HTNO	DB ?	; highest track number
ATAPI_TOC_HDR	ENDS

ATAPI_TOC_TRACK	STRUC
		DB 0	; reserved
	CTLADR	DB ?
	TNO	DB ?	; track number
		DB 0	; reserved
	ADDRESS	DD ?
ATAPI_TOC_TRACK	ENDS

ATAPI_TOC_DATA	STRUC
	HDR	ATAPI_TOC_HDR <?>
	TRACKS	ATAPI_TOC_TRACK <?>
ATAPI_TOC_DATA	ENDS

ATAPI_CAPACITY_DATA	STRUC
	NUMSEC	DD ?	; BIG-ENDIAN # sectors
	SECSIZE	DD ?	; BIG-ENDIAN size in bytes (always COOKED_SECTOR_SIZE)
ATAPI_CAPACITY_DATA	ENDS

ATAPI_PLAY_AUDIO_CMD	STRUC
	OPCODE	DB ATAPI_PLAY_AUDIO
		DB 0
	LBA_BE	DD ?	; BIG-ENDIAN logical block address
		DB 0
	LEN_BE	DW ?	; BIG-ENDIAN number of sectors to play
		DB 3 DUP (0)
ATAPI_PLAY_AUDIO_CMD	ENDS

ATAPI_PAUSE_RESM_CMD	STRUC
	OPCODE	DB ATAPI_PAUSE_RESM
		DB 7 DUP (0)
	RESUME	DB ?	; 1 for resume, 0 for pause
		DB 3 DUP (0)
ATAPI_PAUSE_RESM_CMD	ENDS

ATAPI_READ_CD_CMD	STRUC
	OPCODE	DB ATAPI_READ_CD
	SECTYPE	DB ?
	LBA_BE	DD ?	; BIG-ENDIAN logical block address
	LEN_BE	DB 3 DUP (?); BIG-ENDIAN transfer length in sectors
	FLAGS	DB ?
	DATASEL	DB ?	; sub-channel data selection
		DB 0
ATAPI_READ_CD_CMD	ENDS

ATAPI_REQUEST_SENSE_CMD	STRUC
	OPCODE	DB ATAPI_REQUEST_SENSE
	LUN	DB ?	; Logical Unit field
		DW ?	; reserved
	ALLOCL	DB ?	; allocation length
	LFNV	DB ?	; link / flag / vendor
		DW 3 DUP (?); padding
ATAPI_REQUEST_SENSE_CMD	ENDS

ATAPI_REQSEN_DATA	STRUC
	ERR_VAL	DB ?	; error code / valid bit
	SEGNUM	DB ?
	SKEY_IL	DB ?	; sense key / illegal length indicator bit
	INFO	DD ?
	ADDSLEN	DB ?	; additional sense length
	CMDSPEC	DD ?	; command-specific info
	ASC	DB ?	; additional sense code
	ASCQ	DB ?	; additional sense code qualifier
	FRUC	DB ?	; field-replaceable unit code
	SKSV	DB ?	; sense key specific
	FLDPTR	DW ?	; BIG-ENDIAN field pointer
	; may be additional info, but we don't request or use it
ATAPI_REQSEN_DATA	ENDS

ATAPI_EVTSTAT_NOTIF_CMD	STRUC
	OPCODE	DB ATAPI_GET_EVTSTAT_NOTIF
	I_LUN	DB ?	; immediate bit / Logical Unit field
		DW ?	; reserved
	CLREQ	DB ?	; notification class request
		DW ?	; reserved
	LLENH	DB ?	; event list length high byte (big-endian)
	LLENL	DB ?	; event list length low byte (big-endian)
	LFNV	DB ?	; link / flag / NACA / vendor
		DW ?	; padding
ATAPI_EVTSTAT_NOTIF_CMD	ENDS

ATAPI_EVTSTAT_HDR	STRUC
	LEN	DW ?	; BIG-ENDIAN!
	CLASS	DB ?	; MSB = NEA
	CLASSES	DB ?	; supported classes bitfield
ATAPI_EVTSTAT_HDR	ENDS

ATAPI_MEDSTAT_DATA	STRUC
	HDR	ATAPI_EVTSTAT_HDR <?>
	STATUS	DB ?
	PWRSTAT	DB ?
	SLOT1	DB ?	; first applicable slot
	SLOTN	DB ?	; last applicable slot
ATAPI_MEDSTAT_DATA	ENDS

ATAPI_MODE_SENSE_CMD	STRUC
	OPCODE	DB ATAPI_MODE_SENSE
		DB 0	; reserved
	PGCODE	DB ?
		DD 0	; reserved
	ALLOCLH	DB ?	; BIG-ENDIAN allocation length - high byte
	ALLOCLL	DB ?	; BIG-ENDIAN allocation length - low byte
		DB 3 DUP (0)
ATAPI_MODE_SENSE_CMD	ENDS

ATAPI_MODE_HDR		STRUC
	DATALEN	DW ?	; BIG-ENDIAN
	MEDTYPE	DB ?	; medium type
		DB 0	; reserved
		DD 0	; reserved
ATAPI_MODE_HDR		ENDS

ATAPI_CAP_MECHSTAT_PAGE	STRUC
	PGCODE	DB ATAPI_PGCODE_CAP_MECHST
	PGLEN	DB SIZE ATAPI_CAP_MECHSTAT_PAGE
	RDCAPS	DB ?	; types of media that can be read
	WRCAPS	DB ?	; types of media that can be written (we don't care!)
	PLCAPS	DB ?	; playback capabilities
	DATARD	DB ?	; types of data that can be read
	MECH	DB ?	; mechanism info (including locking)
	MISC	DB ?	; separate channel control, changer info
	MAXSPD	DW ?	; BIG-ENDIAN max transfer speed in KB/s
	VOLLVLS	DW ?	; BIG-ENDIAN # volume levels supported
	BUFSIZE	DW ?	; BIG-ENDIAN buffer size supported in KB
	CURSPD	DW ?	; BIG-ENDIAN selected transfer speed in KB/s
		DB ?	; reserved
	DIGOUT	DB ?	; describe format of digital output
		DW ?	; reserved
ATAPI_CAP_MECHSTAT_PAGE	ENDS

ATAPI_CAP_MECHSTAT_RET	STRUC
	HDR	ATAPI_MODE_HDR <?>
	PG	ATAPI_CAP_MECHSTAT_PAGE <?>
ATAPI_CAP_MECHSTAT_RET	ENDS

REQ_HDR		STRUC
	LEN	DB ?
	UNIT	DB ?
	CMDCODE	DB ?
	STATUS	DW ?
		DQ ?	; reserved
REQ_HDR		ENDS

REQ_INIT	STRUC
		REQ_HDR <0>
	UNITS	DB 0
	ENDOFF	DW ?
	ENDSEG	DW ?
	BPBPTR	DD ?
	BDEVNUM	DB 0
REQ_INIT	ENDS

REQ_IOCTL	STRUC
		REQ_HDR <?>
	MEDDESC	DB 0
	ADDRESS	DD ?
	COUNT	DW ?
	START	DW 0
		DD 0
REQ_IOCTL	ENDS

REQ_READL	STRUC
		REQ_HDR <?>
	AMODE	DB ?
	ADDRESS	DD ?
	COUNT	DW ?
	SECTOR	DD ?
	RDMODE	DB ?
	ILSIZE	DB ?
	ILSKIP	DB ?
REQ_READL	ENDS

REQ_PLAY	STRUC
		REQ_HDR <?>
	AMODE	DB ?
	SECTOR	DD ?
	COUNT	DD ?
REQ_PLAY	ENDS

IOCTL_GETHDR	STRUC
	CMDCODE	DB 0
	HDROFF	DW ?
	HDRSEG	DW ?
IOCTL_GETHDR	ENDS

IOCTL_LOCHEAD	STRUC
	CMDCODE	DB 1
	AMODE	DB ?
	HEADLOC	DD ?
IOCTL_LOCHEAD	ENDS

IOCTL_DEVST	STRUC
	CMDCODE	DB 6
	DEVSTAT	DD ?
IOCTL_DEVST	ENDS

IOCTL_SECSIZ	STRUC
	CMDCODE	DB 7
	RDMODE	DB ?
	SECSIZE	DW ?
IOCTL_SECSIZ	ENDS

IOCTL_VOLSIZ	STRUC
	CMDCODE	DB 8
	VOLSIZE	DD ?
IOCTL_VOLSIZ	ENDS

IOCTL_MEDIA	STRUC
	CMDCODE	DB 9
	MEDBYTE	DB ?
IOCTL_MEDIA	ENDS

IOCTL_ADINFO	STRUC	; audio disc info
	CMDCODE	DB 10
	LTNO	DB ?	; lowest track number
	HTNO	DB ?	; highest track number
	LEADOUT	DD ?	; starting point of leadout track
IOCTL_ADINFO	ENDS

IOCTL_ATINFO	STRUC	; audio track info
	CMDCODE	DB 11
	TNO	DB ?	; track number
	ADDRESS	DD ?	; starting point of track
	CTLADR	DB ?
IOCTL_ATINFO	ENDS

IOCTL_QINFO	STRUC
	CMDCODE	DB 12
	CTLADR	DB ?
	TNO	DB ?	; current track number
	POINT	DB ?	; point or index number
	MIN	DB ?	; minutes since start of track
	SEC	DB ?	; seconds since start of track
	FRAME	DB ?	; frames since start of track
		DB 0
	AMIN	DB ?	; minutes since start of disc
	ASEC	DB ?	; seconds since start of disc
	AFRAME	DB ?	; frames since start of disc
IOCTL_QINFO	ENDS

IOCTL_SCINFO	STRUC
	CMDCODE	DB 13
	SECTOR	DD ?	; MSF format
	ADDRESS	DD ?
	COUNT	DD ?
IOCTL_SCINFO	ENDS

IOCTL_UPCEAN	STRUC
	CMDCODE	DB 14
	CTLADR	DB ?
	UPCEAN	DB 7 DUP (?)
	ZERO	DB 0
	AFRAME	DB ?
IOCTL_UPCEAN	ENDS

IOCTL_AUDST	STRUC
	CMDCODE	DB 15
	ASTBITS	DW ?	; bit 0 = paused, all others reserved
	PLAYSEC	DD ?	; sector number for last play, or next resume
	STOPSEC DD ?	; sector number at which play is expected to stop
IOCTL_AUDST	ENDS

IOCTL_LOCKDR	STRUC
	CMDCODE	DB 1
	DOLOCK	DB ?	; 1 = lock, 0 = unlock, anything else = error
IOCTL_LOCKDR	ENDS

; internal structure to keep track of stuff that MSCDEX wants us to, but ATAPI
; doesn't provide for...
CACHED_AUDSTAT	STRUC
	; sector number for last play, or next resume:
	PLAYSEC	DB 3 DUP (?)
		DB 0	; maximum sector is 6DDD0H, so upper byte is zero
	; sector number at which play is expected to stop:
	STOPSEC	DB 3 DUP (?)
	AUDSTAT	DB ?	; audio status byte reported by drive
CACHED_AUDSTAT	ENDS

; bitfields
; for BARINFO:
BARLOC	EQU	0Fh	; BAR location in PCI address space, in DWORDS
BAROFST	EQU	0FFFFF0h; offset of index-data pair within BAR, in DWORDS
; possible values for BARLOC
BARLOC0	EQU	0100B	; BAR0
BARLOC1	EQU	0101B	; BAR1
BARLOC2	EQU	0110B	; BAR2
BARLOC3	EQU	0111B	; BAR3
BARLOC4	EQU	1000B	; BAR4
BARLOC5	EQU	1001B	; BAR5
BARHERE	EQU	1111B	; index-data pair is right here in PCI config space
; for GHC:
GHC_AE	EQU	1 SHL 31; BIOS has initialized controller in AHCI mode
; for TFD:
TFD_BSY	EQU	80H	; interface is busy
TFD_DRQ	EQU	08H	; data transfer requested
TFD_ERR	EQU	01H	; error during transfer
; for SSTS:
IPM	EQU	0F00h	; interface power management field
SPD	EQU	00F0h	; current interface speed field
DET	EQU	000Fh	; device detected field
; for CFL_AWP:
CFL_FLD	EQU	1FH	; command FIS length in DWORDS
ISATAPI	EQU	20H	; ATAPI command if flag set
ISWRITE	EQU	40H	; host to device if set, device to host if clear
ISPREF	EQU	80H	; prefetchable
; for RBC_PRT:
RESET	EQU	01H
BIST	EQU	02H
CLRBUSY	EQU	04H
PMP_FLD	EQU	0F0H	; port multiplier port
; for PMP_C:
CMDBIT	EQU	80H	; 1 = command, 0 = control
; for DBC_I:
DBC_I_B	EQU	31	; interrupt on completion of PRDT entry
DBC_INT	EQU	1 SHL DBC_I_B
; for I_LUN:
IMMED	EQU	1
; for SKEY_IL:
SKEY_FD	EQU	0FH	; lower four bits are sense key
ILI	EQU	20H	; illegal length indicator
; for S_LOEJ:
ST_STOP	EQU	01H	; 1 = start/load, 0 = stop/eject
LOEJ	EQU	02H	; we want to load/eject rather than just start/stop
; for ATAPI_READ_CD.FLAGS:
RD_SYNC	EQU	80H	; read synch field
RD_HDR	EQU	40H	; read Mode 1 or Form 1 4-byte header
RD_SHDR	EQU	20H	; read Mode 2 Form 1 or 2 Subheader
RD_USER	EQU	10H	; read User Data (800h bytes for data, 930h for audio)
RD_EDCC	EQU	08H	; read EDC/ECC field
RD_ERRF	EQU	06H	; error flags bitfield
; for PLCAPS:
PLAUDIO	EQU	01H	; can play CD Audio
; for DATARD:
CDDA	EQU	01H	; can read audio data using READ CD packet command
; for MECH:
LOCKST	EQU	02H	; current lock status

; for DEVSTAT:
DOOROPN	EQU	001H
DOORLCK	EQU	002H	; bit set => UNlocked!
RAWREAD	EQU	004H
RDWRITE	EQU	008H	; we will never support this!
AUDIO	EQU	010H
INTERLV	EQU	020H
PREFTCH	EQU	080H
AUDCHAN	EQU	100H	; supports audio channel manipulation
REDBOOK	EQU	200H

CODE    SEGMENT
	ASSUME  CS:CODE
        ORG     0

BASE    DD      -1
        DW      0C800H,STRAT,ENTRY
        DB      '-       '
        DW      0
        DB      0
COUNT   DB      0
        DB      'AHCI CD/DVD DOS Driver',0

STRAT:  MOV     CS:[HDROFF],BX
	MOV     CS:[HDRSEG],ES
        RETF

ENTRY:  CLD
        PUSHAD
	PUSH    DS
	PUSH    ES
	PUSH	FS	; if we have PUSHAD, we also have FS
	PUSH	GS	; if we have PUSHAD, we also have GS
	LDS     BX,DWORD PTR CS:[HDROFF]
	MOV     AL,DS:[BX.REQ_HDR.CMDCODE]
        AND     AL,AL
        JZ      NOUNIT
        MOVZX   EAX,DS:[BX.REQ_HDR.UNIT]
        CMP     AL,CS:[COUNT]
	LEA	EDI,ASTAT[EAX*(SIZE CACHED_AUDSTAT)]
        MOV     AL,ERR_UNKNOWN_UNIT
        JNC     ERRORX
	; if there is a cached audio status that says anything other than
	; "NONE", then it may need an update (audio may have finished playing):
	; set it to zero in that case to mark that an update is needed
	CMP	CS:[DI.CACHED_AUDSTAT.AUDSTAT],AUDSTAT_NONE
	JE	NOUNIT
	MOV	CS:[DI.CACHED_AUDSTAT.AUDSTAT],0
NOUNIT: SUB     AH,AH
	MOV     AL,DS:[BX.REQ_HDR.CMDCODE]
        ADD     AL,AL
        JC      HIGHV
        CMP     AL,TOT_LOVEC
        JNC     UNKCMD
	MOV     SI,OFFSET VECTOR
LOWVEC: ADD     SI,AX
        JMP     WORD PTR CS:[SI]
HIGHV:  CMP     AL,TOT_HIVEC
        JNC     UNKCMD
        MOV     SI,OFFSET VECT2
        JMP     LOWVEC
	; Pointers passed through to command functions:
	; DS:BX -> request header: needs to stay valid at least until SETUP call
	; CS:DI -> cached audio status: needs to stay valid right through EXIT

NREADY:	MOV	AL,ERR_NOT_READY
	JMP	ERRORX
UNKCMD: MOV     AL,ERR_UNKNOWN_CMD
ERRORX: MOV     AH,HIGH (STATUS_ERROR OR STATUS_DONE)
        STC
        JMP     EXIT1
EXIT:   MOV     AX,STATUS_DONE
        CLC
EXIT1:  LDS     BX,DWORD PTR CS:[HDROFF]
	; if audio is playing, set busy bit too
	PUSHF
	TEST	DI,DI		; if no unit, nothing to check
	JZ	@F
	CALL	CHKASTAT
	JNC	@F
	OR	AH,HIGH STATUS_BUSY
@@:     MOV     DS:[BX.REQ_HDR.STATUS],AX
	POPF
	POP	GS
	POP	FS
	POP     ES
	POP     DS
	MOV	BP,SP
	MOV	[BP+7*4],AX	; replace "PUSHAD" AX with current one
        POPAD
        RETF

IOCTLO: MOV	AH,(TOT_OVEC SHR 1)
        MOV     BP,OFFSET OVEC
	JMP	SHORT IOCTL

IOCTLI: MOV	AH,(TOT_IVEC SHR 1)
        MOV     BP,OFFSET IVEC
IOCTL:  LES     SI,FAR PTR DS:[BX.REQ_IOCTL.ADDRESS]
        MOV     AL,ES:[SI]
        CMP     AL,AH
        JNC     UNKCMD
	ADD     AL,AL
        SUB     AH,AH
        ADD     BP,AX
        JMP     WORD PTR CS:[BP]
	; Pointers passed through to IOCTL functions:
	; DS:BX -> request header: needs to stay valid at least until SETUP call
	; CS:DI -> cached audio status: needs to stay valid right through EXIT
	; ES:SI -> IOCTL request: no particular lifetime constraint

GETHDR: MOV     WORD PTR ES:[SI.IOCTL_GETHDR.HDROFF],OFFSET BASE
        MOV     ES:[SI.IOCTL_GETHDR.HDRSEG],CS
        JMP     EXIT

LOCHEAD:MOVZX	AX,ES:[SI.IOCTL_LOCHEAD.AMODE]
	CMP	AL,1
	JA	UNKCMD
	MOV	AH,SUBCHAN_FORMAT_CURPOS
	CALL	RDSUBCH
        AND     AL,AL
        JNZ     BAD
	MOV	EAX,CS:[CURPBUF.APOS]
	BSWAP	EAX
	MOV     ES:[SI.IOCTL_LOCHEAD.HEADLOC],EAX
	JMP	EXIT

DEVST:  CALL    SETUP
        MOV     GS:[CMD_TBL.HDR.ACMD][ATAPI_MODE_SENSE_CMD.OPCODE],ATAPI_MODE_SENSE
        MOV     GS:[CMD_TBL.HDR.ACMD][ATAPI_MODE_SENSE_CMD.PGCODE],ATAPI_PGCODE_CAP_MECHST
        MOV     ECX,SIZE ATAPI_CAP_MECHSTAT_RET
        MOV     GS:[CMD_TBL.HDR.ACMD][ATAPI_MODE_SENSE_CMD.ALLOCLL],CL
        CALL    REQECX
	MOV	EAX,REDBOOK	; we always support RedBook addressing, in code
	CMP	CS:[MECHBUF.HDR.MEDTYPE],ATAPI_MEDTYPE_DOOROPEN
	JNE	@F
	; supposedly the MEDTYPE field is "reserved obsolete" in newer versions
	; of the spec, in which case we will never report "DOOROPN" - which the
	; old version never did anyway, so that's fine!
	OR	AL,DOOROPN
@@:	TEST	CS:[MECHBUF.PG.MECH],LOCKST
	JNZ	@F
	OR	AL,DOORLCK	; UNlocked
@@:	TEST	CS:[MECHBUF.PG.DATARD],CDDA
	JZ	@F
	OR	AL,RAWREAD
@@:	TEST	CS:[MECHBUF.PG.PLCAPS],PLAUDIO
	JZ	@F
	OR	AL,AUDIO
@@:     MOV     ES:[SI.IOCTL_DEVST.DEVSTAT],EAX
        JMP     EXIT

SECSIZ: LEA     BX,OFFSET SECTAB
	MOVZX	AX,ES:[SI.IOCTL_SECSIZ.RDMODE]
	CMP	AL,1
	JA	UNKCMD
	XLAT
	SHL	AX,4
        MOV     WORD PTR ES:[SI.IOCTL_SECSIZ.SECSIZE],AX
	JMP     EXIT

VOLSIZ: CALL    SETUP
        MOV     GS:[CMD_TBL.HDR.ACMD],ATAPI_CDROM_CAPACITY
	MOV	ECX,SIZE ATAPI_CAPACITY_DATA
        CALL    REQECX
        AND     AL,AL
        JNZ     BAD
	MOV	EAX,CS:[CAPBUF.NUMSEC]
	BSWAP	EAX
	MOV	ES:[SI.IOCTL_VOLSIZ.VOLSIZE],EAX
	JMP	EXIT

MEDIA:
        CALL    SETUP
        MOV     GS:[CMD_TBL.HDR.ACMD][ATAPI_EVTSTAT_NOTIF_CMD.OPCODE],ATAPI_GET_EVTSTAT_NOTIF
        MOV     GS:[CMD_TBL.HDR.ACMD][ATAPI_EVTSTAT_NOTIF_CMD.I_LUN],IMMED
        MOV     GS:[CMD_TBL.HDR.ACMD][ATAPI_EVTSTAT_NOTIF_CMD.CLREQ],ATAPI_EVTSTAT_MEDSTAT
        MOV     ECX,SIZE ATAPI_MEDSTAT_DATA
        MOV     GS:[CMD_TBL.HDR.ACMD][ATAPI_EVTSTAT_NOTIF_CMD.LLENL],CL
        CALL    REQECX
        AND     AL,AL
        JNZ     MEDCHG
        MOV     AX,WORD PTR CS:[STATBUF.STATUS]
        AND     AL,AL
        JNZ     MEDCHG
        TEST    AH,2
        JZ      MEDCHG
        MOV     BYTE PTR ES:[SI.IOCTL_MEDIA.MEDBYTE],1	; media not changed
        JMP     MEDEND
MEDCHG: MOV     BYTE PTR ES:[SI.IOCTL_MEDIA.MEDBYTE],0	; don't know if changed
MEDEND: CALL    REQSEN
        MOV     AL,CS:[SENSBUF.SKEY_IL]
        AND     AL,SKEY_FD
        JZ      EXIT
        MOV     BYTE PTR ES:[SI.IOCTL_MEDIA.MEDBYTE],0	; don't know if changed
        CMP     AL,6					; UNIT ATTENTION
        JZ      MEDEND
        JMP     EXIT

ADINFO:	MOV	AL,TNO_LEADOUT
	CALL	RDTOC
        AND     AL,AL
        JNZ     BAD
	; LTNO & HTNO form a single word together, byte order is correct
	MOV	AX,WORD PTR CS:[TOCBUF.HDR.LTNO]
	MOV	WORD PTR ES:[SI.IOCTL_ADINFO.LTNO],AX
	MOV	EAX,CS:[TOCBUF.TRACKS.ADDRESS]
	BSWAP	EAX
	MOV	ES:[SI.IOCTL_ADINFO.LEADOUT],EAX
	JMP	EXIT

ATINFO:	MOV	AL,ES:[SI.IOCTL_ATINFO.TNO]
	CALL	RDTOC
        AND     AL,AL
        JNZ     BAD
	MOV	AL,CS:[TOCBUF.TRACKS.CTLADR]
	ROR	AL,4	; Swap Control/ADR!
	MOV	ES:[SI.IOCTL_ATINFO.CTLADR],AL
	MOV	EAX,CS:[TOCBUF.TRACKS.ADDRESS]
	BSWAP	EAX
	MOV	ES:[SI.IOCTL_ATINFO.ADDRESS],EAX
	JMP	EXIT

QINFO:	MOV	AX,1 OR (SUBCHAN_FORMAT_CURPOS SHL 8)	; always MSF
	CALL	RDSUBCH
        AND     AL,AL
        JNZ     BAD
	; A little knowledge is a dangerous thing...
	; ATAPI CD-ROM drives do some conversion of the Q-Channel info before
	; sending it to the host, which is generally helpful.
	; They swap the control and ADR nibbles and convert all the BCD numbers.
	; The MSCDEX spec requires the MSF frames to be converted from BCD, so
	; in this case the hardware has already done that for us, we're good.
	; *BUT* the MSCDEX spec requires that Control/ADR, Track Number and
	; Index number be "passed through as they appear on the disc".
	; So for those, we need to *undo* the hardware's helpful conversion :(
	MOV	EAX,DWORD PTR CS:[CURPBUF.CTLADR]
	ROR	AL,4		; SWAP CTL/ADR
	MOV	ES:[SI].IOCTL_QINFO.CTLADR,AL
	SHR	EAX,8		; AL = TRACK, AH = INDEX
	MOV	CL,AH		; SAVE INDEX
	AAM
	SHL	AH,4
	OR	AL,AH
	XCHG	AL,CL		; GET BACK THE INDEX
	AAM
	SHL	AH,4
	OR	AH,AL
	MOV	AL,CL		; GET BACK THE TRACK
	MOV	WORD PTR ES:[SI].IOCTL_QINFO.TNO,AX
	MOV	EAX,CS:[CURPBUF.APOS]
	MOV     ES:[SI.IOCTL_QINFO.AFRAME],AH
	BSWAP	EAX
	MOV     WORD PTR ES:[SI.IOCTL_QINFO.AMIN],AX
	MOV	EAX,CS:[CURPBUF.RPOS]
	BSWAP	EAX
	MOV     DWORD PTR ES:[SI.IOCTL_QINFO.MIN],EAX
        JMP     EXIT

SCINFO:	MOV	EAX,ES:[SI.IOCTL_SCINFO.ADDRESS]
	MOV	CS:[XFERAD],EAX
	MOV	EAX,ES:[SI.IOCTL_SCINFO.SECTOR]
	MOV	ECX,ES:[SI.IOCTL_SCINFO.COUNT]
	CALL	REDBOOK2HSG
	MOV	CS:[SECTOR],EAX
	MOV	CS:[SECCNT],CX
	MOV	AL,2
	JMP	READSU

UPCEAN:	; TODO: test this code
	MOV	AX,SUBCHAN_FORMAT_CATNO SHL 8
	CALL	RDSUBCH
        AND     AL,AL
        JNZ     BAD
	CMP	CS:[UPCBUF.MCVAL],AL	; AL == 0
	MOV	AL,ERR_SECTOR_NOTFOUND
	JZ	ERRORX
	; if we have valid data, then the following fields are implicit:
	MOV	ES:[SI.IOCTL_UPCEAN.CTLADR],SUBCHAN_FORMAT_CATNO
	MOV	WORD PTR ES:[SI.IOCTL_UPCEAN.ZERO],0
	MOV	DX,DI				; stash audio status ptr...
	LEA	DI,[SI.IOCTL_UPCEAN.UPCEAN]
	LEA	SI,[UPCBUF.UPC]
	MOV	CX,SIZE IOCTL_UPCEAN.UPCEAN
	; The drive gives us ASCII numbers, so lower nibble of each one is a
	; binary digit (0-9) and the upper nibble is always 3. MSCDEX wants
	; us to pack the binary digits into seven bytes, with the high-order
	; nibble of each one corresponding to the FIRST digit in each pair
@@:	LODS	WORD PTR CS:[SI]
	SHL	AL,4	; first digit --> upper nibble
	AND	AH,0Fh	; second digit --> lower nibble
	OR	AL,AH	; pack 'em together
	STOSB
	LOOP	@B
	MOV	DI,DX
	JMP	EXIT

AUDST:	CALL	CHKASTAT
	CMP	CL,AUDSTAT_PAUSED
	SETE	AL
	CBW	; AX = 1 if AUDSTAT_PAUSED, 0 otherwise
	MOV	ES:[SI.IOCTL_AUDST.ASTBITS],AX
	MOV	DX,DI				; stash audio status ptr...
	LEA	DI,[SI.IOCTL_AUDST.PLAYSEC]
	MOV	SI,DI
	MOVS	DWORD PTR ES:[DI],CS:[SI]	; move PLAYSEC as DWORD
	MOVS	WORD PTR ES:[DI],CS:[SI]	; move lower WORD of STOPSEC
	MOVS	BYTE PTR ES:[DI],CS:[SI]	; move third BYTE of STOPSEC
	MOV	ES:[DI],AH			; clear upper BYTE of STOPSEC
	MOV	DI,DX
	JMP	EXIT

LDEJECT:; at this point, AX is zero for eject, or 0Ah (i.e. non-zero) for load
	CALL	CHKASTAT
	JC	NREADY
	PUSH	AX
        CALL    SETUP
        MOV     GS:[CMD_TBL.HDR.ACMD][ATAPI_START_STOP_CMD.OPCODE],ATAPI_START_STOP
        MOV     GS:[CMD_TBL.HDR.ACMD][ATAPI_START_STOP_CMD.IMMED],IMMED
        MOV     ECX,LOEJ
	POP	AX
	TEST	AX,AX
	JZ	@F
	OR	CL,ST_STOP			; load iff cmd is non-zero
@@:     MOV     GS:[ATAPI_START_STOP_CMD.S_LOEJ][CMD_TBL.HDR.ACMD],ECX
        MOV     CL,0
        CALL    REQECX
        AND     AL,AL
        JNZ     BAD
	JMP	EXIT

LOCKDR:	MOVZX	AX,ES:[SI.IOCTL_LOCKDR.DOLOCK]
	CMP	AL,1
	JA	UNKCMD
	PUSH	AX
        CALL    SETUP
        MOV     GS:[CMD_TBL.HDR.ACMD][ATAPI_PREVENT_CMD.OPCODE],ATAPI_PREVENT_REMOVAL
	; get lock/unlock from stack
        POP     WORD PTR GS:[CMD_TBL.HDR.ACMD][ATAPI_PREVENT_CMD.PREVENT]
        XOR     ECX,ECX
        CALL    REQECX
        AND     AL,AL
        JNZ     BAD
	JMP	EXIT

DORESET:CALL    SETUP
	; we're not sending an ATAPI packet,
	; nor are we receiving data (via PRDTs)
        MOV     DWORD PTR FS:[CMD_HDR.CFL_AWP],FIS_SIZE_REG_H2D AND CFL_FLD
	; we're sending a SOFTRESET command, which is not a DMA command
	; so use WORD PTR to zero out FEAT_L
	MOV	WORD PTR GS:[CMD_TBL.HDR.CFIS.COMMAND],ATA_SOFTRESET_CMD
        CALL    DOIT
        AND     AL,AL	; will be either zero (i.e. success) or ERROR_GENERAL
        JNZ     ERRORX
	JMP	EXIT

READL:  CALL	CHKASTAT
	JC	NREADY
        CMP     DS:[BX.REQ_READL.AMODE],1
	JA      UNKCMD
        MOV     EAX,DS:[BX.REQ_READL.SECTOR]
	JB	@F	; if AMODE was < 1 (i.e. == 0)
	CALL	REDBOOK2HSG
@@:     MOV     CS:[SECTOR],EAX
        CMP     DS:[BX.REQ_READL.RDMODE],1
        JA      UNKCMD
        MOV     EAX,DS:[BX.REQ_READL.ADDRESS]
        MOV     CS:[XFERAD],EAX
        MOV     AX,DS:[BX.REQ_READL.COUNT]
	TEST	AX,AX
        JZ      DOSEEK
        MOV     CS:[SECCNT],AX
        MOV     AL,DS:[BX.REQ_READL.RDMODE]
READSU: ; here AL = 0 for cooked, 1 for raw, 2 for subchan
	; now decide if we can read directly into dest buffer
	TEST	BYTE PTR CS:[XFERAD],1
	JNZ	READLP	; AHCI can only DMA transfer to WORD-aligned addresses
	; provisionally set up a read packet for the full # sectors
	MOV	CX,CS:[SECCNT]
	CALL	MKRDPKT
	; check if we need to use Virtual DMA Spec
	; NOTE: at this point, the ES:SI IOCTL pointer, if it exists (only for
	; "read subchannel"), will no longer be used, so we don't have to do
	; any PUSH ES when we're using it for VDS stuff
	MOV	AX,40H	; BIOS Data Area
	MOV	ES,AX
	MOV	AL,BYTE PTR ES:[7BH]
	BT	AX,5	; bit indicating VDS support
	JC	@F
	; redirect the PRDT to the linear destination address
	MOVZX	EAX,WORD PTR CS:[XFERAD+0]
	MOVZX	EDX,WORD PTR CS:[XFERAD+2]
	SHL	EDX,4
	ADD	EAX,EDX
        MOV     DWORD PTR GS:[CMD_TBL.PRDT.DBA],EAX
	CALL	REQECX
	TEST	AL,AL
	JNZ	BAD
	JMP	EXIT

@@:	; we need to use VDS - check if we can lock the region
	MOV	CS:[EDDS.RSIZE],ECX
	MOVZX	ECX,WORD PTR CS:[XFERAD+0]
	MOV	CS:[EDDS.ROFF],ECX
	MOVZX	ECX,WORD PTR CS:[XFERAD+2]
	MOV	CS:[EDDS.RSEG],ECX
	MOV	CS:[EDDS.NAVAIL],PRDT_SIZE
	PUSH	DI
	MOV	AX,CS
	MOV	ES,AX
	LEA	DI,OFFSET EDDS
	XOR	DX,DX
	MOV	AX,8105H	; VDS - SCATTER/GATHER LOCK REGION
	INT	4BH
	POP	DI
	; if it failed, we need to fall back to the looping algorithm below
	; (the read packet will be recreated from scratch, which is fine)
	MOV	AX,SI
	JC	READLP
	MOV	AX,GS
	MOV	ES,AX
	MOV	CX,CS:[EDDS.NUSED]
	MOV	FS:[CMD_HDR.PRDTL],CX
	PUSH	DI
	LEA	SI,[EDDS.REGIONS]
	MOV	DI,CMD_TBL.PRDT
@@:	MOVS	DWORD PTR ES:[DI.PRDT_ENTRY.DBA],CS:[SI.EDDS_ENTRY.RADDX]
	XOR	EAX,EAX
	STOSD	; zero upper DWORD of DBA
	STOSD	; zero RSV0
	; we've moved forward four bytes on SI and 12 bytes on DI, so writing
	; the offsets like this assembles correctly, and makes it a bit clearer
	; what we're doing...
	LODS	CS:[SI.EDDS_ENTRY.RSIZE-4]
	DEC	EAX			; # bytes - 1
	STOS	ES:[DI.PRDT_ENTRY.DBC_I-12]
	LOOP	@B
	; set interrupt flag on the last entry
        OR      BYTE PTR ES:[DI.PRDT_ENTRY.DBC_I+3-(SIZE PRDT_ENTRY)],(1 SHL (DBC_I_B - 3*8))
	CALL	DOIT
	TEST	AL,AL
	PUSHF
	MOV	AX,CS
	MOV	ES,AX
	LEA	DI,OFFSET EDDS
	XOR	DX,DX
	MOV	AX,8106H	; VDS - SCATTER/GATHER UNLOCK REGION
	INT	4BH
	POPF
	POP	DI
	JNZ	BAD
	JMP	EXIT

READLP: MOV	CX,1	; one sector at a time!
	CALL	MKRDPKT
        CALL    REQECX
        AND     AL,AL
        JZ      GOOD
BAD:    CALL    REQSEN
        AND     AL,AL	; will be either zero (i.e. success) or ERROR_GENERAL
        JNZ     ERRORX
        MOV     AL,CS:[SENSBUF.SKEY_IL]
        AND     AL,SKEY_FD
        PUSH    CS
        POP     DS
        LEA     BX,OFFSET ERRTAB
        XLAT
        JMP     ERRORX

GOOD:   MOVZX	AX,CS:SECTAB[SI]
        MOV     CX,AX
	SHL	CX,2				; paras to DWORDs
	MOV	DX,DI				; stash audio status ptr...
        LES     DI,CS:[XFERAD]
        ADD     WORD PTR CS:[XFERAD+2],AX	; ready for next sector
	MOV	AX,SI
        LEA     SI,SECBUF
        REP     MOVS DWORD PTR ES:[DI],CS:[SI]
        INC     DWORD PTR CS:[SECTOR]
        DEC     WORD PTR CS:[SECCNT]
	MOV	DI,DX
        JZ      EXIT
        JMP     READLP

MKRDPKT:; set up a "read" packet and determine the number of bytes to be read
	; ENTRY:
	; * AL = 0 for cooked, 1 for raw, 2 for subchan
	; * CX = number of sectors to read
	; RETURNS:
	; * ECX = number of bytes that will be read if command is exec'ed
	; * SI = zero-extended AL from entry
        MOVZX   SI,AL
	PUSH	CX
	CALL    SETUP
	POP	CX
	MOV	AL,CS:CMDTAB[SI]
        MOV     GS:[CMD_TBL.HDR.ACMD][ATAPI_READ_CMD.OPCODE],AL
        MOV     EAX,CS:[SECTOR]
	BSWAP	EAX
        MOV     GS:[ATAPI_READ_CMD.LBA_BE][CMD_TBL.HDR.ACMD],EAX
        MOV     BYTE PTR GS:[CMD_TBL.HDR.ACMD][ATAPI_READ_CMD.LEN_BE+0],CH
        MOV     BYTE PTR GS:[CMD_TBL.HDR.ACMD][ATAPI_READ_CMD.LEN_BE+1],CL
	CMP	SI,1	; raw read?
	JB	FLSET	; cooked --> no extra info
	JA	SCHONLY
	; for raw read, include absolutely everything:
	MOV	GS:[CMD_TBL.HDR.ACMD][ATAPI_READ_CD_CMD.FLAGS],RD_SYNC OR RD_HDR OR RD_SHDR OR RD_USER OR RD_EDCC
	JMP	FLSET
SCHONLY:; select R-W subchannel data only, leave FLAGS zero so no other data
	; gets transferred
	MOV	GS:[CMD_TBL.HDR.ACMD][ATAPI_READ_CD_CMD.DATASEL],4
FLSET:  MOVZX	AX,CS:SECTAB[SI]
	SHL	AX,4	; paras to bytes
	XCHG	CX,DX
	MUL	DX	; DX:AX becomes total # bytes
	XCHG	CX,DX	; now it's CX:AX
	SHL	ECX,10H	; now it's ECX(upper):AX
	MOV	CX,AX	; now it's ECX
	RET

SEEKL:  CALL	CHKASTAT
	JC	NREADY
	; Seek request is the same as Read, but with NULL XFERAD and zero COUNT
        CMP     DS:[BX.REQ_READL.AMODE],1
	JA      UNKCMD
        MOV     EAX,DS:[BX.REQ_READL.SECTOR]
	JB	@F	; if AMODE was < 1 (i.e. == 0)
	CALL	REDBOOK2HSG
@@:     MOV     CS:[SECTOR],EAX
        CMP     DS:[BX.REQ_READL.RDMODE],1
        JA      UNKCMD
DOSEEK: CALL	SETUP
        MOV     GS:[CMD_TBL.HDR.ACMD][ATAPI_SEEK_CMD.OPCODE],ATAPI_SEEK
        MOV     EAX,CS:[SECTOR]
	BSWAP	EAX
        MOV     GS:[ATAPI_SEEK_CMD.LBA_BE][CMD_TBL.HDR.ACMD],EAX
	XOR	ECX,ECX
	CALL	REQECX
	TEST	AL,AL
	JNZ	BAD
	JMP	EXIT

PLAY:   CMP	WORD PTR DS:[BX.REQ_PLAY.COUNT+2],0
	MOV	AL,ERR_SECTOR_NOTFOUND
	JNZ	ERRORX	; we only support a WORD #sectors
	CMP     DS:[BX.REQ_PLAY.AMODE],1
        JA      UNKCMD
	MOV     EAX,DS:[BX.REQ_PLAY.SECTOR]
	MOV	CX,WORD PTR DS:[BX.REQ_PLAY.COUNT]
	JB	@F	; if AMODE was < 1 (i.e. == 0)
	CALL	REDBOOK2HSG
@@:     MOV     CS:[SECTOR],EAX
	MOV	CS:[SECCNT],CX
        CALL	SETUP
        MOV     GS:[CMD_TBL.HDR.ACMD][ATAPI_PLAY_AUDIO_CMD.OPCODE],ATAPI_PLAY_AUDIO
        MOV     EAX,CS:[SECTOR]
	BSWAP	EAX
        MOV     GS:[ATAPI_PLAY_AUDIO_CMD.LBA_BE][CMD_TBL.HDR.ACMD],EAX
        MOV     AX,CS:[SECCNT]
        MOV     BYTE PTR GS:[CMD_TBL.HDR.ACMD][ATAPI_PLAY_AUDIO_CMD.LEN_BE+0],AH
        MOV     BYTE PTR GS:[CMD_TBL.HDR.ACMD][ATAPI_PLAY_AUDIO_CMD.LEN_BE+1],AL
	XOR	ECX,ECX
	CALL	REQECX
	TEST	AL,AL
	JNZ	BAD
	; at this point, we know the play request has been accepted by the HW,
	; so it is safe to update our cached sector pointers
	MOV	EAX,CS:[SECTOR]
	MOVZX	ECX,CS:[SECCNT]
	MOV	DWORD PTR CS:[DI.CACHED_AUDSTAT.PLAYSEC],EAX
	ADD	EAX,ECX
	; this will zero out the AUDSTAT byte, which means it will be updated
	; automatically during the EXIT procedure!
	MOV	DWORD PTR CS:[DI.CACHED_AUDSTAT.STOPSEC],EAX
        JMP     EXIT

STOPA:	MOV	AX,(SUBCHAN_FORMAT_CURPOS SHL 8)	; always HSG
	CALL	RDSUBCH					; also updates ASTAT
	CALL	CHKASTAT
	JNC	REALSTOP
	; audio is playing, so "STOP" in fact means "pause"...
	MOV	EAX,CS:[CURPBUF.APOS]
	BSWAP	EAX
	PUSH	EAX	; save head location to update "next resume sector"
	; issue the actual pause command
	CALL	SETUP
        MOV     GS:[CMD_TBL.HDR.ACMD][ATAPI_PAUSE_RESM_CMD.OPCODE],ATAPI_PAUSE_RESM
	; no need to set RESUME to 0 since the packet is already zeroed out
	XOR	ECX,ECX
	CALL	REQECX
	TEST	AL,AL
	POP	EAX	; get back "next resume sector"
	JNZ	BAD
	MOV     DWORD PTR CS:[DI.CACHED_AUDSTAT.PLAYSEC],EAX
	; zero cached audio status so it will update again on EXIT
	MOV	CS:[DI.CACHED_AUDSTAT.AUDSTAT],0
	JMP	EXIT

REALSTOP:
	; drive is already paused or otherwise not playing audio, so make it
	; STOP entirely - at this point, CL is the current audio status
	CMP	CL,AUDSTAT_PAUSED
	JNE	STOPPED	; no need to send any command
	CALL	SETUP
        MOV     BYTE PTR GS:[CMD_TBL.HDR.ACMD],ATAPI_STOP_PLAY
	XOR	ECX,ECX
	CALL	REQECX
	TEST	AL,AL
	JNZ	BAD
STOPPED:; drive is in "stopped" state, so blank the cached audio status
	XOR	EAX,EAX
	MOV	CS:[DI],EAX
	MOV	CS:[DI+4],EAX
	JMP	EXIT

RESM:	CALL	CHKASTAT
	CMP	CL,AUDSTAT_PAUSED
	JNE	NREADY
	CALL	SETUP
        MOV     GS:[CMD_TBL.HDR.ACMD][ATAPI_PAUSE_RESM_CMD.OPCODE],ATAPI_PAUSE_RESM
        MOV     GS:[CMD_TBL.HDR.ACMD][ATAPI_PAUSE_RESM_CMD.RESUME],1
	XOR	ECX,ECX
	CALL	REQECX
	TEST	AL,AL
	JNZ	BAD
	; zero cached audio status so it will update again on EXIT
	; (AL is zero because we know ZF was set by TEST just above)
	MOV	CS:[DI.CACHED_AUDSTAT.AUDSTAT],AL
	JMP	EXIT

SETUP:  ; requires valid DS:BX pointer
	; returns the following pointers:
	; HBAregs:BP -> port for current unit
	; FS:0 -> Command List
	; GS:0 -> Command Table
	; These MUST remain valid until REQECX / DOIT call
	XOR     AH,AH
        MOV     AL,DS:[BX.REQ_HDR.UNIT]
        ADD     AL,AL
        MOV     BP,AX
        MOV     FS,CS:ACL[BP]
        MOV     GS,CS:ACT[BP]
        MOV     BP,CS:PORT[BP]
        XOR     EAX,EAX
	; WORD PTR to zero out RBC_PRT
	MOV	WORD PTR FS:[CMD_HDR.CFL_AWP],ISATAPI OR (FIS_SIZE_REG_H2D AND CFL_FLD)
	MOV	FS:[CMD_HDR.PRDTL],1
        MOV     FS:[CMD_HDR.PRDBC],EAX
        MOV     GS:[CMD_TBL.HDR.CFIS.FISTYPE],FIS_TYPE_REG_H2D
        MOV     GS:[CMD_TBL.HDR.CFIS.PMP_C],CMDBIT
	MOV	GS:[CMD_TBL.HDR.CFIS.COMMAND],ATA_PACKET_CMD
	MOV	GS:[CMD_TBL.HDR.CFIS.FEAT_L],ATA_FEATURE_DMA
	; clear device reg, set LBA[23:0] to 0FFFF00H
        MOV     GS:[CMD_TBL.HDR.CFIS.LBAL_DV],0FFFF00H
        MOV     GS:[CMD_TBL.HDR.CFIS.LBAH_FH],EAX
	; DWORD PTR to zero out ICC and CONTROL
        MOV     DWORD PTR GS:[CMD_TBL.HDR.CFIS.COUNT],1
        MOV     ECX,CS:[PBUFF]
        MOV     DWORD PTR GS:[CMD_TBL.PRDT.DBA],ECX
        MOV     DWORD PTR GS:[CMD_TBL.PRDT.DBA+4],EAX
        MOV     DWORD PTR GS:[CMD_TBL.PRDT.RSV0],EAX
	; zero out the ATAPI command so caller can fill it in...
        MOV     DWORD PTR GS:[CMD_TBL.HDR.ACMD],EAX
        MOV     DWORD PTR GS:[CMD_TBL.HDR.ACMD+4],EAX
        MOV     DWORD PTR GS:[CMD_TBL.HDR.ACMD+8],EAX
        MOV     DWORD PTR GS:[CMD_TBL.HDR.ACMD+12],EAX
        MOV     ECX,EAX
        LEA	AX,[BP.HBA_PRT.IE]
        CALL    PUTHBA
        LEA	AX,[BP.HBA_PRT.IS]
        NOT     ECX
        CALL    PUTHBA
        LEA	AX,[BP.HBA_PRT.SERR]
        CALL    PUTHBA
        LEA	AX,[BP.HBA_PRT.CMD]
        CALL    GETHBA
        MOV     ECX,EAX
        OR      CL,HBA_PxCMD_FRE
        LEA	AX,[BP.HBA_PRT.CMD]
        CALL    PUTHBA
        OR      CL,HBA_PxCMD_ST
        LEA	AX,[BP.HBA_PRT.CMD]
        CALL    PUTHBA
WAITST: LEA	AX,[BP.HBA_PRT.CMD]
        CALL    GETHBA
        TEST    AX,HBA_PxCMD_CR
        JZ      WAITST
        RET

REQSEN: CALL    SETUP
        MOV     GS:[CMD_TBL.HDR.ACMD][ATAPI_REQUEST_SENSE_CMD.OPCODE],ATAPI_REQUEST_SENSE
	MOV	ECX,SIZE ATAPI_REQSEN_DATA
        MOV     GS:[CMD_TBL.HDR.ACMD][ATAPI_REQUEST_SENSE_CMD.ALLOCL],CL
	CALL	REQECX
	TEST	AL,AL
	JNZ	PROCER
	; the ASCQ byte MAY contain an up-to-date audio status, so record it
	; if it does!
        CMP     CS:[SENSBUF.ASC],0
	JNZ	PROCER
	MOV	AL,CS:[SENSBUF.ASCQ]
	TEST	AL,AUDSTAT
	JZ	@F
	CALL	SETASTAT
@@:	XOR	AL,AL
	RET

RDTOC:	; read an entry from the CD Table of Contents, in MSF format
	; AL = desired track number
	PUSH	AX
	CALL	SETUP
        POP	AX
        MOV     GS:[CMD_TBL.HDR.ACMD][ATAPI_READ_TOC_CMD.OPCODE],ATAPI_READ_TOC
        MOV     GS:[CMD_TBL.HDR.ACMD][ATAPI_READ_TOC_CMD.MSF],ATAPI_SUBCHAN_MSF
        MOV     GS:[CMD_TBL.HDR.ACMD][ATAPI_READ_TOC_CMD.TNO],AL
        MOV     ECX,SIZE ATAPI_TOC_DATA
        MOV     GS:[CMD_TBL.HDR.ACMD][ATAPI_READ_TOC_CMD.ALLOCLL],CL
REQECX: ; here ECX = number of bytes needed
	DEC	ECX			; # bytes - 1
        OR      ECX,DBC_INT		; set interrupt flag
        MOV	GS:[CMD_TBL.PRDT.DBC_I],ECX
DOIT:   LEA	AX,[BP.HBA_PRT.CI]
        MOV     ECX,1
        CALL    PUTHBA
WAITEN: LEA	AX,[BP.HBA_PRT.CI]
        CALL    GETHBA
        AND     EAX,EAX
        JZ      FIN
        LEA	AX,[BP.HBA_PRT.IS]
        CALL    GETHBA
        TEST    EAX,HBA_PxIS_TFES
        JNZ     FINERR
        LEA	AX,[BP.HBA_PRT.SERR]
        CALL    GETHBA
        AND     EAX,EAX
        JZ      WAITEN
FINERR: CALL    STOP
        MOV     AL,ERR_GENERAL
        JMP     PROCER
FIN:    LEA	AX,[BP.HBA_PRT.TFD]
        CALL    GETHBA
        TEST    AL,TFD_ERR
        JNZ     FINERR
        CALL    STOP
        XOR     AX,AX
PROCER: RET

RDSUBCH:; read the current subchannel information from the drive
	; AL = head position format, 0 = LBA, 1 = MSF
	; AH = desired subchannel information format, or 0 for just header
	PUSH	SI
	MOVZX	SI,AH
	MOVZX	ECX,CS:SUBCTAB[SI]
	PUSH	ECX
	PUSH	AX
        CALL    SETUP
	POP	AX
	POP	ECX
        MOV     GS:[CMD_TBL.HDR.ACMD][ATAPI_READ_SUBCHAN_CMD.OPCODE],ATAPI_READ_SUBCHAN
	; convert a "1" to an "MSF"
	SHL	AL,ATAPI_SUBCHAN_MSF_BIT
        MOV     GS:[CMD_TBL.HDR.ACMD][ATAPI_READ_SUBCHAN_CMD.MSF],AL
        MOV     GS:[CMD_TBL.HDR.ACMD][ATAPI_READ_SUBCHAN_CMD.FORMAT],AH
	TEST	AH,AH
	JZ	@F
        MOV     GS:[CMD_TBL.HDR.ACMD][ATAPI_READ_SUBCHAN_CMD.SUBQ],ATAPI_SUBCHAN_SUBQ
@@:     MOV     GS:[CMD_TBL.HDR.ACMD][ATAPI_READ_SUBCHAN_CMD.ALLOCLL],CL
        CALL    REQECX
	TEST	AL,AL
	JNZ	@F
	; now store the audio status
	MOV	AL,CS:[CURPBUF.HDR.AUDSTAT]
	CALL	SETASTAT
	XOR	AL,AL	; report success
@@:	POP	SI
        RET

STOP:   LEA	AX,[BP.HBA_PRT.CMD]
        CALL    GETHBA
        MOV     ECX,EAX
        OR      CL,HBA_PxCMD_CLO
        AND     CL,NOT (HBA_PxCMD_ST OR HBA_PxCMD_FRE)
        LEA	AX,[BP.HBA_PRT.CMD]
        CALL    PUTHBA
        RET

SETASTAT:
	; set the current cached audio status according to AL
	CMP	AL,AUDSTAT_FINISHED
	JB	@F
	; audio finished or otherwise not playing / paused - clear sectors
	PUSH	EAX
	XOR	EAX,EAX
	MOV	DWORD PTR CS:[DI.CACHED_AUDSTAT.PLAYSEC],EAX
	MOV	DWORD PTR CS:[DI.CACHED_AUDSTAT.STOPSEC],EAX
	POP	EAX
@@:	MOV	CS:[DI.CACHED_AUDSTAT.AUDSTAT],AL
	RET

CHKASTAT:
	; returns CX = current audio status (to the best of our knowledge),
	; CF set if playing, clear otherwise
	CMP	CS:[DI.CACHED_AUDSTAT.AUDSTAT],0
	JNZ	@F
	; update required:
	PUSH	AX
	XOR	AX,AX
	CALL	RDSUBCH
	POP	AX
@@:	MOV	CL,CS:[DI.CACHED_AUDSTAT.AUDSTAT]
	CMP	CL,AUDSTAT_PLAYING
	SETE	CH
	SHR	CH,1
	RET

REDBOOK2HSG:
	PUSH	EDX
	PUSH	ECX
	MOV	EDX,EAX
	SHR	EDX,10H	; EDX = minutes
	IMUL	EDX,EDX,60
	MOVZX	ECX,AH	; seconds
	ADD	EDX,ECX
	IMUL	EDX,EDX,75
	MOVZX	ECX,AL	; frames
	LEA	EAX,[ECX+EDX-150]
	POP	ECX
	POP	EDX
	RET

GETPCI: PUSH    EDX                      ;EDX = ADDR+80000000
        PUSH    EBX
        PUSH    EDX
        MOV     DX,0CF8H
        IN      EAX,DX
        MOV     EBX,EAX
        POP     EAX
        OUT     DX,EAX
        MOV     DL,0FCH
        IN      EAX,DX
        MOV     DL,0F8H
        PUSH    EAX
        MOV     EAX,EBX
        OUT     DX,EAX
        POP     EAX
        POP     EBX
        POP     EDX
        RET

PUTPCI: PUSH    EDX                      ;EDX = ADDR+80000000  EAX = VALUE
        PUSH    EBX
        PUSH    EAX
        PUSH    EDX
        MOV     DX,0CF8H
        IN      EAX,DX
        MOV     EBX,EAX
        POP     EAX
        OUT     DX,EAX
        MOV     DL,0FCH
        POP     EAX
        OUT     DX,EAX
        MOV     DL,0F8H
        MOV     EAX,EBX
        OUT     DX,EAX
        POP     EBX
        POP     EDX
        RET

GETHBA: PUSH    EDX                     ;AX = ADDR
        MOV     EDX,CS:[HBA]
        AND     EDX,EDX
        JS      GHP
        OUT     DX,AX
        ADD     DX,4
        IN      EAX,DX
        JMP     GHE
GHP:    CALL    PUTPCI
        ADD     EDX,4
        CALL    GETPCI
GHE:    POP     EDX
        RET

PUTHBA: PUSH    EDX                     ;AX = ADDR  ECX = VALUE
        MOV     EDX,CS:[HBA]
        AND     EDX,EDX
        JS      PHP
        OUT     DX,AX
        ADD     DX,4
        MOV     EAX,ECX
        OUT     DX,EAX
        JMP     PHE
PHP:    CALL    PUTPCI
        ADD     EDX,4
        MOV     EAX,ECX
        CALL    PUTPCI
PHE:    POP     EDX
        RET

; vectors for requests < 80h (general block/char device command codes)
VECTOR  DW      INIT,UNKCMD,UNKCMD,IOCTLI,UNKCMD,UNKCMD,UNKCMD,UNKCMD
        DW      UNKCMD,UNKCMD,UNKCMD,UNKCMD,IOCTLO,EXIT,EXIT
TOT_LOVEC EQU	$ - VECTOR

; vectors for requests >= 80h (CD-specific command codes)
VECT2   DW      READL,UNKCMD,SEEKL,SEEKL,PLAY,STOPA,UNKCMD,UNKCMD,RESM
TOT_HIVEC EQU	$ - VECT2

; vectors for IOCTL INPUT requests
IVEC    DW      GETHDR,LOCHEAD,UNKCMD,UNKCMD,UNKCMD,UNKCMD,DEVST,SECSIZ
        DW      VOLSIZ,MEDIA,ADINFO,ATINFO,QINFO,SCINFO,UPCEAN,AUDST
TOT_IVEC EQU	$ - IVEC
; vectors for IOCTL OUTPUT requests
OVEC    DW      LDEJECT,LOCKDR,DORESET,UNKCMD,UNKCMD,LDEJECT
TOT_OVEC EQU	$ - OVEC

HDROFF  DW      0
HDRSEG  DW      0
; table to translate sense key codes to DOS errors:
ERRTAB  DB      ERR_GENERAL		; NO SENSE
	DB	ERR_GENERAL		; RECOVERED ERROR
	DB	ERR_NOT_READY		; NOT READY
	DB	ERR_CRC			; MEDIUM ERROR
	DB	ERR_GENERAL		; HARDWARE ERROR
	DB	ERR_WRITE_PROTECT	; ILLEGAL REQUEST
	DB	ERR_DISC_CHANGE		; UNIT ATTENTION
	DB	ERR_SECTOR_NOTFOUND	; DATA PROTECT
	DB	ERR_SECTOR_NOTFOUND	; reserved
	DB	ERR_GENERAL		; reserved
	DB	ERR_GENERAL		; reserved
	DB	ERR_GENERAL		; ABORTED COMMAND
	DB	ERR_GENERAL
	DB	ERR_GENERAL
	DB	ERR_GENERAL		; MISCOMPARE
	DB	ERR_GENERAL		; reserved
; table to convert read mode to sector size in paragraphs
SECTAB	DB	COOKED_SECTOR_SIZE SHR 4
	DB	RAW_SECTOR_SIZE SHR 4
	DB	SUBCHAN_SIZE SHR 4
; and to corresponding ATAPI command
CMDTAB	DB	ATAPI_READ
	DB	ATAPI_READ_CD
	DB	ATAPI_READ_CD
; table to convert subchan data format to expected size
SUBCTAB	DB	SIZE ATAPI_SUBCHAN_HDR	; no subchan data, just the header
	DB	SIZE SUBCHAN_CURPOS_DATA
	DB	SIZE SUBCHAN_CATNO_DATA
	DB	SIZE SUBCHAN_ISRC_DATA
XFERAD  DD      0
SECCNT  DW      0
SECTOR  DD      0

HBA     DD      0
PORT    DW      6 DUP (0)
ACL     DW      6 DUP (0)	; *segments* of 1-kiB-aligned Command Lists
ACT     DW      6 DUP (0)	; *segments* of 128-byte-aligned Command Tables
ASTAT	LABEL	CACHED_AUDSTAT
	DQ	6 DUP (0)
.ERRNZ	(SIZE ASTAT) - 8
PBUFF   DD      0

        ALIGN   16

; We will put the buffer here, since it's safe to overwrite the INIT code once
; it has run. We can use labels to alias all the different kinds of data we
; will be getting in this buffer!
SECBUF	LABEL	BYTE			; data read from a CD sector itself
CURPBUF	LABEL	SUBCHAN_CURPOS_DATA
UPCBUF	LABEL	SUBCHAN_CATNO_DATA
MECHBUF	LABEL	ATAPI_CAP_MECHSTAT_RET
CAPBUF	LABEL	ATAPI_CAPACITY_DATA
STATBUF	LABEL	ATAPI_MEDSTAT_DATA
SENSBUF	LABEL	ATAPI_REQSEN_DATA
TOCBUF	LABEL	ATAPI_TOC_DATA
EDDS	LABEL	EXT_DMA_DESC

; the sector buffer needs to fit within the code segment since we're no longer
; using a segment alias to point directly at it...
.ERRNZ	(SECBUF - BASE + RAW_SECTOR_SIZE) GE 10000H

INIT:   MOV     DS:[BX.REQ_INIT.ENDOFF],OFFSET INIT
        MOV     AX,CS
	; Adjusting the segment, like so, reserves us a full sector of memory
	; beginning at INIT (which is code we can discard), which we then use
	; to read in one sector at a time. We then copy the sectors one-by-one
	; to the requested destination buffer - this means we never have to
	; mess around with alignment, or (hopefully) with mismatched physical /
	; virtual addresses. So no VDS support needed here!
        ADD     AX,RAW_SECTOR_SIZE SHR 4
        MOV     DS:[BX.REQ_INIT.ENDSEG],AX
        PUSH    DS
        PUSH    CS
        POP     DS
        MOV     DX,OFFSET MESS
        MOV     AH,9
        INT     21H
        POP     DS
        LDS     SI,DS:[BX.REQ_INIT.BPBPTR]
ARG:    LODSB
        CMP     AL,' '
        JC      BADARG
        CMP     AL,'/'
        JNZ     ARG
        LODSB
        CMP     AL,'d'
        JZ      LARG
        CMP     AL,'D'
        JNZ     ARG
LARG:   LODSB
        CMP     AL,':'
        JNZ     ARG
        PUSH    CS
        POP     ES
        MOV     DI,10
        MOV     CX,8
ARG1:   LODSB
        CMP     AL,' '
        JNA     DONE
        CMP     AL,'a'
        JC      ARG2
        CMP     AL,'z'
        JA      ARG2
        SUB     AL,' '
ARG2:   STOSB
        LOOP    ARG1
DONE:   LDS     BX,DWORD PTR CS:[HDROFF]
        LDS     SI,DS:[BX.REQ_INIT.BPBPTR]
        MOV     BP,1
ARGC:   LODSB
        CMP     AL,' '
        JC      NOARG
        CMP     AL,'/'
        JNZ     ARGC
        LODSB
        CMP     AL,'c'
        JZ      LARG2
        CMP     AL,'C'
        JNZ     ARGC
LARG2:  LODSB
        CMP     AL,':'
        JNZ     ARGC
        LODSB
        CMP     AL,'0'
        JC      BADARG
        CMP     AL,'9'
        JA      BADARG
        SUB     AL,'0' - 1
        MOV     AH,0
        MOV     BP,AX
NOARG:  MOV	AX,CS
	MOV	DS,AX
	MOV	ES,AX
	; Class code / subclass / ProgIF / RevID of first device on Bus 0
        MOV     EDX,80000008H
FNDHBA: CALL    GETPCI
        AND     EAX,0FFFFFF00H	; zero out RevID
        CMP     EAX,1060100H	; SATA controller?
        JZ      GOTHBA
NXTHBA: ADD     EDX,100H	; next device
        CMP     EDX,81000008H	; last device?
        JC      FNDHBA
        JMP     NG
GOTHBA: DEC     BP
        JNZ     NXTHBA
        MOV     DL,34H		; capabilities pointer
        CALL    GETPCI
GETCAP: AND     AL,AL
        JZ      NG
        MOV     DL,AL		; check the caps themselves
        CALL    GETPCI
        CMP     AL,SATACAP_ID
        JZ      GOTCAP
        MOV     AL,AH		; next entry in linked list
        JMP     GETCAP
GOTCAP: ADD     DL,SATACAP.BARINFO
        CALL    GETPCI
        CMP     AL,BARHERE
        JNZ     IOPORT
        ADD     DL,4
        MOV     DS:[HBA],EDX
        JMP     ENDHBA
IOPORT: MOV     CX,AX
        SHR     CX,2
        AND     CL,LOW (BAROFST SHR 2)
        AND     AL,BARLOC
        SHL     AL,2
        MOV     DL,AL
        CALL    GETPCI
        TEST    AL,1		; make sure it's an I/O port, not a mem region!
        JZ      NG
        AND     AL,NOT 1
        ADD     AX,CX
        MOV     DS:[HBA],EAX
ENDHBA:
        MOV     AX,HBA_MEM.GHC
        CALL    GETHBA
        TEST    EAX,GHC_AE
        JZ      INACT
        MOV     AX,HBA_MEM.PI
        CALL    GETHBA
        MOV     ECX,EAX
        MOV     DX,HBA_MEM.PORTS
        XOR     SI,SI
        MOV     DI,OFFSET PORT
FNDPRT: AND     ECX,ECX
        JZ      ENDPRT
        TEST    CL,1
        JNZ     YESPRT
NOPORT: SHR     ECX,1
        ADD     DX,SIZE HBA_PRT
        JMP     FNDPRT
YESPRT: MOV     AX,DX
        ADD     AX,HBA_PRT.SIG
        CALL    GETHBA
        CMP     EAX,SATA_SIG_ATAPI
        JNZ     NOPORT
        MOV     AX,DX
        ADD     AX,HBA_PRT.SSTS
        CALL    GETHBA
        AND     AL,DET
        CMP     AL,3
        JNZ     NOPORT
        MOV     DS:[DI],DX
        ADD     DI,2
        INC     SI
        CMP     SI,6
        JC      NOPORT
ENDPRT: MOV     CX,SI
        MOV     DS:[COUNT],CL
        AND     CL,CL
        JZ      NG
        PUSH    CX
        MOV     SI,OFFSET PORT
        MOV     DI,OFFSET ACL
GETCL:  LODSW
	;ADD	AX,CLB
        CALL    GETHBA
	; lower nibble always zero because CL is 1-kiB-aligned!
	SHR	EAX,4
	STOSW
        LOOP    GETCL
        POP     CX
        MOV     SI,OFFSET ACL
        MOV     DI,OFFSET ACT
GETCT:  MOV     FS,DS:[SI]
        ADD     SI,2
        MOV     EAX,DWORD PTR FS:[CMD_HDR.CTBA]
	; lower nibble always zero because CT is 128-byte-aligned!
	SHR	EAX,4
	STOSW
        LOOP    GETCT
        MOV     AL,DS:[COUNT]
        ADD     AL,'0'
        MOV     DS:[MESS4],AL
        MOV     DX,OFFSET MESS4
        MOV     AH,9
        INT     21H
        XOR     EAX,EAX
	CDQ
	; here we set the single-sector buffer address to overwrite the INIT
	; code, having reserved a sector's worth of memory at the beginning.
        MOV     AX,CS
        SHL     EAX,4
        LEA     DX,SECBUF
        ADD     EAX,EDX
        MOV     DS:[PBUFF],EAX
	XOR	DI,DI	; indicate no cached audio status
        JMP     EXIT

INACT:  MOV     DX,OFFSET MESS5
        JMP     NG1

BADARG: MOV     DX,OFFSET MESS2
        JMP     NG1

NG:     MOV     DX,OFFSET MESS3
NG1:    PUSH    CS
        POP     DS
        MOV     AH,9
        INT     21H
	XOR	DI,DI	; indicate no cached audio status
        MOV     WORD PTR CS:[BASE+4],DI
        JMP     UNKCMD

MESS    DB      13,10,'AHCI Optical Drive Driver with Audio  Version 2.0',13,10
        DB      'Original Copyright (c) 2018, by Rudolph R. Loew, RIP',13,10
        DB      'Source code generously released by his family',13,10
	DB	'Optimizations & enhancements by PluMGMK, 2026',13,10,13,10,24H
MESS2   DB      'SYNTAX: DEVICE=AHCICDA.SYS /D:devname /C:#',13,10,13,10,24H
MESS3   DB      'No AHCI Optical Disk Found',13,10,13,10,24H
MESS4   DB      '  AHCI Optical Disk(s) Found',13,10,13,10,24H
MESS5   DB      'AHCI Controller not in AHCI Mode',13,10,13,10,24H

CODE    ENDS
	END
