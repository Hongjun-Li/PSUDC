"""Build a standalone six-case judging workbook from the checked hourly export."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
import re
from xml.sax.saxutils import escape
import pandas as pd
import numpy as np
import openpyxl as xl
from openpyxl.utils import get_column_letter as L
from openpyxl.styles import Font, PatternFill, Alignment, Border, Side
from openpyxl.worksheet.hyperlink import Hyperlink
from openpyxl.worksheet.page import PageMargins
from openpyxl.chart import ScatterChart, Series, Reference
from openpyxl.chart.data_source import NumData, NumVal
from openpyxl.chart.label import DataLabelList
from openpyxl.chart.shapes import GraphicalProperties
from openpyxl.drawing.spreadsheet_drawing import TwoCellAnchor, AnchorMarker
from openpyxl.drawing.line import LineProperties
from openpyxl.chart.axis import ChartLines

P = Path(__file__).resolve().parent/'Reports/v28/six_cases'
OUT = P/'ASHRAE_Six_Case_Model.xlsx'
D = pd.read_csv(P/'ashrae_six_cases_8760.csv')
ref = pd.read_excel(P/'ashrae_report.xlsx',sheet_name='Summary').set_index('case')
cases = ['Dry30','Dry40','Evap30','Evap40','Hybrid30','Hybrid40']
assert (D.Hour_of_year.to_numpy()==np.arange(1,8761)).all()
for case in cases:
    np.testing.assert_allclose(D[case+'_IT_kWh'],D.Dry30_IT_kWh,atol=.001)
names = ['Instructions','Input Data','8760 Weather','IT Load','Dry Cooling','Evaporative Cooling',
         'Hybrid Cooling','Energy–Water Comparison','Executive Dashboard','Assumptions and References']
wb=xl.Workbook()
wb.remove(wb.active)
sheets=[wb.create_sheet(n) for n in names]
guide,inp,weather,it,dry,evap,hyb,comp,dash,notes=sheets
NAVY='12314A'; TEAL='056E72'; PALE='E0F3F0'; WHITE='FFFFFF'; DARK='19364B'; GRAY='536C7E'
LIGHT='F0F5F8'; GOLD='FFF0D9'; BLUE='195EA8'
colors=['3474B3','118464','C96C19']
num='#,##0.00'; whole='#,##0'; dec='0.000'; pct='0.0%'; usd='"$"#,##0.00'
cache={s.title:{} for s in sheets}
body={}
def cell(s,r,c,v,fmt=None,bg=None,fg=DARK,bold=False,size=10,align=None,wrap=False):
    q=s.cell(r,c,v)
    q.font=Font(name='Calibri',size=size,color=fg,bold=bold)
    if bg:q.fill=PatternFill('solid',fgColor=bg)
    q.alignment=Alignment(horizontal=align or ('right' if isinstance(v,(float,int,np.number)) else 'left'),
                          vertical='center',wrap_text=wrap,indent=0 if align=='center' else 1)
    if fmt:q.number_format=fmt
    return q
def span(s,r,a,b,v,bg=LIGHT,fg=DARK,bold=False,size=10,align='left',wrap=True):
    if b>a:s.merge_cells(start_row=r,end_row=r,start_column=a,end_column=b)
    return cell(s,r,a,v,None,bg,fg,bold,size,align,wrap)
def formula(s,r,c,expr,result,fmt=num,bg=None,bold=False,align='right',end=None,size=10,fg=DARK):
    if end and end>c:s.merge_cells(start_row=r,end_row=r,start_column=c,end_column=end)
    q=cell(s,r,c,'='+expr,fmt,bg or (LIGHT if r%2==0 else WHITE),fg,bold,size,align,True)
    cache[s.title][q.coordinate]=result
    return q
def head(s,r,labels):
    for i,x in enumerate(labels,1):cell(s,r,i,x,None,NAVY,WHITE,True,10,'center',True)
    s.row_dimensions[r].height=32
def band(s,r,n,text,color=TEAL):
    span(s,r,1,n,text,color,WHITE,True,11)
    s.row_dimensions[r].height=22
def link(q,sheet,addr='A1'):
    q.hyperlink=Hyperlink(ref=q.coordinate,location=f"'{sheet.title}'!{addr}",display=str(q.value))
def setup(s,widths,title,sub,accent=TEAL,zoom=85):
    n=len(widths)
    s.sheet_view.showGridLines=False
    s.sheet_view.zoomScale=zoom
    s.sheet_properties.pageSetUpPr.fitToPage=True
    s.sheet_properties.tabColor=accent
    s.page_setup.orientation='landscape';s.page_setup.paperSize=s.PAPERSIZE_A3
    s.page_setup.fitToWidth=1;s.page_setup.fitToHeight=1
    s.page_margins=PageMargins(left=.3,right=.3,top=.4,bottom=.4,header=.15,footer=.15)
    s.oddFooter.left.text='ASHRAE  /  Graduate design competition     •     PSUDC'
    s.oddFooter.right.text='&A    |    &P'
    s.sheet_format.defaultRowHeight=20
    for j,w in enumerate(widths,1):s.column_dimensions[L(j)].width=w
    span(s,1,1,n,f'{sheets.index(s)+1:02}    /    {title}',NAVY,WHITE,True,17)
    s.row_dimensions[1].height=34
    span(s,2,1,n,sub,PALE,TEAL,True,10)
    s.row_dimensions[2].height=29
def note(s,r,n,label,text,h=36):
    cell(s,r,1,label,None,LIGHT,TEAL,True,10,'left',True)
    span(s,r,2,n,text,WHITE,DARK)
    s.row_dimensions[r].height=h
def jump(s,r,n,target):
    link(span(s,r,1,n,'Open '+target.title+'  →',PALE,TEAL,True),target)
def prepare_body(s,start,df,formats):
    assert np.isfinite(df.to_numpy()).all()
    styles=[]
    for j,f in enumerate(formats,1):
        q=cell(s,start,j,0,f,None,GRAY,False,9,'right')
        styles.append(q.style_id)
    del s._cells[start,1]
    for j in range(2,len(formats)+1):del s._cells[start,j]
    body[s.title]=(start,df.to_numpy(),styles)
    s.print_area=f'A1:{L(len(formats))}{start-2}'

setup(guide,[30,19,19,19,19,19],'Cooling system evaluation','Graduate design competition    /    Six optimized cases    /    8,760 hours    /    15 MW mean IT load')
link(span(guide,4,1,3,'01    Open executive dashboard  →',TEAL,WHITE,True,13,'center'),dash)
link(span(guide,4,4,6,'02    Compare all six cases  →',NAVY,WHITE,True,13,'center'),comp)
guide.row_dimensions[4].height=34
band(guide,6,6,'How to review the model')
for i,desc in enumerate([
    'Edit blue cells to test utility prices, emissions, upstream water intensity or equipment prices.',
    'Review the common hour-end outdoor dry-bulb and wet-bulb temperatures for the IAD weather year.',
    'Check the common IT profile and the 12 monthly energy totals.',
    'Compare Dry30 and Dry40. Review hourly results below the annual and monthly tables.',
    'Compare Evap30 and Evap40. Check tower evaporation, drift and blowdown.',
    'Compare Hybrid30 and Hybrid40. Dry and wet heat rejection can occur simultaneously.',
    'Review every required output, equipment costs, payback, four ranks and annual reconciliation.',
    'Read the recommendation, individual winners and the six-point energy–water chart.',
    'Review the equations, control assumptions, data sources and sampling limitations.'],1):
    link(cell(guide,i+6,1,names[i],None,PALE,TEAL,True,10,'left',True),sheets[i])
    span(guide,i+6,2,6,desc,LIGHT if i%2 else WHITE)
    guide.row_dimensions[i+6].height=31
band(guide,17,6,'Scope and conventions')
note(guide,18,6,'Case names','30 and 40 indicate the facility-water supply (FWS) setpoint in °C. All six annual cases use the proposed optimized control sequence.')
note(guide,19,6,'Model boundary','Excel aggregates the embedded hourly simulation results. Changes to weather, IT load, controls or equipment sizing require a new thermal simulation and export.')
note(guide,20,6,'Operating hours','The model integrates fractional hours. Economizer and mechanical operation can overlap. Count the individual activities independently.')
note(guide,21,6,'Reading the file','Blue text on light blue marks editable inputs. All results are embedded. No external links or macros are required. Hourly tables are excluded from summary print areas.')
note(guide,22,6,'Decision rule','The dashboard uses equal ranks for cooling electricity, potable water, annual operating cost and operational carbon. Capital costs are reported separately.')
guide.print_area='A1:F22'

setup(inp,[32,18,21,15,15,16,18],'Input data','Blue cells are editable. Utility inputs affect operating metrics. Equipment prices affect capital costs only.')
band(inp,4,7,'Utility and financial assumptions')
inputs=[
('Electricity',.07,'USD/kWh','Applied to annual facility electricity.'),
('Demand charge',12,'USD/kW/month','Applied to each monthly peak hourly facility demand.'),
('Potable water',4.35,'USD/kgal','Applied to total potable makeup.'),
('Sewer',9.88,'USD/kgal','Applied to blowdown only.'),
('Grid carbon',.277,'kg CO₂e/kWh','Facility electricity, including IT.'),
('Water supply carbon',1.74,'kg CO₂e/kgal','Potable supply and treatment.'),
('Wastewater carbon',1.44,'kg CO₂e/kgal','Wastewater treatment.'),
('Upstream water intensity',4.52,'L/kWh','Assumed generation water per kWh of facility electricity.'),
('Volume conversion',3.785411784,'m³/kgal','One thousand US gallons. Fixed conversion.'),
('Study period',20,'years','Simple constant-cost comparison, undiscounted.')]
for i,(name,v,u,desc) in enumerate(inputs,5):
    cell(inp,i,1,name,bg=LIGHT,bold=True)
    cell(inp,i,2,v,'0.000000000' if i==13 else '0' if i==14 else '0.000',LIGHT if i==13 else 'E6F1FF',DARK if i==13 else BLUE,True)
    cell(inp,i,3,u,align='center')
    span(inp,i,4,7,desc,WHITE,GRAY)
    inp.row_dimensions[i].height=26
band(inp,16,7,'Equipment budget   /   Installed counts per cooling system')
head(inp,17,['Equipment','Unit price (USD)','Dry units','Evap units','Hybrid units','Capacity','Basis'])
equipment=[('Open cooling tower',600000,0,5,5,'—'),('Dry cooler',2100000,5,0,5,'—'),
           ('Water-cooled chiller',3300000,5,5,5,'—'),('Plate-and-frame HX',300000,5,5,5,'4 MW'),('Liquid-to-liquid CDU',1500000,9,9,9,'2 MW')]
for r,row in enumerate(equipment,18):
    for j,v in enumerate([*row,'Per unit'],1):
        cell(inp,r,j,v,whole if j==2 else None,'E6F1FF' if j==2 else LIGHT,BLUE if j==2 else DARK,j==2,10,'left' if j==1 else 'center')
cell(inp,23,1,'Equipment CAPEX (USD)',bg=PALE,bold=True)
cap=[42000000,34500000,45000000]
for j,v in enumerate(cap,3):
    formula(inp,23,j,f'SUMPRODUCT($B$18:$B$22,{L(j)}18:{L(j)}22)',v,whole,PALE,True)
note(inp,25,7,'Budget scope','Team estimates for the five listed equipment types. Excludes installation, replacement, financing, maintenance, escalation and residual value.')
jump(inp,27,7,comp)
from openpyxl.worksheet.datavalidation import DataValidation
for cells,typ,limit in [('B5:B12 B18:B22','decimal',0),('B14','whole',1)]:
    dv=DataValidation(type=typ,operator='greaterThanOrEqual',formula1=str(limit),showErrorMessage=True)
    dv.error='Enter a valid nonnegative price or factor and a positive study period.'
    inp.add_data_validation(dv)
    for area in cells.split():dv.add(area)

setup(weather,[16,14,14,16,16,22,22],'8760 weather','IAD weather year    /    Hour-end outdoor temperatures in °C    /    One record per simulation hour')
setup(it,[17,15,14,16,16,22,20],'IT load','Traditional Cloud profile    /    The same hourly IT energy is used in all six cases.')
head(weather,4,['Month','Hours','Dry min °C','Dry mean °C','Dry max °C','Wet mean °C','Wet max °C'])
head(it,4,['Month','Hours','Min kW','Mean kW','Max kW','IT energy (MWh)','Annual share'])
mon='Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec'.split()
it_kwh=D.Dry30_IT_kWh.sum()
months=[]
for i,month in enumerate(mon):
    frame=D[D.Month==i+1]
    a,b=frame.index[0],frame.index[-1]
    months.append((a,b))
    for s in [weather,it]:
        r=5+i
        cell(s,r,1,month,bold=True,bg=LIGHT)
        formula(s,r,2,f'COUNT(A{21+a}:A{21+b})',len(frame),whole)
        stats=[('F','MIN'),('F','AVERAGE'),('F','MAX'),('G','AVERAGE'),('G','MAX')] if s==weather else [('F','MIN'),('F','AVERAGE'),('F','MAX'),('F','SUM')]
        for j,(key,fn) in enumerate(stats,3):
            v=frame[('dryBulb_degC_end' if key=='F' else 'wetBulb_degC_end') if s==weather else 'Dry30_IT_kWh']
            val={'MIN':v.min,'MAX':v.max,'AVERAGE':v.mean,'SUM':v.sum}[fn]()
            scale=fn=='SUM'
            formula(s,r,j,f'{fn}({key}{a+21}:{key}{b+21})'+('/1000' if scale else ''),val/1000 if scale else val,num)
        if s==it:formula(s,r,7,f'F{r}/$F$17',frame.Dry30_IT_kWh.sum()/it_kwh,pct)
for s in [weather,it]:
    cell(s,17,1,'Annual',bg=PALE,bold=True)
    for j,fn in enumerate((['SUM','MIN','AVERAGE','MAX','AVERAGE','MAX'] if s==weather else ['SUM','MIN','AVERAGE','MAX','SUM','SUM']),2):
        vals=[cache[s.title][L(j)+str(r)] for r in range(5,17)]
        if fn=='AVERAGE':
            expr=f'SUMPRODUCT(B5:B16,{L(j)}5:{L(j)}16)/B17'
            val=sum(v*(b-a+1) for v,(a,b) in zip(vals,months))/8760
        else:
            expr=f'{fn}({L(j)}5:{L(j)}16)'
            val={'SUM':sum,'MIN':min,'MAX':max}[fn](vals)
        formula(s,17,j,expr,val,whole if j==2 else pct if j==7 and s==it else num,PALE,True)
    band(s,19,7,'Hourly records    /    Hour 1 covers 00:00 to 01:00 on 1 January')
    head(s,20,['Hour of year','Month','Day','Start hour','End hour']+(['Dry bulb (°C)','Wet bulb (°C)'] if s==weather else ['IT energy (kWh)','IT mean (kW)']))
    extra=['dryBulb_degC_end','wetBulb_degC_end'] if s==weather else ['Dry30_IT_kWh']*2
    prepare_body(s,21,D[list(D.columns[:5])+extra],[whole]*5+[num,num])
    s.freeze_panes='B3'

keys=['cooling_kWh','cooling_avg_kW','facility_avg_kW','chiller_kWh','pump_kWh','fan_kWh',
      'potable_m3','evaporation_m3','blowdown_m3','drift_m3','H_dryReject','H_economizer','H_wetReject','H_mechanical','H_fullFC','H_partialFC','H_FWHigh','T_FWS_degC_end']
headers=['Hour','Cooling kWh','Cooling kW','Facility kW','Chiller kWh','Pump kWh','Fan kWh','Makeup m³','Evap. m³','Blowdown m³','Drift m³','Dry h','Econ. h','Wet h','Mech. h','Full FC h','Partial h','High FWS h','FWS °C']
metrics=['Cooling electricity (MWh)','Peak cooling demand (kW)','Potable water (m³)','Dry cooling (h)','Economizer (h)','Wet operation (h)','Mechanical cooling (h)',
         'Energy charge (USD)','Demand charge (USD)','Electricity total (USD)','Water supply (USD)','Sewer (USD)','Water + sewer (USD)','Annual OPEX (USD)','Operational carbon (t CO₂e)','PUE','Site WUE (L/kWh IT)','Source WUE (L/kWh IT)',
         'Facility electricity (MWh)','Chillers (MWh)','Pumps (MWh)','Fans (MWh)','Evaporation (m³)','Blowdown (m³)','Drift (m³)','Full free cooling (h)','Partial free cooling (h)','FWS high (h)','Peak sampled FWS (°C)']
formats=[num]*len(metrics)
for i in [15,16,17]:formats[i]=dec
annual={}
for z,s in enumerate([dry,evap,hyb]):
    pair=cases[2*z:2*z+2]
    setup(s,[12]*19,' / '.join(pair)+'    •    Annual performance','Optimized controls    /    Annual totals link to hourly records below. Peak facility demand is calculated separately for each month.',colors[z],75)
    band(s,4,19,'Annual results and monthly demand peaks',colors[z])
    for a,b,v in [(1,3,'Performance metric'),(4,5,pair[0]),(6,7,pair[1]),(9,10,'Billing month'),(11,12,pair[0]+'   kW'),(13,14,pair[1]+'   kW'),(15,16,pair[0]+'   USD'),(17,18,pair[1]+'   USD')]:
        span(s,5,a,b,v,NAVY,WHITE,True,10,'center')
    for i,label in enumerate(metrics):
        span(s,6+i,1,3,label,PALE if i in [0,13,14] else LIGHT,DARK,True)
    for i,m in enumerate(mon):span(s,6+i,9,10,m,LIGHT,TEAL,True)
    span(s,18,9,10,'Annual',PALE,TEAL,True)
    for r,txt in [(20,'Hourly demand and utility billing'),(26,'Operating hours and data checks')]:
        span(s,r,9,18,txt,colors[z],WHITE,True)
    for r,txt in [(21,'Peak cooling demand uses the highest one-hour average cooling power. Demand charges use the maximum hourly facility power in each month.'),
                  (23,'The weather and IT tabs use the same hour numbers as the two blocks below. Each block runs from hour 1 through hour 8,760.'),
                  (27,'The economizer can operate with a running chiller. Hybrid towers and dry coolers may also operate simultaneously. The activity hours are not additive.'),
                  (29,'FWS high is the model integral above setpoint + 0.5 °C. The maximum FWS temperature uses hourly end samples and can miss brief excursions.'),
                  (31,'Small differences between the sum of component energies and cooling energy reflect the precision of separate simulation meters.')]:
        span(s,r,9,18,txt,LIGHT);s.row_dimensions[r].height=30
    link(span(s,34,9,18,'Return to comparison  →',PALE,TEAL,True),comp)
    frames=[]
    for idx,case in enumerate(pair):
        start=38+idx*8760
        end=start+8759
        link(span(s,36,1+idx*9,9+idx*10,f'{case}    /    Jump to hourly records  ↓',colors[z],WHITE,True),s,f'A{start}')
        frame=D[[case+'_'+k for k in keys]].copy()
        frame.columns=keys
        frame.insert(0,'Hour',D.Hour_of_year)
        frame.insert(0,'Case',30+idx*10)
        frames.append(frame)
        c=4+idx*2
        letter=L(c)
        peakcol=11+idx*2
        fees=0
        for i,(a,b) in enumerate(months):
            peak=frame.facility_avg_kW.iloc[a:b+1].max()
            fees+=peak*12
            formula(s,i+6,peakcol,f'MAX(E{start+a}:E{start+b})',peak,end=peakcol+1)
            formula(s,i+6,peakcol+4,f"{L(peakcol)}{i+6}*'Input Data'!$B$6",peak*12,end=peakcol+5)
        for j,fn,val in [(peakcol,'MAX',frame.facility_avg_kW.max()),(peakcol+4,'SUM',fees)]:
            formula(s,18,j,f'{fn}({L(j)}6:{L(j)}17)',val,num,PALE,True,end=j+1)
        vals=[]
        def add(expr,v):
            i=len(vals)
            vals.append(v)
            formula(s,6+i,c,expr.replace('@',letter),v,formats[i],PALE if i in [0,13,14] else None,i in [0,13,14],end=c+1)
        def agg(k,scale=1,fn='SUM'):
            col=L(frame.columns.get_loc(k)+1)
            val=frame[k].sum() if fn=='SUM' else frame[k].max()
            add(f'{fn}({col}{start}:{col}{end})'+('/1000' if scale==1000 else ''),val/scale)
        agg('cooling_kWh',1000)
        agg('cooling_avg_kW',fn='MAX')
        for k in ['potable_m3','H_dryReject','H_economizer','H_wetReject','H_mechanical']:agg(k)
        fac=it_kwh/1000+vals[0]
        water=vals[2]/3.785411784
        sewer=frame.blowdown_m3.sum()/3.785411784
        add("@24*1000*'Input Data'!$B$5",fac*70)
        add(L(peakcol+4)+'18',fees)
        add('@13+@14',vals[7]+fees)
        add("@8/'Input Data'!$B$13*'Input Data'!$B$7",water*4.35)
        add("@29/'Input Data'!$B$13*'Input Data'!$B$8",sewer*9.88)
        add('@16+@17',vals[10]+vals[11])
        add('@15+@18',vals[9]+vals[12])
        add("@24*'Input Data'!$B$9+(@8*'Input Data'!$B$10+@29*'Input Data'!$B$11)/'Input Data'!$B$13/1000",fac*.277+(water*1.74+sewer*1.44)/1000)
        add("@24/'IT Load'!$F$17",fac*1000/it_kwh)
        add("@8/'IT Load'!$F$17",vals[2]*1000/it_kwh)
        add("@22+@21*'Input Data'!$B$12",vals[16]+vals[15]*4.52)
        add("'IT Load'!$F$17+@6",fac)
        for k in keys[3:6]:agg(k,1000)
        for k in ['evaporation_m3','blowdown_m3','drift_m3','H_fullFC','H_partialFC','H_FWHigh']:agg(k)
        agg('T_FWS_degC_end',fn='MAX')
        annual[case]=vals
        for ix,key,tol in [(0,'cooling_MWh',.002),(1,'peakCool_kW',.01),(2,'potable_m3',.01),(3,'H_dryReject',.001),(4,'H_economizer',.001),(5,'H_wetReject',.001),(6,'H_mechanical',.001),(7,'energyCost_USD',2),(12,'waterSewerCost_USD',.15),(13,'totalCost_USD',3),(14,'carbon_t',.02),(15,'PUE_annual',.00001),(16,'WUE_site_L_per_kWh',.00001),(17,'WUE_source_L_per_kWh',.00001)]:
            assert abs(vals[ix]-ref.loc[case,key])<tol,(case,key,vals[ix],ref.loc[case,key])
    combined=pd.concat(frames,ignore_index=True)
    head(s,37,['FWS set °C']+headers)
    s.column_dimensions['T'].width=12
    prepare_body(s,38,combined,[whole,whole]+[num]*6+[dec]*12)
    s.print_area='A1:S36'
    s.freeze_panes='C3'

setup(comp,[34]+[17]*6,'Energy–water comparison','All six cases use optimized controls. The four highlighted metrics determine the equal-weight score. Lower values receive better ranks.',NAVY)
head(comp,4,['Annual metric']+cases)
comp.freeze_panes='B5'
for i in range(6):
    link(cell(comp,4,i+2,cases[i],None,colors[i//2],WHITE,True,11,'center'),sheets[4+i//2])
for i,name in enumerate(metrics):
    hi=i in [0,2,13,14]
    cell(comp,i+5,1,name,bg=PALE if hi else LIGHT,bold=hi)
    for j,case in enumerate(cases):
        formula(comp,i+5,j+2,f"'{sheets[4+j//2].title}'!{'DF'[j%2]}{i+6}",annual[case][i],formats[i],PALE if hi else None,hi)
band(comp,34,7,'Capital and long-term costs   /   Evap30 is the simple payback reference')
for i,name in enumerate(['Equipment CAPEX (USD)','CAPEX (USD/kW IT)','20-year cost (USD)','Simple payback (years)'],35):
    cell(comp,i,1,name,bg=LIGHT,bold=True)
for j,case in enumerate(cases):
    a=L(j+2)
    investment=cap[j//2]
    formula(comp,35,j+2,f"'Input Data'!{L(3+j//2)}23",investment,whole)
    formula(comp,36,j+2,f"{a}35/'IT Load'!D17",investment/15000,whole)
    formula(comp,37,j+2,f"{a}35+{a}18*'Input Data'!$B$14",investment+20*annual[case][13],whole)
    if j==2:cell(comp,38,4,'Reference',align='right',bold=True,bg=LIGHT)
    else:
        saving=annual['Evap30'][13]-annual[case][13]
        formula(comp,38,j+2,f'IF($D18>{a}18,MAX(0,{a}35-$D35)/($D18-{a}18),"No savings")',
                (investment-cap[1])/saving if saving>0 else 'No savings',num)
band(comp,39,7,'Decision   /   Equal ranks for ties. The smallest rank sum wins.')
scores=np.zeros(6,dtype=int)
for r,idx,label in [(40,0,'Cooling energy rank'),(41,2,'Potable water rank'),(42,13,'Annual OPEX rank'),(43,14,'Carbon rank')]:
    cell(comp,r,1,label,bg=LIGHT)
    vals=[annual[k][idx] for k in cases]
    for j,v in enumerate(vals):
        rank=1+sum(x<v for x in vals)
        scores[j]+=rank
        formula(comp,r,j+2,f'RANK({L(j+2)}{5+idx},$B{5+idx}:$G{5+idx},1)',rank,whole,align='center')
cell(comp,44,1,'Rank sum',bg=PALE,bold=True)
cell(comp,45,1,'Overall recommendation',bg=PALE,bold=True)
for j,score in enumerate(scores):
    a=L(j+2)
    formula(comp,44,j+2,f'SUM({a}40:{a}43)',score,whole,PALE,True,'center')
    formula(comp,45,j+2,f'IF({a}44=MIN(B44:G44),"Preferred","")','Preferred' if score==min(scores) else '',None,PALE,True,'center')
band(comp,46,7,'Reconciliation   /   Independent hourly totals vs annual simulation meters')
for r,label,k,ix in [(47,'Cooling difference (MWh)','cooling_MWh',0),(48,'Water difference (m³)','potable_m3',2),(49,'OPEX difference (USD)','totalCost_USD',13)]:
    cell(comp,r,1,label,bg=LIGHT)
    for j,case in enumerate(cases):
        refval=ref.loc[case,k]
        formula(comp,r,j+2,f'{L(j+2)}{5+ix}-{refval}',annual[case][ix]-refval,dec)
span(comp,50,1,7,'OPEX checks compare with original tariffs. Small rounding differences arise from simulation meter precision. Changing rates also changes this check.',GOLD,DARK)
comp.row_dimensions[50].height=28
jump(comp,51,7,dash)
comp.print_area='A1:G51'
comp.sheet_format.defaultRowHeight=17

setup(dash,[18,14,14,15,15,15,15,15,15,15],'Executive dashboard','Annual performance    /    Six optimized alternatives    /    15 MW mean IT load    /    8,760 h',NAVY,80)
dash.sheet_view.tabSelected=False
C="'Energy–Water Comparison'!"
def index_min(r):
    return f'INDEX({C}B4:G4,1,MATCH(MIN({C}B{r}:G{r}),{C}B{r}:G{r},0))'
for col,r,title,fmt,suffix in [(1,5,'LOWEST ENERGY','#,##0',' MWh'),(3,7,'LOWEST WATER','#,##0',' m³'),(5,18,'LOWEST OPEX','#,##0',' USD'),(7,19,'LOWEST CARBON','#,##0',' t CO₂e'),(9,44,'RECOMMENDED','0',' rank sum')]:
    shade=TEAL if col==9 else NAVY
    span(dash,4,col,col+1,title,shade,WHITE,True,10,'center')
    vals=[cache[comp.title][L(j)+str(r)] for j in range(2,8)]
    result=' / '.join(cases[j] for j,v in enumerate(vals) if v==min(vals))
    expr=index_min(r)
    if r==7:expr=f'IF(AND({C}B7=MIN({C}B7:G7),{C}C7=MIN({C}B7:G7)),"Dry30 / Dry40",{expr})'
    formula(dash,5,col,expr,result,None,PALE,True,'center',col+1,14,TEAL)
    formula(dash,6,col,f'TEXT(MIN({C}B{r}:G{r}),"{fmt}")&"{suffix}"',f'{min(vals):,.0f}'+suffix,None,PALE,False,'center',col+1,11)
dash.row_dimensions[5].height=30
head(dash,8,['Case','Cooling\nGWh','Water\n10³ m³','Peak\nkW','PUE','Site WUE\nL/kWh','Source WUE\nL/kWh','OPEX\nM USD','Carbon\nt CO₂e','Rank sum'])
for i,case in enumerate(cases):
    r=9+i
    shade=PALE if case=='Hybrid40' else LIGHT if i%2==0 else WHITE
    cell(dash,r,1,case,bg=colors[i//2],fg=WHITE,bold=True,align='center')
    for j,(idx,scale,fmt) in enumerate([(0,1000,dec),(2,1000,dec),(1,1,whole),(15,1,dec),(16,1,dec),(17,1,dec),(13,1e6,dec),(14,1,whole),(39,1,whole)],2):
        val=scores[i] if idx==39 else annual[case][idx]/scale
        formula(dash,r,j,f'{C}{L(i+2)}{idx+5}'+(f'/{int(scale)}' if scale!=1 else ''),val,fmt,shade,case=='Hybrid40','center',size=11)
band(dash,16,10,'Annual cooling electricity and potable water    /    Lower left uses less of both')
chart=ScatterChart()
chart.scatterStyle='marker'
chart.legend=None
chart.x_axis.title='Annual cooling electricity (GWh)'
chart.y_axis.title='Potable water (10³ m³)'
chart.x_axis.scaling.min=4;chart.x_axis.scaling.max=18;chart.x_axis.majorUnit=2
chart.y_axis.scaling.min=-18;chart.y_axis.scaling.max=250;chart.y_axis.majorUnit=50
chart.x_axis.crosses='min';chart.y_axis.crosses='min'
for axis in [chart.x_axis,chart.y_axis]:
    axis.tickLblPos='low'
    axis.majorGridlines=ChartLines(spPr=GraphicalProperties(ln=LineProperties(solidFill='D9E4EB',w=9000)))
    axis.delete=False
for i,case in enumerate(cases):
    r=9+i
    series=Series(Reference(dash,min_col=3,min_row=r,max_row=r),Reference(dash,min_col=2,min_row=r,max_row=r),title=case)
    for ds,letter in [(series.xVal,'B'),(series.yVal,'C')]:
        ds.numRef.numCache=NumData(formatCode='0.000',ptCount=1,pt=[NumVal(idx=0,v=cache[dash.title][letter+str(r)])])
    series.graphicalProperties.line.noFill=True
    series.marker.symbol='circle' if i%2==0 else 'diamond'
    series.marker.size=10 if i==5 else 8
    series.marker.graphicalProperties.solidFill=colors[i//2]
    series.marker.graphicalProperties.line.solidFill='FFFFFF'
    series.dLbls=DataLabelList()
    series.dLbls.showSerName=True
    series.dLbls.showVal=False
    series.dLbls.showCatName=False
    series.dLbls.showLegendKey=False
    series.dLbls.dLblPos=['l','t','r','r','r','r'][i]
    chart.series.append(series)
chart.anchor=TwoCellAnchor(_from=AnchorMarker(col=0,row=16),to=AnchorMarker(col=10,row=29))
dash.add_chart(chart)
span(dash,30,1,10,'Circle = 30 °C      /      Diamond = 40 °C          •          Blue = dry      /      Green = evaporative      /      Orange = hybrid',LIGHT,GRAY,True,10,'center')
band(dash,31,10,'Why Hybrid40 is preferred at the submitted inputs')
def insight(r,col,title,expr,val):
    span(dash,r,col,col+2 if col<7 else 10,title,NAVY,WHITE,True,10,'center')
    formula(dash,r+1,col,expr,val,None,PALE,True,'center',col+2 if col<7 else 10,12,TEAL)
insight(32,1,'Water saved vs Evap40','TEXT(1-C14/C12,"0.0%")&" less potable water"','81.8% less potable water')
insight(32,4,'Energy saved vs Dry40','TEXT(1-B14/B10,"0.0%")&" less electricity"','48.7% less electricity')
insight(32,7,'20-year premium vs Evap40',f'TEXT({C}G37/{C}E37-1,"0.00%")&" higher total cost"','1.85% higher total cost')
span(dash,34,1,10,'Hybrid40 uses 37,583 m³/year more water than the dry cases, but cuts cooling energy by nearly half relative to Dry40. It has the lowest annual cooling energy, OPEX and carbon. Evap40 has the lowest 20-year cost, but uses about 169,000 m³/year more water than Hybrid40.',WHITE,DARK,False,11)
dash.row_dimensions[34].height=42
span(dash,35,1,10,'Decision basis: four equally weighted ranks. The explanation reflects the original inputs. Review the comparison sheet after changing tariffs or factors.',GOLD,DARK,False,10)
dash.row_dimensions[35].height=26
jump(dash,36,10,comp)
dash.print_area='A1:J36'

setup(notes,[30,20,20,20,20,20],'Assumptions and references','Model boundary, calculation conventions and source files    /    PSUDC v28')
detail=[
('Source files and scope',''),
('Thermal results','Code/Data/v28_{Dry30, Dry40, Evap30, Evap40, Hybrid30, Hybrid40}.mat. Annual Dymola outputs under the proposed controller. No stress or sensitivity variants.'),
('Embedded data','Code/export_six_cases_8760.py exports ashrae_six_cases_8760.csv. The workbook embeds the relevant numeric columns. Annual check values come from the Summary sheet of ashrae_report.xlsx.'),
('Weather','Data/Weather.mo contains the IAD hourly dry- and wet-bulb series. The weather sheet shows simulated hour-end samples in °C. Calendar months follow a non-leap year.'),
('IT load','Data/ITLoad.mo and traditional_cloud_it_hourly_load_profile_Baseline.xlsx, Hourly IT Load. IT energy is the difference between successive energy meter readings. Each interval lasts one hour.'),
('Meter calculations',''),
('Electrical demand','BaselineComponents.mo, PlantMeters. Energy uses hourly differences of cumulative meters. Peak demand uses the hour-end average power registers. Separately stored meters can differ slightly from rounding.'),
('Annual PUE','Annual facility electricity divided by IT electricity. Facility electricity equals IT plus cooling. Cooling includes chillers, pumps and heat rejection fans.'),
('Water consumption','Potable water is total tower makeup, including evaporation, drift and blowdown. CoC = 5. Latent fraction = 0.85. Heat rejection to water is estimated from the wet heat load.'),
('Water efficiency','Site WUE = potable litres / IT kWh. Source WUE = site WUE + PUE × upstream water intensity. The 4.52 L/kWh assumption applies to facility electricity.'),
('Utility charges','PlantMeters defaults. Energy cost equals facility kWh × tariff. Demand charge equals the sum of the 12 monthly facility peaks × rate. Water supply uses makeup and sewer uses blowdown.'),
('Operational carbon','Grid factor 0.277 kg CO₂e/kWh from the competition workbook, Utilty Carbon Emission sheet. Add supply and wastewater emissions per kgal as specified in PlantMeters. Divide kilograms by 1,000 for tonnes.'),
('Control and activity definitions',''),
('Dry and wet operation','Templates.mo. Dry hours integrate active dry heat rejection above 1 kW. Wet hours integrate active evaporative or adiabatic heat rejection above 1 kW. Both can occur together.'),
('Economizer','H_economizer integrates active waterside economizer operation. H_fullFC and H_partialFC are distinct model counters. Mechanical hours include operation with at least one chiller running.'),
('Temperature limits','H_FWHigh integrates hours above FWS setpoint + 0.5 °C. Hourly maximum temperatures exclude the initial sample. Hourly data alone cannot establish short-duration unmet cooling or compliance.'),
('Performance assumptions','The chiller model does not credit an efficiency gain from increased chilled-water supply temperature. The heat rejection and plant curves are fixed in the six simulations.'),
('Decision and costs',''),
('Ranking','Sum the ascending ranks of cooling energy, potable consumption, annual OPEX and carbon. Ties share the lower rank number. The lowest sum is preferred. No subjective monetary value is assigned to water.'),
('Investment','Team equipment quotations and installed counts on Input Data. Capital intensity uses the annual mean IT load of 15,000 kW. Study cost = equipment CAPEX + annual OPEX × years.'),
('Payback','Relative to Evap30, divide extra equipment cost by annual operating savings. Zero means savings start with no additional investment. No savings indicates no positive annual operating savings.'),
('Recalculation','Formulas update tariffs, emission factors and equipment budgets. The chart uses the six dashboard observations. Operating profiles are fixed and the narrative describes the submitted inputs.')]
for i,(label,desc) in enumerate(detail,4):
    if desc:note(notes,i,6,label,desc,39)
    else:band(notes,i,6,label)
jump(notes,27,6,guide)
notes.print_area='A1:F27'
wb.active=8
wb.calculation.fullCalcOnLoad=True
wb.calculation.calcMode='auto'
wb.properties.title='ASHRAE Graduate Design Competition | Six-case cooling model'
wb.properties.creator='PSUDC'
base=OUT.with_suffix('.base.xlsx')
wb.save(base)

# Cache formula results for viewers that cannot recalculate. Stream numeric records
# below the formatted tables to avoid building a million cell objects in memory.
def worksheet(xml,s):
    text=xml.decode()
    def cached(m):
        attr,addr,formula=m.groups()
        val=cache[s.title][addr]
        kind='str' if isinstance(val,str) else 'n'
        return f'<c {attr} t="{kind}">{formula}<v>{escape(str(val))}</v></c>'
    text,count=re.subn(r'<c (r="([A-Z]+[0-9]+)"[^>]*)>(<f>[^<]*</f>)<v></v></c>',cached,text)
    assert count==len(cache[s.title]),(s.title,count,len(cache[s.title]))
    if s.title in body:
        start,arr,styles=body[s.title]
        text=re.sub(r'<dimension ref="[^"]+"',f'<dimension ref="A1:{L(arr.shape[1])}{start+len(arr)-1}"',text)
        left,right=text.split('</sheetData>')
        yield left.encode()
        fields=[(L(j+1),v) for j,v in enumerate(styles)]
        for i,values in enumerate(arr,start):
            row=''.join(f'<c r="{col}{i}" s="{style}"><v>{v:.12g}</v></c>' for (col,style),v in zip(fields,values))
            yield f'<row r="{i}">{row}</row>'.encode()
        yield ('</sheetData>'+right).encode()
    else:yield text.encode()

tmp=OUT.with_suffix('.tmp.xlsx')
with ZipFile(base) as zin, ZipFile(tmp,'w',compression=ZIP_DEFLATED,compresslevel=5) as zout:
    for file in zin.namelist():
        match=re.fullmatch(r'xl/worksheets/sheet(\d+).xml',file)
        if not match:zout.writestr(file,zin.read(file));continue
        s=sheets[int(match[1])-1]
        with zout.open(file,'w') as stream:
            for chunk in worksheet(zin.read(file),s):
                stream.write(chunk)
base.unlink()
check=xl.load_workbook(tmp,read_only=True,data_only=True)
assert check.sheetnames==names
assert check[names[8]]['I5'].value=='Hybrid40'
assert check[names[7]]['G44'].value==6
for s in [weather,it,dry,evap,hyb]:
    first,arr,styles=body[s.title]
    assert check[s.title].max_row==first+len(arr)-1
check.close()
tmp.replace(OUT)
print(OUT,OUT.stat().st_size,'bytes',sum(len(v) for v in cache.values()),'formulas')
print('Scores',scores)
for k,v in annual.items():print(k,round(v[13],2),round(v[14],3))
