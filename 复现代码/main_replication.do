version 18
clear all
set more off
set linesize 200

global data "../原文与数据包/原始数据与代码/数据"
global results "../复现结果"
global run_heckman = 0

capture log close _all
log using "${results}/日志/主复现.log", replace text

capture file close results
file open results using "${results}/复现系数.csv", write replace text
file write results "table,model,variable,b,se,t,p,N,r2" _n

capture program drop emit_result
program define emit_result
    args table model variable
    capture scalar b = _b[`variable']
    if _rc {
        display "RESULT|`table'|`model'|`variable'|NA|NA|NA|NA|" e(N) "|" e(r2)
        file write results "`table',`model',`variable',,,,," (string(e(N),"%12.0f")) "," (string(e(r2),"%12.8f")) _n
        exit
    }

    capture scalar r2_value = e(r2)
    if r2_value == . {
        capture scalar r2_value = e(r2_p)
    }
    scalar se = _se[`variable']
    scalar tt = b / se
    capture scalar dfr = e(df_r)
    if dfr == . {
        scalar pp = 2 * normal(-abs(tt))
    }
    else {
        scalar pp = 2 * ttail(dfr, abs(tt))
    }

    display "RESULT|`table'|`model'|`variable'|" b "|" se "|" tt "|" pp "|" e(N) "|" r2_value
    file write results "`table',`model',`variable'," ///
        (string(b,"%16.10f")) "," ///
        (string(se,"%16.10f")) "," ///
        (string(tt,"%16.10f")) "," ///
        (string(pp,"%16.10f")) "," ///
        (string(e(N),"%12.0f")) "," ///
        (string(r2_value,"%16.10f")) _n
end

local controls Size Lev Growth Indep Top1 SOE Age PGDP CD ID

* ============================================================
* 表2：描述性统计
* ============================================================
use "${data}/基准回归数据.dta", clear
summarize Invest Digital Diversity Size Lev Growth Indep Top1 SOE Age PGDP CD ID, detail

* ============================================================
* 表3：基准回归与董事会背景多样性调节效应
* ============================================================
use "${data}/基准回归数据.dta", clear

reg Invest Digital, r
emit_result table3 M1 Digital

reg Invest Digital `controls', r
emit_result table3 M2 Digital

xi: reg Invest Digital `controls' i.countrycode i.year, r
emit_result table3 M3 Digital

xi: reg Invest Digital Diversity 交乘项1 `controls' i.countrycode i.year, r
emit_result table3 M4 Digital
emit_result table3 M4 Diversity
emit_result table3 M4 交乘项1

* ============================================================
* 表4：工具变量回归
* ============================================================
use "${data}/工具变量数据.dta", clear

xi: reg Digital 工具变量 `controls' i.countrycode i.year, r
emit_result table4 FS 工具变量

xi: ivreg2 Invest (Digital=工具变量) `controls' i.countrycode i.year, r first
emit_result table4 IV Digital

* ============================================================
* 表5：宽带中国试点政策（DID）
* ============================================================
use "${data}/宽带中国外生冲击检验数据.dta", clear

reg Invest treatpost, r
emit_result table5 M1 treatpost

reg Invest treatpost `controls', r
emit_result table5 M2 treatpost

xi: reg Invest treatpost `controls' i.countrycode i.year, r
emit_result table5 M3 treatpost

* ============================================================
* 表6：Probit-Heckman两阶段
* ============================================================
if ${run_heckman} == 1 {
    capture confirm file "${data}/Heckman两阶段第一阶段数据.dta"
    if _rc == 0 {
        use "${data}/Heckman两阶段第一阶段数据.dta", clear
        xi: probit ofdidum TradeOpen `controls' i.countrycode i.year, r
        emit_result table6 FS TradeOpen

        use "${data}/Heckman第二阶段匹配数字化转型数据.dta", clear
        xi: reg Invest Digital IMR `controls' i.countrycode i.year, r
        emit_result table6 SS Digital
        emit_result table6 SS IMR
    }
    else {
        display as error "Heckman requested but data are absent."
        exit 601
    }
}
else {
    display as text "SKIP: Table 6 (Heckman) is outside the required core replication."
}

* ============================================================
* 表7：机制检验
* ============================================================
use "${data}/机制检验：管理层短视数据.dta", clear
xi: reg MS Digital `controls' i.countrycode i.year, r
emit_result table7 MS Digital

use "${data}/机制检验：风险承担水平数据.dta", clear
xi: reg Risk Digital `controls' i.countrycode i.year, r
emit_result table7 Risk Digital

use "${data}/机制检验：代理成本数据.dta", clear
xi: reg ATO Digital `controls' i.countrycode i.year, r
emit_result table7 ATO Digital

* ============================================================
* 表8：数字化转型维度的异质性
* ============================================================
use "${data}/异质性分析：数字化转型维度数据.dta", clear

xi: reg Invest 战略引领评分 `controls' i.countrycode i.year, r
emit_result table8 Strategy 战略引领评分

xi: reg Invest 技术驱动评分 `controls' i.countrycode i.year, r
emit_result table8 Technology 技术驱动评分

xi: reg Invest 组织赋能评分 `controls' i.countrycode i.year, r
emit_result table8 Organization 组织赋能评分

* ============================================================
* 表9：所有制异质性
* ============================================================
use "${data}/基准回归数据.dta", clear

xi: reg Invest Digital `controls' i.countrycode i.year if SOE==1, r
emit_result table9 SOE Digital

xi: reg Invest Digital `controls' i.countrycode i.year if SOE==0, r
emit_result table9 NonSOE Digital

* ============================================================
* 表10：行业、非效率投资维度与进入模式异质性
* ============================================================
use "${data}/异质性分析：行业特征数据.dta", clear

xi: reg Invest Digital `controls' i.countrycode i.year if 是否是制造业=="C", r
emit_result table10 Manufacturing Digital

xi: reg Invest Digital `controls' i.countrycode i.year if 是否是制造业!="C", r
emit_result table10 NonManufacturing Digital

use "${data}/基准回归数据.dta", clear

xi: reg 海外投资过度 Digital `controls' i.countrycode i.year, r
emit_result table10 Overinvestment Digital

xi: reg 海外投资不足 Digital `controls' i.countrycode i.year, r
emit_result table10 Underinvestment Digital

xi: reg Invest Digital `controls' i.countrycode i.year if 绿地1或并购0==1, r
emit_result table10 Greenfield Digital

xi: reg Invest Digital `controls' i.countrycode i.year if 绿地1或并购0==0, r
emit_result table10 CrossBorderMA Digital

* ============================================================
* 附录稳健性：替换变量、缩短样本和剔除美国样本
* ============================================================
xi: reg Invest DT `controls' i.countrycode i.year, r
emit_result robust ReplaceVariable DT

xi: reg Invest DT Diversity 交乘项2 `controls' i.countrycode i.year, r
emit_result robust ReplaceVariableInteraction DT
emit_result robust ReplaceVariableInteraction Diversity
emit_result robust ReplaceVariableInteraction 交乘项2

xi: reg Invest Digital `controls' i.countrycode i.year if year>=2009 & year<=2019, r
emit_result robust ShorterWindow Digital

xi: reg Invest Digital `controls' i.countrycode i.year if countrycode!="USA", r
emit_result robust ExcludeUSA Digital

file close results
log close
