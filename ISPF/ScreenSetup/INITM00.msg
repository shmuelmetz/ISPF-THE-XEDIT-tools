INITM000  'Screen table saved'        .ALARM=NO  .TYPE=NOTIFY
'Table LSTABLE saved; the screens will be created the next time ISPF starts.'
INITM001  'Invalid command'           .ALARM=YES .TYPE=WARNING
'&INCMD is not a valid command here.  Primary commands: ADD, CANCEL.'
INITM002  'Duplicate screen name'     .ALARM=YES .TYPE=WARNING
'Screen &LSNAME is already in the table.'
INITM003  'Screen name not allowed'   .ALARM=YES .TYPE=WARNING
'A screen name must be 2 to 8 characters and cannot be NEXT, PREV or LIST.'
INITM004  'Data set not found'        .ALARM=NO  .TYPE=NOTIFY
'&INDSN (&INFLD) does not exist or is not cataloged; the row was saved anyway.'
INITM005  'Mixed record formats'      .ALARM=YES .TYPE=WARNING
'&INDSN is &INRECFM, &INFLD starts with &INRECF1..  One ddname, one format.'
INITM006  'Table service failed'      .ALARM=YES .TYPE=CRITICAL
'&INSVC for table LSTABLE failed with return code &INRC..'
INITM007  'No such screen'            .ALARM=YES .TYPE=WARNING
'Screen &LSNAME is not in table LSTABLE.  Run INITTAB to define it.'
INITM008  'Library not used'          .ALARM=YES .TYPE=WARNING
'&INDSN (&INFLD) is &INRECFM, unlike &INRECF1; it was left out of this screen.'
