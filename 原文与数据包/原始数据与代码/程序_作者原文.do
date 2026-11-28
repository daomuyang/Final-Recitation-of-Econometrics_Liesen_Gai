***中国工业经济2024年第1期-衣长军，赵晓阳《数字化转型能否提升跨国企业海外投资效率——基于中国跨国企业层面的微观证据》***

***表2：描述性统计分析***
use 基准回归数据.dta,clear

sum Invest Digital Diversity Size Lev Growth Indep  Top1  SOE Age PGDP  CD ID

***表3第（3）列主效应回归分析***
use 基准回归数据.dta,clear

xi:reg Invest Digital Size Lev Growth Indep  Top1  SOE Age PGDP  CD ID i.countrycode i.year, r 

outreg2 using file1.doc, tstat dec(4) title("t-statistics!") append replace

***表3第（4）列调节效应回归分析***
use 基准回归数据.dta,clear

xi:reg Invest Digital Diversity 交乘项1 Size Lev Growth Indep  Top1  SOE Age PGDP  CD ID i.countrycode i.year, r

outreg2 using file1.doc, tstat dec(4) title("t-statistics!") append replace

***表4工具变量回归分析***
use 工具变量数据.dta,clear

xi:reg Digital 工具变量 Size Lev Growth Indep  Top1  SOE Age PGDP  CD ID i.countrycode i.year, r

xi:ivreg2 Invest  (Digital =工具变量) Size Lev Growth Indep  Top1  SOE Age PGDP  CD ID i.countrycode i.year, r first

***表5宽带中国试点政策回归分析***
use 宽带中国外生冲击检验数据.dta,clear

xi:reg Invest treatpost Size Lev Growth Indep  Top1  SOE Age PGDP  CD ID i.countrycode i.year, r 

***表6Heckman两阶段回归***
use Heckman两阶段第一阶段数据.dta,clear
xi:probit ofdidum TradeOpen Size Lev Growth Indep  Top1  SOE Age PGDP  CD ID  i.countrycode i.year, r 

use Heckman第二阶段匹配数字化转型数据.dta,clear
xi:reg Invest Digital IMR Size Lev Growth Indep  Top1  SOE Age PGDP  CD ID i.countrycode i.year, r 


***表7第（1）列：影响机制分析-抑制管理层短视***
use 机制检验：管理层短视数据.dta,clear

xi:reg MS Digital Size Lev Growth Indep  Top1  SOE Age PGDP  CD ID i.countrycode i.year, r

***表7第（2）列：影响机制分析-提高风险承担水平***
use 机制检验：风险承担水平数据.dta,clear

xi:reg Risk Digital Size Lev Growth Indep  Top1  SOE Age PGDP  CD ID i.countrycode i.year, r

***表7第（3）列：影响机制分析-降低代理成本***
use 机制检验：代理成本数据.dta,clear

xi:reg ATO Digital Size Lev Growth Indep  Top1  SOE Age PGDP  CD ID i.countrycode i.year, r

***表8异质性分析-数字化转型维度***
use 异质性分析：数字化转型维度数据.dta,clear

xi:reg Invest 战略引领评分 Size Lev Growth Indep  Top1  SOE Age PGDP  CD ID i.countrycode i.year, r 

xi:reg Invest 技术驱动评分 Size Lev Growth Indep  Top1  SOE Age PGDP  CD ID i.countrycode i.year, r 

xi:reg Invest 组织赋能评分 Size Lev Growth Indep  Top1  SOE Age PGDP  CD ID i.countrycode i.year, r 

***表9异质性分析-企业所有权性质***
use 基准回归数据.dta,clear

xi:reg Invest Digital Size Lev Growth Indep  Top1  SOE Age PGDP  CD ID i.countrycode i.year if SOE==1,r 

xi:reg Invest Digital Size Lev Growth Indep  Top1  SOE Age PGDP  CD ID i.countrycode i.year if SOE==0,r 

***表10第（1）-（2）列：异质性分析-行业特征***
use 异质性分析：行业特征数据.dta,clear

xi:reg Invest Digital Size Lev Growth Indep  Top1  SOE Age PGDP  CD ID i.countrycode i.year if  是否是制造业 =="C", r

xi:reg Invest Digital Size Lev Growth Indep  Top1  SOE Age PGDP  CD ID i.countrycode i.year if  是否是制造业 !="C", r

***表10第（3）-（4）列：异质性分析-海外投资维度***
use 基准回归数据.dta,clear

xi:reg 海外投资过度 Digital Size Lev Growth Indep  Top1  SOE Age PGDP  CD ID i.countrycode i.year, r

xi:reg 海外投资不足 Digital Size Lev Growth Indep  Top1  SOE Age PGDP  CD ID i.countrycode i.year, r

***表10第（5）-（6）列：异质性分析-海外投资模式***
use 基准回归数据.dta,clear

xi:reg Invest Digital Size Lev Growth Indep  Top1  SOE Age PGDP  CD ID i.countrycode i.year if  绿地1或并购0 ==1, r

xi:reg Invest Digital Size Lev Growth Indep  Top1  SOE Age PGDP  CD ID i.countrycode i.year if  绿地1或并购0 ==0, r

***附录：稳健性检验:替换变量测量方式***
use 基准回归数据.dta,clear

xi:reg Invest DT Size Lev Growth Indep  Top1  SOE Age PGDP  CD ID i.countrycode i.year, r

xi:reg Invest DT Diversity 交乘项2 Size Lev Growth Indep  Top1  SOE Age PGDP  CD ID i.countrycode i.year, r

***附录：稳健性检验:排除国际经济政策不确定性影响***
use 基准回归数据.dta,clear

keep if year<2020
keep if year>2008

xi:reg Invest Digital Size Lev Growth Indep  Top1  SOE Age PGDP  CD ID i.countrycode i.year, r

use 基准回归数据.dta,clear

xi:reg Invest Digital Size Lev Growth Indep  Top1  SOE Age PGDP  CD ID i.countrycode i.year if countrycode!="USA", r

