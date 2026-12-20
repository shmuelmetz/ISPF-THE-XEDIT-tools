# ISPF

ISPF pieces for z/OS: templates for dialog artifacts, and a dialog that
sets up a user's logical screens when ISPF starts. Written by Claude
(Opus 5.5), 2026-12-03, for Seymour J. Metz (Shmuel); not yet tested
on z/OS.

The execs are TSO/E REXX and use no ooRexx features.

Status: written against the z/OS 3.1 documentation (listed at the
end); **not yet run on a z/OS system**. See "To verify" below. The
execs pass ooRexx's syntax check (`rexxc`), but ooRexx accepts more
than TSO/E REXX does, so that proves less than a TSO/E run would.

Files are stored here with an extension that gives the member type;
upload each to a PDS (FB 80 for panels, messages and skeletons; FB 80
or VB 255 for execs) as a member named without the extension. REXX
lines stay within column 72, so FB 80 libraries with sequence numbers
are safe.

Planned: a dialog to maintain a library of JCL prototypes with
variables and a library of invocations with their variable values
(kept with table services), submitting an invocation through file
tailoring.

## Dialog templates (`DialogTemplates/`)

Replace the prefix `XYZ` throughout.

| Member | Type | What it shows |
|--------|------|---------------|
| XYZMENU | panel | Selection panel: `ZSEL` with `TRANS(TRUNC(&ZCMD,'.') ...)`, `.TRAIL` for multi-level options |
| XYZENTR | panel | Data-entry panel: input and output fields, `VER`, `VPUT ... PROFILE` |
| XYZLIST | panel | Table display (TBDISPL): `)MODEL`, `.ZVARS`, scroll field, line commands |
| XYZROW | panel | One table row, add or edit (`.ATTR` makes the key output when editing) |
| XYZHELP | panel | Help (tutorial) panel: `ZCONT`, `ZUP` |
| XYZ00 | messages | Message member: IDs XYZ000-XYZ009, `.ALARM`, `.TYPE` |
| XYZJOB | skeleton | File-tailoring JCL skeleton: `)CM`, `)SEL`, `)DOT` |
| XYZDLG | REXX | Dialog driver: LIBDEF ... STACK and ALTLIB, re-entry with NEWAPPL ... PASSLIB, DISPLAY loop, cleanup |
| XYZTBL | REXX | Table dialog: TBOPEN/TBCREATE, TBSORT, TBDISPL loop with ZTDSELS and ZTDTOP, TBADD/TBPUT/TBDELETE, TBCLOSE or TBEND |
| XYZMAC | REXX | Edit macro: MACRO, PROCESS RANGE with a line command, LINE get/put, ISRZ001 messages |

Message members: a message ID is a 1-5 character prefix, three digits
and an optional suffix letter; the member name is the prefix plus the
first two digits (XYZ001 is in member XYZ00).

## Screen setup (`ScreenSetup/`)

| Member | Type | Purpose |
|--------|------|---------|
| LSSCREEN | REXX | Sets up one ISPF logical screen and selects its initial option |
| INITTAB | REXX | ISPF dialog that maintains the logical-screen table |
| INITTAB0, INITTAB1, INITTABH | panels | Table list, row, help |
| INITM00 | messages | INITM000-INITM008 |

### INITTAB and LSSCREEN

Table `LSTABLE`, in the user's profile library (TBOPEN ...
LIBRARY(ISPPROF)), keyed on the screen name. Each row has:

- screen name (2-8 characters, not NEXT, PREV or LIST): given to
  SELECT ... SCRNAME(), so SWAP name reaches the screen;
- sequence number: the order of starting;
- initial option: an option of the primary option menu (3.4), or a
  dialog, PANEL(...), CMD(...) or PGM(...) with operands;
- optional application ID (NEWAPPL ... PASSLIB);
- description;
- per-screen libraries: ALTLIB EXEC and CLIST, LIBDEF ISPPLIB,
  ISPMLIB, ISPSLIB, ISPTLIB, ISPLLIB. Each list must be all fixed
  (one LRECL) or all variable; INITTAB rejects mixed lists. Only the
  top application-level ALTLIB request is searched, so a list cannot
  be split over two requests of the same type; a VB exec library and
  an FB one can go one in the EXEC list and one in the CLIST list
  (REXX execs in a CLIST library need the REXX comment on line 1).

On END, INITTAB saves the table and stores an initial command stack in
the ISR profile, as variable `INITSTK`:

```
ISPF;TSO %LSSCREEN *;START 'CMD(%LSSCREEN EDT) NEWAPPL(ISR)';START ...;SWAP EDT
```

(`;` is the user's command delimiter, ZDEL.) Start ISPF with
`ISPF INITSTK`; ISPF processes the stack as if
typed on the primary option menu. `LSSCREEN *` activates the
user-level ALTLIBs in the first screen. Each START creates a logical
screen running `LSSCREEN name`, which reads the row, issues the
screen's ALTLIB and LIBDEF requests (needed per screen: ALTLIB search
orders are per application and per logical screen, and an ALTLIB
issued in line mode before ISPF is not in effect inside it), selects
the initial option with SCRNAME, and removes the libraries when the
option ends, which also ends the screen.

The table lives in ISPPROF, so `INITTAB` and `LSSCREEN` work wherever
the profile does; the stack variable could instead be ZSTART, the
default (SET STACKVAR ZSTART and INITTAB STACKVAR(ZSTART)), but that
would replace any ZSTART the user already has.

### Installing

1. Upload `LSSCREEN` and `INITTAB` to an exec library, `INITTAB0`,
   `INITTAB1` and `INITTABH` to a panel library, and `INITM00` to a
   message library.
2. In ISPF, run `TSO INITTAB` to define screens.
3. Start ISPF with `ISPF INITSTK`, by hand or from whatever starts ISPF
   at LOGON. LOGINIT in
   [TSO-tools](https://github.com/shmuelmetz/TSO-tools), run from the
   COMMAND field of the TSO/E logon panel, does it when the table
   exists, but it is not required.

LSSCREEN activates the user-level libraries SYSUEXEC and SYSUPROC if
those ddnames are allocated, and does without them if not.

## To verify on a z/OS system

- The command stack: that `TSO %LSSCREEN *` as its first element lets
  the remaining elements run, and that START with a quoted CMD(...)
  dialog is accepted there.
- Whether a long stack (many screens) is cut short; how many logical
  screens the user's settings allow.
- Whether ISPF substitutes SETMSG message variables when SETMSG is
  issued (LSSCREEN issues INITM008 from a subroutine).
- `)FIELD ... LEN(INFLEN)` on INITTAB1.

## Related

[CaseConversion](../PrefixMacros/CaseConversion/README.md) has edit
macros for PDF EDIT beside its prefix macros for THE and XEDIT.

## Sources

IBM z/OS 3.1 documentation, read in IBM Documentation:

- z/OS TSO/E Command Reference: ALTLIB (search order, ISPF, stacking
  application-level requests).
- z/OS ISPF Services Guide: LIBDEF (parameters, search order),
  TBDISPL (operation, return codes, control variables).
- z/OS ISPF Reference Summary: SELECT, ISPSTART, and the table
  services (TBCREATE, TBOPEN, TBADD, TBMOD, TBPUT, TBGET, TBDELETE,
  TBSKIP, TBTOP, TBBOTTOM, TBSORT, TBSCAN, TBVCLEAR, TBDISPL, TBCLOSE,
  TBEND, TBSAVE, TBQUERY, TBSTATS, TBEXIST).
- z/OS ISPF Dialog Developer's Guide and Reference: ISPSTART
  parameters (initial command stack, ZSTART, BASIC), primary option
  menus, START service, panel definition sections, scrollable fields.
- z/OS ISPF User's Guide: required ISPF libraries (FB and VB limits),
  START command.
