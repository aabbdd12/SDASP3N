capture program drop add_data_examples
program define       add_data_examples
local cdir `c(pwd)'
local perd : sysdir PERSONAL
qui cd  "`perd'"
net from https://aabbdd12.github.io/SDASP3N/dasp3
net get     dasp_data, force
qui cd  "`cdir'"
end
