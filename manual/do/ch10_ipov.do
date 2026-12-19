* DASP 3.10, user manual, section 10.1: ipov
* Poverty in one distribution
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* A first estimate
*------------------------------------------------------------------------------
sysuse bkf94I, clear
ipov exppc, hsize(size) pline(41099)


*------------------------------------------------------------------------------
* The poverty line
*------------------------------------------------------------------------------
generate z = cond(zone==1, 38000, 45000)
ipov exppc, hsize(size) hgroup(zone) pline(z)


*------------------------------------------------------------------------------
* Exercise: How poor was Burkina Faso in 1994?
*------------------------------------------------------------------------------
sysuse bkf94I, clear
ipov exppc expeq, hsize(size) pline(41099)                  // 1
ipov exppc, hsize(size) opl(median) prop(60)                // 2
ipov exppc, hsize(size) hgroup(sex) pline(41099)            // 3
ipov exppc, hsize(size) hgroup(sex) pline(41099) level(99) dec(3)   // 4
