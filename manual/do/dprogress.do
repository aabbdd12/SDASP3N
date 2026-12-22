* DASP 3.10, user manual, section 9.14: dprogress
* Progressivity by taxes
*
* Run the lines in their order, one block after the other.
* The data come with DASP. If sysuse does not find them, type once: add_data_examples


*------------------------------------------------------------------------------
* The value added tax of Mexico
*------------------------------------------------------------------------------
sysuse vat_source_mx_2012, clear
svyset _n [pweight=factor_hog]
label variable iva1_eq  "Food and drinks"
label variable iva2_eq  "Home services"
label variable iva3_eq  "Transport"
label variable iva4_eq  "Household goods"
label variable iva5_eq  "Clothing"
label variable iva6_eq  "Leisure"
label variable iva7_eq  "Communications"
label variable iva8_eq  "Education"
label variable iva9_eq  "Health"
label variable iva10_eq "Hotels and others"
dprogress iva1_eq-iva10_eq, grossinc(Xeq_12) dec(3)

dprogress iva1_eq-iva10_eq, grossinc(Xeq_12) dgra(1)


*------------------------------------------------------------------------------
* Exercise: Without the tax on food
*------------------------------------------------------------------------------
dprogress iva2_eq-iva10_eq, grossinc(Xeq_12) ///
          dste(0) dec(3)
