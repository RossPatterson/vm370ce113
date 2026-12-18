/* Make the bREXX product tape. */
Arg BaseDir DataDir .

Signal on Error

/* Upload the package files to CMS. */
'vma -a -t' DataDir || '\files.vmarc' 'brexx.memo install.exec maketape.exec'
'unzip -j' DataDir || '\brexx.zip' DataDir || '\brexxbin.vmarc' DataDir || '\brexxsrc.vmarc'
BaseDir || '\tools\host\upload_file.rexx' DataDir || '\brexxbin.vmarc' 'CMSUSER'
BaseDir || '\tools\host\upload_file.rexx' DataDir || '\brexxsrc.vmarc' 'CMSUSER'
BaseDir || '\tools\host\upload_file.rexx' DataDir || '\files.vmarc' 'CMSUSER'
'rm' DataDir || '\brexx.zip' DataDir || '\brexxbin.vmarc' DataDir || '\brexxsrc.vmarc' DataDir || '\files.vmarc'

/* Do all the real work. */
'hercctl "/MAKETAPE" -w "Ready;"'

Exit 0


Error:
Parse source . . Myname .
Say 'Error' RC 'in' Myname 'line' SigL':' SourceLine(SigL)
Exit RC