# Open 386MAX regression tests

DOS programs that check the services of a memory manager: XMS, EMS, DPMI
(with the DOS and BIOS translation), QPI.  Every test prints one line per
check (OK / FAIL) and ends with errorlevel 0 when all checks passed.

| Directory | Test | What it checks |
|---|---|---|
| XMS  | XMSFUNC | XMS 2.0/3.0: version, A20 (03h-07h), free memory (08h/88h), allocate/free, moves conventional/extended in all directions with data checks, lock counts, handle information (0Eh/8Eh), resize (0Fh/8Fh) keeping the contents, error codes A2h-A7h/AAh/ABh, handle exhaustion, a pattern over the whole largest block |
| XMS | XMS35 | XMS 3.5 memory above 4GB (C8h/C9h/CBh/CCh, handle functions, errors, resize); skipped without it, needs MEMSIZE=6144 and a PSE-36 CPU (see docs/largemem.md) |
| XMS | XMSUMB  | UMBs 10h-12h:  largest, request, write, resize, release, errors (B0h/B1h/B2h); with DOS=UMB only the error part (KEYWORDS.LST XMSUMB runs it without) |
| XMS | XMSLOCK | blocks of sizes that aren't a multiple of 4KB always lock (0Ch), at or above 1MB, no overlap |
| EMS  | EMSFUNC | LIM EMS 4.0: 40h-46h, map/data checks, error codes 83h/87h/8Ah/8Bh/8Dh/8Fh/92h, 47h/48h, 4Eh, 4Fh, 50h, 51h, 53h/54h, 55h/56h (alter map and jump/call), 57h (move/exchange, page crossing, overlap), 58h, 59h, 5Bh |
| EMS  | EMSMORE | LIM EMS 4.0 4Bh-4Dh handle counts/pages, 52h attributes, 5Ah standard/raw pages (also 0), 5Ch, 5Dh OS/E access key |
| VCPI | VCPIFUNC | VCPI 1.0: DE00h-DE0Bh (memory, CR0, debug registers, 8259 vectors), 100 round trips V86 -> protected mode -> V86 through DE0Ch with an own GDT/TSS/page tables, a DE04h page used in protected mode |
| VDS  | VDSFUNC | Virtual DMA Services: 8102h-810Ch, lock of conventional memory and of an UMB, scatter/gather, DMA buffer with copy in/out, translation counting, error codes |
| V86  | INT15   | INT 15h under the V86 monitor: C0h, C1h, 88h, 89h refused, E801h, E820h, 2400h-2403h A20 with the 1MB wrap (A20 off under 386MAX only) |
| V86  | A20     | A20 through port 92h and the 8042 output port, checked through the 1MB wrap and read back, XMS 07h (under 386MAX only) |
| MAX  | MAXINFO | 386MAX$$ device:  IOCTL 4402h INFO (signature, version, sizes against EMS) |
| MAX  | UMBDOS  | UMBs through DOS:  5803h link, 5801h strategies 80h/40h/00h, 4KB blocks high first |
| MAX  | HMADOS  | DOS=HIGH:  INT 2Fh 4A01h/4A02h, the HMA block keeps its contents across XMS and INT 15h calls |
| MAX  | UTIL    | 386UTIL with every switch (LIST, MAPDEV, MAPEMS, MAPMEM, RAMSCAN, ROMSCAN, STACKS, SUMMARY, PTE, TIMEMEM, POS, HELP, STACKS=, WEITEK=), output checked |
| DPMI | DPMI10  | DPMI 1.0 functions (16-bit client) |
| DPMI | DPMIMISC | 0900h-0902h, 0604h, 0600h-0603h, 0702h/0703h, 0B00h-0B03h with a triggered watchpoint, 0E00h/0E01h |
| DPMI | MAXAPI  | vendor API 0A00h/INT 2Fh 168Ah:  "MS-DOS" (version, LDT selector), "386MAX", unknown names |
| DPMI | RMCBNEST | nested real-mode callbacks (0303h + 0301h) up to 250 levels; a refused level (8012h) must unwind cleanly |
| DPMI | PMSTACK | client stack past its limit:  INT (reported only), IRET, a nested exception in a child (nothing written below SS:SP) |
| DPMI | ESPHI | the high-order word of ESP of a 16-bit client stays 0 (entry, INT 31h/21h/2Fh/10h/15h/41h, reflected and hardware interrupts, a page fault of the host) |
| DPMI | CALLGATE | 386 call gate written through the "MS-DOS" LDT selector, called |
| DPMI | NULLSEG | read/write through a null selector faults (skipped under QEMU TCG) |
| DPMI | LINOOM  | 0501h of exactly the largest free block (twice), 1MB more refused |
| DPMI | MANYSEL | descriptors until refused, all freed, as many again |
| DPMI | DPMILEAK | 20 children allocate 0501h/0100h memory (10 free it, 10 don't):  always the same addresses |
| DPMI | DOSXLAT | DOS API translation in protected mode: LFN (71xxh), FAT32 (73xxh), country, DBCS, swappable data area |
| DPMI | XLAT32  | the same for a 32-bit client |
| DPMI | PM26    | INT 25h/26h through 0301h with DOS buffers (host's V86 side, mode switches) |
| DPMI | DISKIO  | INT 13h/25h/26h and 7305h from protected mode, buffers above 4 KB, DOS 7 volume lock |
| DPMI | STKFLT  | a 32-bit client with an invalid stack calls INT 21h (must not reset the machine) |
| DPMI | XMSMAP  | XMS block allocated first thing by a DPMI client, locked, mapped with 0800h (sound driver DMA buffers: VSBHDA, SBEMU) |
| DPMI | XMS35PM | XMS 3.5 CBh moves through 0301h while a DPMI client with 16 MB runs; its memory unchanged (MEMSIZE=6144, skipped otherwise) |
| DPMI | LOWLIN  | 0504h at the fixed linear address 400000h (HX DPMILD32 PE images), overlap refused, reusable after 0502h; XMS blocks keep clear of 400000h (386MAX LOWDPMI=) |
| DPMI | BIGMEM  | large RAM (see docs/largemem.md): XMS 88h highest address below 2GB, the largest XMS block's last 8KB, at least 1.5GB free DPMI linear space (0500h) |
| DPMI | HDPAPI  | HDPMI vendor API ("HDPMI" through 168Ah): 5 (HDPMI=32 flag), 8 (simulate I/O: IN/OUT, port in DX or BH, REP INS/OUTS) |
| DPMI | HDPTRAP | HDPMI vendor API 6/7/9: protected-mode port traps (handler called with HDPMI's error code for IN/OUT DX and immediate, word/dword, ES: REP OUTSB), ports outside the ranges, CLI handler |
| DPMI | EXEC32  | INT 21h 4B00h from a 32-bit client: parameter block with 8-byte slots (command line, FCB 1, FCB 2), as HDPMI, Windows 9x/XP and DPMIONE have it; the real-mode child checks PSP:80h/5Ch/6Ch |
| DPMI | HDPSHR  | HDPMI vendor API 5 (shared context): a resident client with a port trap and a PM INT 60h hook starts itself from real mode; the nested client sees both, its memory and selectors are freed when it ends, the parent's state is unchanged (VSBHDA with protected-mode games) |
| DPMI | MOUSE12, MOUSE18 | INT 33h 0Ch/12h/18h/19h handlers (need a mouse driver) |
| QPI  | QPITEST | QEMM programming interface (INT 2Fh D201h, INT 67h 3Fh) |
| QPI  | QPITRAP | port trapping with callback (1A06h-1A0Ah), default callback, 1A05h |
| QPI  | QPIMISC | 1B07h, 1E03h/1E04h, 22h (DESQview/X pool block), 23h (VCPI quota), 28h, 2Ah |
| QPI  | QPICTX  | mapping contexts 04h-08h, 0Ah, 0Bh (EMS handle), 0Fh (DESQview's per-task address spaces) |
| QPI  | QPIIRQ  | IRQ calldowns 1C00h-1C04h |
| QPI  | QPITIMER | timer channel 0 virtualization 15h |
| QPI  | QPICRT  | CRTC/DAC trapping 0Dh with cursor callbacks 0Eh, 3DAh retrace pattern, 1A02h/1A03h past it |
| QPI  | QPIVID  | VIDRAM 13h for text background windows: 1301h dirty pages, 130Ah DAC buffer, 1308h all CRT ports, 1309h Hercules callback |
| QPI  | QPIPROT | DESQview protection levels 14h (initialization, level 0 as DESQview uses it) |
| QPI  | QPIALL  | the QEMM functions 386MAX does not implement (docs/qpi.md) fail with CF=1 and leave QPI working |

`MAX.LST` lists the tests with what they need (`needs=xms,ems,dpmi,...`)
and their timeout; `INC/TESTLIB.INC` has the output and counting macros.

## Running them

* **Build:** `make TESTS` (part of `make`) puts the programs, `RUNTESTS.BAT`
  and this file into `build/TESTS`.  `make devpkg` packs `build/bin` and the
  tests into `release/open386max-<ver>-dev-<commit>.zip`.
* **Under DOS:** `RUNTESTS.BAT` (or `RUNTESTS MOUSE` with a mouse driver
  loaded) runs all tests; `RESULT.TXT` gets PASS/FAIL per test, `<NAME>.TXT`
  the output.  When the machine hangs, the last `RUN <NAME>` line names the
  test.
* **In QEMU:** `linux/test/suite.py` boots a DOS image
  (`linux/test/mkdosdisk.sh`) with the memory manager of a profile, runs the
  tests in one boot and continues after a hang or reset with the next test:

  ```
  linux/test/suite.py                       # 386MAX, MS-DOS 6.22, own tests
  linux/test/suite.py -d edrdos -d freedos  # other systems
  linux/test/suite.py --check               # compare with BASELINE/, exit 1 on regressions
  linux/test/suite.py --update              # store the results as the new baseline
  linux/test/suite.py -p max -p jemmex --matrix   # build/suite/matrix.md
  ```

  Profiles: `max` (386MAX), `emm386` (MS HIMEM.SYS + EMM386.EXE from the DOS
  image), `himem` (HIMEM.SYS only), and with `REFDIR=` a directory holding
  the programs: `jemmex`, `jemm386` (HimemX + Jemm386), `himemx` (XMS only),
  `hdpmi` (HimemX + HDPMI16/32, DPMI), `cwsdpmi` (HimemX + CWSDPMI, the DPMI
  host of DJGPP and so of many games; 32-bit clients only), `maxcws`
  (386MAX with NODPMI + CWSDPMI as its VCPI client), `maxhdpmi` (386MAX
  with NODPMI + HDPMI16/32 as its VCPI client, as VSBHDA setups use it:
  separates 386MAX's DPMI host from its V86/VCPI side) and `maxhdpmii`
  (the same with HDPMI16I/HDPMI32I, the IOPL 0 variants with the port
  traps of the HDPMI API: the reference for HDPAPI/HDPTRAP).

  Scenario programs in `TESTS/SCENARIO` (not in MAX.LST, run by hand
  with `linux/test/run.sh`): TICK, SBPM and SB4G (Sound Blaster
  playback, 3 x 1 s), and the WAVE players WAVRM/WAV4G (`WAVPLAY.C`,
  OpenWatcom) and WAVPM (`WAVPM.ASM`), which play `TESTS/DATA/DRMAPAN.WAV`
  through SB16 8-bit stereo auto-init DMA. `TESTS/DATA` holds
  third-party test files that are not GPL (see its README).

  MS-DOS has no DPMI host of its own: programs got DPMI from the Windows
  3.x/9x DOS box, from MSDPMI (Microsoft C 7), from their extender (CWSDPMI,
  DOS/4GW, Borland RTM) or from the memory manager (386MAX, QEMM QDPMI).

## What the tests expect

Goal: 386MAX behaves like the hosts real DOS programs run on.  The
specifications (XMS 3.0, LIM EMS 4.0, VCPI 1.0, VDS 1.0, DPMI 0.9/1.0, QPI)
are the starting point; where the common hosts behave differently, the tests
accept their behaviour, and the majority of them is the target:

| Area | Reference hosts | Programs that depend on it |
|---|---|---|
| XMS | MS HIMEM.SYS, HimemX, Jemm | all |
| EMS, VCPI, VDS | MS EMM386.EXE, Jemm386/JemmEx | games, DOS extenders (DOS/4GW, CWSDPMI over VCPI) |
| DPMI | CWSDPMI, HDPMI, the Windows 3.x/9x DOS box | DJGPP and Watcom games, HX programs |
| QPI (QEMM API) | QEMM, Jemm's QPIEMU | SBEMU, VSBHDA (port trapping for Sound Blaster emulation), DESQview-like multitaskers (Open MaxView), programs written for QEMM |

A deviation of 386MAX from the majority of the reference columns in the
matrix counts as an error.

Sources: XMS 3.0 (Microsoft, Lotus, Intel, AST 1991), LIM EMS 4.0 (Lotus,
Intel, Microsoft 1987), VCPI 1.0 (Phar Lap, Quarterdeck 1989), VDS
(Microsoft 1990, also Ralf Brown's Interrupt List INT 4Bh), DPMI 0.9/1.0
(DPMI Committee 1990/1991).

## External test suites (not in this repository)

Other projects' tests run through the same runner, locally only, because
their licenses differ (or they have none); what they check is covered by the
own tests above:

| Suite | Source | Run with |
|---|---|---|
| `jemm` | Jemm's `Test` directory (github.com/Baron-von-Riedesel/Jemm) | `JEMM_TEST=<Jemm>/Test linux/test/suite.py -s jemm` |
| `hx`   | HX's HDPMI regression tests (github.com/Baron-von-Riedesel/HX) | `HX_REG=<dir with the built tests> linux/test/suite.py -s hx` |

| Jemm test | own test |
|---|---|
| XMSTEST, XMSTEST2-5 | XMS/XMSFUNC |
| EMS4E, EMS4F, EMS56, EMS57, EMS57A, EMS5B, FRAMERES, INT67 | EMS/EMSFUNC |
| TESTVCPI | VCPI/VCPIFUNC |
| TESTVDS, TESTVDS2/3 | VDS/VDSFUNC |
| TESTDMA, TESTDMA2/3 (real floppy DMA into an UMB) | (planned) |
| EXC00, EXC06, HLTTEST, HLTTEST2, INT88, I15MOVE | (planned: V86/V86FUNC) |

## Results

See `RESULTS.md` (matrix of all profiles, updated with the suite runs).

MAXTEXT's driver-specific API, mode, UI and installation regressions are in
[MAXTEXT](MAXTEXT/README.md). `make TESTS` builds them into
`build/TESTS/MAXTEXT/bin`; their shell runners are under `linux/test` and remain separate from RUNTESTS.BAT.
