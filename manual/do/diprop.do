* DASP 3.10, user manual, section 13.4: diprop
* Differences between two shares
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples
* This file saves data in the working folder.

sysuse bkf94I, clear
save data94, replace
sysuse bkf98I, clear
save data98, replace
diprop gse, file1(data94) hsize1(size) ///
      file2(data98) hsize2(size) dgra(1)
