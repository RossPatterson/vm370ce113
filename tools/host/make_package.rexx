/* Make a package's product tape. */
Parse arg ProductName .

/* This program is invoked logged in as OPERATOR. */

'hercctl "/AUTOLOG CMSUSER" -w "Ready;"'
'hercctl "devinit 481 tapes/' || ProductName || '.aws'
'sleep 5' /* Because devinit is timing sensitive. :-( */
'hercctl "/ATTACH 481 CMSUSER 181" -w "Ready;"'
'hercctl "/DISCONN" -w "DISCONNECT AT"'
'hercctl "/LOGON CMSUSER CMSUSER" -w "RECONNECTED AT"'
'hercctl "/BEGIN"'
'hercctl "/ACCESS 191 A (ERASE" -w "Ready;"'
'hercctl "/ACCESS 192 D (ERASE" -w "Ready;"'
'hercctl "/ACCESS 193 E (ERASE" -w "Ready;"'
'hercctl "/ACCESS 194 F (ERASE" -w "Ready;"'
'hercctl "/ACCESS 195 G (ERASE" -w "Ready;"'
'hercctl "/VMFPLC2 WTM 2"-w "Ready;"'
'hercctl "/VMFPLC2 REW" -w "Ready;"'

Address SYSTEM 'pwd' with output stem X.
BaseDir = X.1 || '/../..' /* Up 2 from "gitdir/tools/host" */
Address SYSTEM 'mktemp --directory --tmpdir=/tmp/make_package/' with output stem X.
DataDir = X.1

'cd' BaseDir || '/packages/' || ProductName '& rexx maketape "' || BaseDir || '" "' || DataDir || '"'

'hercctl "/LOGOFF" -w "LOGOFF AT"'
'hercctl "/LOGON OPERATOR OPERATOR" -w "RECONNECTED AT"'
'hercctl "devinit 481 dummy'
'sleep 5' /* Because devinit is timing sensitive. :-( */

Exit 0


Error:
Parse source . . Myname .
Say 'Error' RC 'in' Myname 'line' SigL':' SourceLine(SigL)
Exit RC