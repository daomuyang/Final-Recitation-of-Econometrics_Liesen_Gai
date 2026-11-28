version 18
clear all
set more off
set linesize 200

global data "../原文与数据包/原始数据与代码/数据"
capture log close _all
log using "../复现结果/日志/表9组间差异检验.log", replace text

use "${data}/基准回归数据.dta", clear
local controls Size Lev Growth Indep Top1 SOE Age PGDP CD ID

* 原文未披露组间差异检验的具体实现；这里用国家层面聚类的固定效应分组模型
* 和1000次置换检验，对复现者可见数据做透明的补充核验。
bdiff, group(SOE) ///
    model(reghdfe Invest Digital `controls', absorb(countrycode year) vce(cluster countrycode)) ///
    reps(1000) seed(20261104) detail

log close
