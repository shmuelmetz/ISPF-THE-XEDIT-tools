# The reference manuals

Every reference manual this project is read against, with where it is on this
machine and where anyone else may fetch it. Shmuel's rule, 30 December 2026:
"Every project should include the link to reference manuals: locally as full
paths and in github as urls."

Local paths are written with environment variables, not a home directory,
since this repository is public: they are full paths once the shell expands
them. The roots are

| Root | What is in it |
|---|---|
| `%LOCALAPPDATA%\manuals\z_OS_V3R2.text\` | the z/OS V3R2 set as extracted text, one `.pdf.txt` per manual -- what to grep. `z_OS_V3R2.tsv` indexes it, and its `#root` line names the directory of PDFs |
| `%LOCALAPPDATA%\manuals\z_VM_V7R5.text\` | the z/VM V7R5 set, the same way, indexed by `z_VM_V7R5.tsv` |
| `%USERPROFILE%\Documents\IBM\HLASM\` | the High Level Assembler 1.6 library, eight PDFs (the whole set is listed in [AI-Priming](https://github.com/shmuelmetz/AI-Priming/blob/main/MANUALS.md)) |
| `%USERPROFILE%\Documents\THE\` | The Hessling Editor's own reference manual, with `PROVENANCE.md` beside it |
| `%USERPROFILE%\Documents\IBM\zOS\V3R2\zOS320-Indexed-PDF-package-(2026-07-31)\` | the z/OS PDFs -- read a syntax diagram here, since the extraction turns one into rubble |

Every URL below answered 200 when it was written. A manual with no local copy
is listed saying so rather than left out: the absence is information, and an
invented URL is not.

The prefix macros are written against three editors and two
tag languages, so the list spans z/OS, z/VM and DCF.

## On this machine

| FORM | Title | Local (under a root above) | URL |
|---|---|---|---|
| SC19-3621-70 | *z/OS ISPF Edit and Edit Macros* | `z_OS_V3R2.text\f54em00_v3r2.pdf.txt` | <https://www.ibm.com/docs/en/SSLTBW_3.2.0/pdf/f54em00_v3r2.pdf> |
| SC24-6337-75 | *z/VM: XEDIT Commands and Macros Reference* -- **the XEDIT half of this project's ground truth** | `z_VM_V7R5.text\dmsb6_v7r5.pdf.txt` | <https://www.ibm.com/docs/en/SSB27U_7.5.0/pdf/dmsb6_v7r5.pdf> |
| SC24-6338-75 | *z/VM: XEDIT User's Guide* | `z_VM_V7R5.text\dmsb5_v7r5.pdf.txt` | <https://www.ibm.com/docs/en/SSB27U_7.5.0/pdf/dmsb5_v7r5.pdf> |
| no form number | *The Hessling Editor Version 4.0 -- Reference Manual*, Mark Hessling -- **the THE half of the ground truth**; 270 pages, fetched 30 December 2026 | `%USERPROFILE%\Documents\THE\the-4.0.pdf` | <https://downloads.sourceforge.net/project/hessling-editor/hessling-editor/4.0/the-4.0.pdf> |
| SC24-6314-75 | *z/VM: REXX/VM Reference* (the edition on hand; the documents cite -74) | `z_VM_V7R5.text\dmsb1_v7r5.pdf.txt` | <https://www.ibm.com/docs/en/SSB27U_7.5.0/pdf/dmsb1_v7r5.pdf> |
| SH20-9187-06 | *DCF: GML Starter Set Reference* (the documents also cite SH20-9187-3, an older edition not on hand) | `z_OS_V3R2.text\IBM-Document-Composition-Facility-Generalized-Markup-Language-GML-Starter-Set-Reference-SH20-9187-06.pdf.txt` -- **extraction empty; read the PDF** | <https://www.ibm.com/docs/en/SSLTBW_3.2.0/pdf/IBM-Document-Composition-Facility-Generalized-Markup-Language-GML-Starter-Set-Reference-SH20-9187-06.pdf> |
| GC26-8710-13 | *HLASM for z/OS & z/VM & z/VSE 1.6 Toolkit Feature User's Guide* (the documents cite -10; this is the edition on hand, and the form number is off its own title page) | `%USERPROFILE%\Documents\IBM\HLASM\asmtug25_pdf.pdf` | <https://www.ibm.com/docs/en/SSENW6_1.6.0/pdf/asmtug25_pdf.pdf> |
| SX26-3719-4 | *DCF: GML Quick Reference Summary* | `z_OS_V3R2.text\IBM-Document-Composition-Facility-GML-Quick-Reference-Summary-SX26-3719-4.pdf.txt` | <https://www.ibm.com/docs/en/SSLTBW_3.2.0/pdf/IBM-Document-Composition-Facility-GML-Quick-Reference-Summary-SX26-3719-4.pdf> |

THE's documentation needs a word of warning. The reference on the project's
web site, <https://hessling-editor.sourceforge.net/doc/index.html>, **is still
version 3.2**, while the current release is 4.0, of 28 December 2022. The PDF
above is the 4.0 edition and is what to cite; the web pages are an older
editor. The same SourceForge directory,
<https://sourceforge.net/projects/hessling-editor/files/hessling-editor/4.0/>,
holds `the40os2.zip`, the OS/2 build -- which is the one that matters on
ArcaOS -- and `thesrc40.zip`, the source.

The three editors each have their own manual here, and none of them stands in
for another: ISPF Edit for the PDF EDIT commands, XEDIT Commands and Macros
Reference for XEDIT, and THE's reference manual for THE. Where a command looks
the same in two of them it is still read in both.


## Cited, online only

No local copy, but the publisher serves them. `PrefixMacros\StructuredInput\BIBLIOGRAPHY.md`
carries the full citations.

| FORM | Title | URL |
|---|---|---|
| SC31-5716-00 | *Enterprise PL/I for z/OS 6.2 Language Reference* | <https://www.ibm.com/docs/en/SSY2V3_6.2/pdf/pl_i_zos_6_2_language_reference.pdf> |
| GI13-5620-00 | *Enterprise PL/I for z/OS 6.2 Programming Guide* -- the MARGINS option | <https://www.ibm.com/docs/en/SSY2V3_6.2/pdf/pl_i_zos_6_2_programming_guide.pdf> |

The bibliography notes, of the December 2025 second edition, that "the suffix
of the second edition was not seen". The PDFs served at those URLs on
30 December 2026 print **-00** on their own title pages, which is what the two
rows above give; the library page's first-edition suffix and the served PDF's
agree, so either the second edition kept the suffix or the PDF is the first.

## Adding to this file

A manual joins the table when the project first cites it, in the same change
as the citation. For a z/OS manual the URL is
`https://www.ibm.com/docs/en/SSLTBW_3.2.0/pdf/` followed by the catalogue's own
file name, and for a z/VM one `https://www.ibm.com/docs/en/SSB27U_7.5.0/pdf/`
the same way. **Take the file name from the catalogue, never from the pattern
of a sibling's** -- six ISPF names guessed that way on 30 December 2026 were
all wrong -- and check the URL before committing it.
