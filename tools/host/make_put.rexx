/* Make the PUT tape. */

Signal on Error

Parse source . . Myname .
Address SYSTEM 'dirname "' || Myname || '"' with output stem X.
BaseDir = X.1 || '/../..'

'hercctl "/LOGON OPERATOR OPERATOR" -w "RECONNECTED AT"'
'hercctl "/BEGIN" -w "Ready;"'
'hercctl "/ATTACH 481 OPERATOR 181" -w "Ready;"'
'hercctl "/ATTACH 482 OPERATOR 182" -w "Ready;"'
'hercctl "devinit 481 tapes/put.aws" -w HHC..."'
'sleep 5'

/* Write file 1. */
'vma -a -t -c temp.vmarc product_tapes.txt,PRODUCT.TAPELIST.A'
'./upload_file.rexx temp.vmarc OPERATOR'
'hercctl "/VMARC UNPK TEMP VMARC A" -w "Ready;"'
'hercctl "/VMFPLC2 REW (TAP1" -w "Ready;"'
'hercctl "/VMFPLC2 DUMP PRODUCT TAPELIST A" -w "Ready;"'
'hercctl "/VMFPLC2 DUMP VMFPLC2 MODULE   S" -w "Ready;"'
'hercctl "/VMFPLC2 WTM" -w "Ready;"'
'hercctl "/ERASE TEMP    VMARC    A" -w "Ready;"'
'hercctl "/ERASE PRODUCT TAPELIST A" -w "Ready;"'
'rm temp.vmarc'

/* Write the product tapes. */
'hercctl "/FILEDEF OUTMOVE TAP1 ( PERM BLOCK 32760" -w "Ready;"'
'hercctl "/FILEDEF INMOVE  TAP2 ( PERM BLOCK 32760" -w "Ready;"'
Address SYSTEM 'cat product_tapes.txt' with output stem ProdTapes.
Do I = 1 to ProdTapes.0
	If Strip(ProdTapes.I) = '' | Left(Strip(ProdTapes.I), 1) = '*' then Iterate
	Parse var ProdTapes.I Product . FileCount FileName .
	'hercctl "devinit 482' BaseDir || '/tapes/' ||FileName 'ro" -w HHC..."'
	'sleep 5'
	Address SYSTEM ,
		'hercctl "/PIPE command VMFPLC2 SCAN ( TAP2 TERM EOT |' ,
			'locate w1 /END-OF-FILE/ | count lines | console" -w "Ready;"' ,
		with output stem X.
	TapeFiles = X.1 - 1
	If TapeFiles \= FileCount) then ,
		Call Exit 1, 'Product tape' FileName 'has' TapeFiles 'files; expected' FileCount
	'hercctl "/VMFPLC2 REW (TAP2" -w "Ready;"'
	Do FileCount
		'hercctl "/MOVEFILE" -w "Ready;"'
		'hercctl "/VMFPLC2 WTM" -w "Ready;"'
	End
End
'hercctl "/VMFPLC2 WTM 2" -w "Ready;"'
Call Exit 0


Exit:
Say Arg(2)
'hercctl "/DETACH 181 182" -w "Ready"' /* Ignore errors */
'hercctl "devinit 481 dummy"' /* Ignore errors */
'hercctl "devinit 482 dummy"' /* Ignore errors */
'sleep 5'
Exit Arg(1)


Error:
Say 'Error' RC 'in' Myname 'line' Sigl':' SourceLine(SigL)
Call Exit RC
