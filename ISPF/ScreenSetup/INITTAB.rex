/* REXX */
/*********************************************************************/
/* INITTAB: maintain the logical-screen table (TSO/E REXX, ISPF).    */
/*                                                                   */
/*   INITTAB [STACKVAR(name)]                                        */
/*                                                                   */
/* Table LSTABLE, kept in the user's profile library (ISPPROF), has  */
/* one row per logical screen to start with ISPF: its screen name,   */
/* its initial option, and the libraries to set up for it (see       */
/* LSSCREEN).  Panel INITTAB0 lists the rows (line commands S, D, I; */
/* primary commands ADD and CANCEL); panel INITTAB1 shows one row.   */
/*                                                                   */
/* On END the table is saved, and the initial command stack is       */
/* built from it and stored in the ISR profile as variable INITSTK   */
/* (or the name given): ISPF;TSO %LSSCREEN *;START ...;SWAP first.   */
/* LOGINIT starts ISPF with that variable (ISPF INITSTK), so the     */
/* screens are created at the next start of ISPF.  The STACKVAR name */
/* must match LOGINIT's SET STACKVAR.                                */
/*********************************************************************/
parse source . . myname .
parse upper arg parms
stackvar = 'INITSTK'
parse var parms 'STACKVAR(' sv ')'
if sv <> '' then stackvar = strip(sv)

address ispexec
'CONTROL ERRORS RETURN'

/* The stack variable must go in the profile that the ISPF command  */
/* uses, ISRPROF, so run under application ID ISR.                  */
'VGET (ZAPPLID)'
if zapplid <> 'ISR' then do
   'SELECT CMD(%'myname parms') NEWAPPL(ISR) PASSLIB'
   exit rc
end

intab = 'LSTABLE'
cols = 'LSSEQ LSOPT LSAPPL LSDESC LSEXEC LSCLIST',
       'LSPLIB LSMLIB LSSLIB LSTLIB LSLLIB'
inflen = 690                     /* scrollable fields: 15 data sets */

'TBOPEN' intab 'WRITE LIBRARY(ISPPROF)'
select
   when rc = 0 then nop
   when rc = 8 then do
      'TBCREATE' intab 'KEYS(LSNAME) NAMES('cols')',
                 'WRITE LIBRARY(ISPPROF)'
      if rc > 4 then call quit 'TBCREATE', rc
   end
   otherwise call quit 'TBOPEN', rc
end
'TBSORT' intab 'FIELDS(LSSEQ,N,A,LSNAME,C,A)'

inmsg = ''
ztdtop = 1
cancel = 0
do forever
   lssel = ''
   'TBTOP' intab
   if ztdtop > 1 then do
      'TBSKIP' intab 'NUMBER('ztdtop - 1') NOREAD'
      if rc <> 0 then 'TBTOP' intab
   end
   if inmsg = '' then 'TBDISPL' intab 'PANEL(INITTAB0)'
   else 'TBDISPL' intab 'PANEL(INITTAB0) MSG('inmsg')'
   drc = rc
   inmsg = ''
   if drc > 4 then leave
   savetop = ztdtop
   incmd = translate(strip(zcmd))
   zcmd = ''
   select
      when incmd = '' then nop
      when incmd = 'ADD' then inmsg = addrow()
      when incmd = 'CANCEL' | incmd = 'CAN' then cancel = 1
      otherwise inmsg = 'INITM001'
   end
   if cancel then leave
   do while ztdsels > 0
      select
         when lssel = 'S' then inmsg = editrow()
         when lssel = 'D' then 'TBDELETE' intab
         when lssel = 'I' then inmsg = addrow()
         otherwise nop
      end
      lssel = ''
      if ztdsels <= 1 then leave
      'TBDISPL' intab
   end
   ztdtop = savetop
end

if drc > 8 then call quit 'TBDISPL', drc
if cancel then do
   'TBEND' intab
   exit 0
end
call buildstack
'TBCLOSE' intab 'LIBRARY(ISPPROF)'
if rc <> 0 then call quit 'TBCLOSE', rc
'SETMSG MSG(INITM000)'
exit 0

/*-------------------------------------------------------------------*/
/* editrow: change the current row; returns a message ID or ''.      */
/*-------------------------------------------------------------------*/
editrow: procedure expose intab inflen lsname lsseq lsopt lsappl,
         lsdesc lsexec lsclist lsplib lsmlib lsslib lstlib lsllib
inmode = 'EDIT'
emsg = ''
do forever
   if emsg = '' then 'DISPLAY PANEL(INITTAB1)'
   else 'DISPLAY PANEL(INITTAB1) MSG('emsg')'
   if rc <> 0 then return ''                  /* END: not changed */
   emsg = checkrow()
   if emsg = '' | emsg = 'INITM004' then leave
end
'TBPUT' intab 'ORDER'
return emsg

/*-------------------------------------------------------------------*/
/* addrow: add a row; returns a message ID or ''.                    */
/*-------------------------------------------------------------------*/
addrow: procedure expose intab inflen lsname lsseq lsopt lsappl,
        lsdesc lsexec lsclist lsplib lsmlib lsslib lstlib lsllib
inmode = 'ADD'
'TBVCLEAR' intab
lsseq = nextseq()
amsg = ''
do forever
   if amsg = '' then 'DISPLAY PANEL(INITTAB1)'
   else 'DISPLAY PANEL(INITTAB1) MSG('amsg')'
   if rc <> 0 then return ''                  /* END: no row added */
   amsg = checkrow()
   if amsg <> '' & amsg <> 'INITM004' then iterate
   'TBADD' intab 'ORDER'
   if rc = 0 then return amsg
   amsg = 'INITM002'                           /* duplicate name */
end

/*-------------------------------------------------------------------*/
/* checkrow: validate the row on the panel.  Returns '' if all is    */
/* well, INITM004 (warning: a data set does not exist; the row is    */
/* still saved, since it may exist later or on another system), or   */
/* an error message ID (the row is not saved).                       */
/*-------------------------------------------------------------------*/
checkrow: procedure expose indsn infld inrecfm inrecf1 lsname lsexec,
          lsclist lsplib lsmlib lsslib lstlib lsllib
if length(lsname) < 2 | wordpos(lsname, 'NEXT PREV LIST') > 0 then
   return 'INITM003'
warn = ''
fields = 'LSEXEC LSCLIST LSPLIB LSMLIB LSSLIB LSTLIB LSLLIB'
do fx = 1 to words(fields)
   infld = word(fields, fx)
   list = space(translate(value(infld), '  ', "',"))
   inrecf1 = ''
   do ix = 1 to words(list)
      indsn = word(list, ix)
      if sysdsn("'"indsn"'") <> 'OK' then do
         warn = 'INITM004'
         iterate
      end
      if listdsi("'"indsn"'") > 4 then iterate
      inrecfm = sysrecfm
      cls = left(sysrecfm, 1)
      if cls = 'F' then cls = 'F'syslrecl
      if inrecf1 = '' then do
         inrecf1 = inrecfm
         cls1 = cls
      end
      else if cls \== cls1 then return 'INITM005'
   end
end
return warn

/*-------------------------------------------------------------------*/
/* nextseq: 10 more than the highest sequence number in the table.   */
/* The table is sorted on LSSEQ, so the last row has the highest.    */
/* TBBOTTOM reads that row into this procedure's own variables.      */
/*-------------------------------------------------------------------*/
nextseq: procedure expose intab
'TBBOTTOM' intab
if rc <> 0 then return 10
if \datatype(lsseq, 'W') then return 10
return lsseq + 10

/*-------------------------------------------------------------------*/
/* buildstack: build the initial command stack from the table, in    */
/* sequence order, and store it in the profile.                      */
/*-------------------------------------------------------------------*/
buildstack: procedure expose intab stackvar
'VGET (ZDEL)'
if rc <> 0 | zdel = '' then zdel = ';'
stk = 'ISPF'zdel'TSO %LSSCREEN *'
first = ''
'TBTOP' intab
do forever
   'TBSKIP' intab
   if rc <> 0 then leave
   stk = stk || zdel || "START 'CMD(%LSSCREEN" lsname") NEWAPPL(ISR)'"
   if first = '' then first = lsname
end
if first <> '' then stk = stk || zdel || 'SWAP' first
call value stackvar, stk
'VPUT ('stackvar') PROFILE'
return

/*-------------------------------------------------------------------*/
/* quit: report a failed table service and leave.                    */
/*-------------------------------------------------------------------*/
quit: procedure expose intab
parse arg insvc, inrc
'SETMSG MSG(INITM006)'
'TBEND' intab
exit 12
