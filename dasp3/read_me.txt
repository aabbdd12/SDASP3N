

To install DASP 3.10: 

1-	Load the zipped folder dasp31: https://aabbdd12.github.io/SDASP3N/dasp31.rar
2-	unzip and copy the folder in a given directory, ex: C:/temp/dasp31
3-	run the following Stata commands:

set more off
net from C:/temp/dasp31
net install dasp_p1, force
net install dasp_p2, force
net install dasp_p3, force
net install dasp_p4, force
net install dasp_p5, force
net install dasp_p6, force
cap adddmenu profile.do _daspmenu
cap add_data_examples




 