"""PSUDC annual comparison. Put this script in Code/ and the Dymola MAT files in Code/Data/.
Install: python -m pip install numpy scipy openpyxl
Run: python analyze_baseline.py
Optional: place the supplied traditional_cloud_it_hourly_load_profile_Baseline*.xlsx beside the MAT files.
Billing assumptions: --demand monthly|annual --sewer-base residual|makeup
"""
from pathlib import Path
import argparse
from openpyxl import load_workbook
import calendar
import numpy as np
from scipy.io import loadmat
from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill, Alignment
from openpyxl.utils import get_column_letter

ROOT = Path(__file__).resolve().parent
GRID = np.arange(8761, dtype=float)*3600
SHEET="Utilty Carbon Emission"  # spelling in the supplied file
ORIGINAL='traditional_cloud_it_hourly_load_profile_Baseline.xlsx'
SNAPSHOT={'B11': '0.277 metric tonnes CO₂/MWh', 'B16': 0.07, 'B17': 12, 'B18': 4.35, 'B19': 9.88, 'B22': '1.74 kg CO₂e per 1,000 gal', 'B23': '1.44 kg CO₂e per 1,000 gal'}
M3_PER_KGAL=3.785411784
def read_rates(opt):
    opt.it_ref=None
    files=[opt.workbook] if opt.workbook else list(opt.data.glob("traditional_cloud_it_hourly_load_profile_Baseline*.xlsx"))
    if len(files)>1: raise ValueError("Multiple workbooks found. Select one with --workbook.")
    if files:
        wb=load_workbook(files[0],data_only=True,read_only=True)
        try:
            s=wb[SHEET]
            raw={key:s[key].value for key in SNAPSHOT}
            for i,unit,label in [(16,'$/kwh','energy rate'),(17,'$/kw','demand rate'),(18,'$/kgal','water'),(19,'$/kgal','sewer')]:
                if str(s[f'C{i}'].value).lower().strip()!=unit or str(s[f'A{i}'].value).lower().strip()!=label:
                    raise ValueError(f'Check the label and unit in row {i} of {SHEET}.')
            if 'Hourly IT Load' in wb.sheetnames:
                vals=[row[0] for row in wb['Hourly IT Load'].iter_rows(min_row=2,max_row=8761,min_col=7,max_col=7,values_only=True)]
                if len(vals)==8760 and all(isinstance(x,(float,int)) for x in vals):
                    opt.it_ref=np.array(vals)*1000
            opt.origin='Read from '+(files[0].name if files[0].name.isascii() else 'user-supplied Excel workbook')
        finally:wb.close()
    else:
        raw=SNAPSHOT.copy()
        opt.origin='Embedded copy of '+ORIGINAL
    opt.raw=raw
    def co2(key,unit):
        v=str(raw[key]).strip()
        if not v.endswith(unit): raise ValueError(f'Unexpected emission factor unit for {key}: {v}')
        return float(v[:-len(unit)].strip())
    opt.grid=co2('B11','metric tonnes CO₂/MWh') # numerically kg/kWh
    opt.water_co2=co2('B22','kg CO₂e per 1,000 gal')
    opt.sewer_co2=co2('B23','kg CO₂e per 1,000 gal')
    opt.electricity,opt.kw,opt.water,opt.sewer=[float(raw[f'B{i}']) for i in (16,17,18,19)]
    if any(not np.isfinite(x) or x<0 for x in (opt.grid,opt.water_co2,opt.sewer_co2,opt.electricity,opt.kw,opt.water,opt.sewer)):
        raise ValueError('Invalid tariff or emission factor')
    print(opt.origin)

# Accumulated Dymola outputs and scale to reporting units.
FIELDS = {
    'IT': [('IT_kWh',1), ('E_IT',1/3.6e6), ('meters.EIT.y',1/3.6e6)],
    'Cooling': [('cooling_kWh',1), ('E_Cooling',1/3.6e6), ('meters.ECooling.y',1/3.6e6)],
    'Chiller': [('E_Chiller',1/3.6e6), ('meters.EChiller.y',1/3.6e6)],
    'Pumps': [('E_Pumps',1/3.6e6), ('meters.EPumps.y',1/3.6e6)],
    'Fans': [('E_Fans',1/3.6e6), ('meters.EFans.y',1/3.6e6)],
    'Makeup': [('makeup_m3',1), ('meters.onsite.V_DCW_acc',1)],
    'Evap': [('meters.onsite.V_evap_acc',1)],
    'GridWater': [('meters.offsite.V_acc',1)],
    'MatCO2': [('carbon_kg',1), ('meters.offsite.m_CO2_acc',1)],
    'HotCHW': [('supplyHigh_h',1)],
    'Unmet': [('E_Unmet',1/3.6e6), ('meters.EUnmet.y',1/3.6e6)],
}
class Mat:
    """Dymola trajectory format 1.1. Handle signed aliases, constants, event duplicates and both orientations."""
    def __init__(self,path):
        self.path=path
        raw=loadmat(str(path),chars_as_strings=False,variable_names=['Aclass','name','dataInfo','data_1','data_2'])
        if not {'name','dataInfo','data_2'} <= raw.keys():
            raise ValueError(f'{path.name}: Expected a Dymola trajectory MAT file with name, dataInfo and data_2.')
        def strings(arr):
            return [''.join(row).replace(chr(0),'').strip() for row in arr.astype(str)]
        cls=strings(raw['Aclass']) if 'Aclass' in raw else []
        trans='binTrans' in cls or ('binNormal' not in cls and raw['dataInfo'].shape[0]==4)
        def orient(key):
            return raw[key] if trans else raw[key].T
        self.names=dict(zip(strings(orient('name').T),orient('dataInfo').T))
        self.blocks={i:orient(f'data_{i}') for i in [1,2] if f'data_{i}' in raw}
        times=self.blocks[2][0].astype(float)
        if not np.isfinite(times).all() or np.any(np.diff(times)<0):
            raise ValueError(f'{path.name}: Invalid time axis')
        idx=np.searchsorted(times,GRID,side='right')-1
        idx=np.clip(idx,0,len(times)-1)
        # Accommodate roundoff on either side of an hourly boundary.
        nxt=np.minimum(idx+1,len(times)-1)
        idx=np.where(abs(times[nxt]-GRID)<abs(times[idx]-GRID),nxt,idx)
        if np.max(abs(times[idx]-GRID))>2 or abs(times[0])>2 or abs(times[-1]-GRID[-1])>2:
            raise ValueError(f'{path.name}: Expected hourly data from 0 to 31536000 s. Found {times[0]} to {times[-1]} s across {len(times)} rows.')
        self.idx=idx
    def get(self,name):
        if name not in self.names:
            return None
        block,index=map(int,self.names[name][:2])
        if block not in self.blocks or index==0:
            return None
        row=self.blocks[block][abs(index)-1]
        x=np.full(8761,float(row[0])) if block==1 else row[self.idx].astype(float)
        if not np.isfinite(x).all():
            raise ValueError(f'{self.path.name}: {name} contains NaN or Inf')
        return x if index>0 else -x

def read(path,target,opt):
    mat=Mat(path)
    h,source,notes={},{},[]
    for key,choices in FIELDS.items():
        for name,scale in choices:
            x=mat.get(name)
            if x is not None:
                h[key]=np.diff(x*scale)
                source[key]=name
                if np.min(h[key]) < -1e-6:
                    notes.append(f'{name} decreased. Check for meter resets or numerical precision issues.')
                break
        else:
            notes.append(f'{key} missing '+ ' / '.join(a for a,_ in choices))
    missing={'IT','Cooling'}-h.keys()
    if missing:
        raise ValueError(f'{path.name}: Missing required cumulative energy fields {missing}. '+ ' '.join(notes))
    h['Total']=h['IT']+h['Cooling']
    if h['IT'].sum()<=0:
        raise ValueError(f'{path.name}: Annual IT energy must be positive')
    if {'Makeup','Evap'}<=h.keys():
        h['Residual']=h['Makeup']-h['Evap']
    if 'Makeup' in h:
        h['Potable']=h['Makeup']*opt.potable
    if {'Chiller','Pumps','Fans'}<=h.keys():
        h['Balance']=h['Cooling']-h['Chiller']-h['Pumps']-h['Fans']
    for key,names in {'FWS':['FWS_degC','T_FWS','TFWS.T'],'FWR':['FWR_degC','T_FWR','TFWR.T'],
                      'Run':['nRun','chillers.nRun'],'Fifth':['fifthRunning']}.items():
        for name in names:
            x=mat.get(name)
            if x is not None:
                h[key]=x[1:]-(273.15 if key in ('FWS','FWR') and not name.endswith('degC') else 0)
                source[key]=name
                break
        else:
            notes.append('Missing '+ '/'.join(names))
    if 'FWS' in h:
        h['HotFW']=(h['FWS']>target+opt.band).astype(float)
    if 'Run' in h:
        h['Mechanical']=(h['Run']>0).astype(float)
    if 'Fifth' in h:
        h['Fifth']=(h['Fifth']>0.5).astype(float)
    if 'Evap' in h:
        h['Wet']=(h['Evap']>0).astype(float)
    if opt.it_ref is not None:
        h['ITref']=opt.it_ref
        h['ITdiff']=h['IT']-opt.it_ref
        if np.max(abs(h['ITdiff']))>15:
            notes.append('Hourly IT energy differs from Excel by over 15 kWh. Check time alignment and integration accuracy.')
    h['ElectricCost']=h['Total']*opt.electricity
    h['CoolCost']=h['Cooling']*opt.electricity
    h['GridCO2']=h['Total']*opt.grid
    h['DemandCost']=np.zeros(8760)
    start=0
    for month in range(1,13):
        end=start+calendar.monthrange(2025,month)[1]*24
        if opt.demand=='monthly':
            h['DemandCost'][end-1]=opt.kw*h['Total'][start:end].max()
        start=end
    if opt.demand=='annual':
        h['DemandCost'][-1]=opt.kw*h['Total'].max()
    h['Bill']=h['ElectricCost']+h['DemandCost']
    if 'Potable' in h:
        h['WaterCost']=h['Potable']/M3_PER_KGAL*opt.water
        h['WaterCO2']=h['Potable']/M3_PER_KGAL*opt.water_co2
    key='Residual' if opt.sewer_base=='residual' else 'Makeup'
    if key in h:
        h['Waste']=np.maximum(h[key],0)
        h['SewerCost']=h['Waste']/M3_PER_KGAL*opt.sewer
        h['SewerCO2']=h['Waste']/M3_PER_KGAL*opt.sewer_co2
    if 'SewerCost' in h and 'WaterCost' in h:
        h['WetCost']=h['WaterCost']+h['SewerCost']
        h['Cost']=h['Bill']+h['WetCost']
        h['Carbon']=h['GridCO2']+h['WaterCO2']+h['SewerCO2']
    if 'MatCO2' in h:
        source['MatCO2']+=' (cross-check only)'
    if 'GridWater' in h:
        notes.append('Upstream water use comes from the MAT file. The workbook does not specify grid water intensity.')
    for key,names in {'ModelPUE':['PUE_annual','meters.metrics.PUEannual'],
        'ModelSite':['WUE_site_annual','meters.metrics.WUEsite'],
        'ModelSource':['WUE_source_annual','meters.metrics.WUEsource'],
        'ModelCUE':['CUE_annual','meters.metrics.CUEannual']}.items():
        for name in names:
            x=mat.get(name)
            if x is not None:
                source[key]=name
                h[key]=x[-1]
                break
    sp=mat.get('TFWSet')
    if sp is not None and abs(sp[0]-273.15-target)>0.1:
        raise ValueError(f'{path.name}: TFWSet does not match the filename. Check the simulation case.')
    if 'FWS' in h and abs(h['FWS'].mean()-target)>1:
        notes.append('Mean facility supply temperature differs from the target by more than 1 K. Check the setpoint and input file.')
    return h,source,notes

# Display order. Labels, units and calculation methods are kept in the workbook.
ROWS=[
('ITref','Excel IT energy','kWh','Hourly IT Load!G2:G8761 × 1000, workbook required'),
('ITdiff','IT energy difference','kWh','MAT − Excel, workbook required'),
('IT','IT energy','kWh','IT_kWh or E_IT'),
('Cooling','Cooling energy','kWh','cooling_kWh or E_Cooling'),
('Total','Facility energy','kWh','IT + cooling'),
('Chiller','Chiller energy','kWh','E_Chiller / 3.6e6'),
('Pumps','Pump energy','kWh','E_Pumps / 3.6e6, including pumpFW'),
('Fans','Cooling tower fan energy','kWh','E_Fans / 3.6e6'),
('Balance','Cooling energy residual','kWh','Cooling − chillers − pumps − fans, expected near zero'),
('PeakCool','Peak cooling demand','kW','Highest hourly average'),
('PeakTotal','Peak facility demand','kW','Maximum combined hourly IT and cooling load'),
('PUE','PUE','—','Facility energy / IT energy'),
('Site','WUE site','L/kWh','Site makeup water / IT energy'),
('Source','WUE source','L/kWh','(Site makeup + upstream water) / IT energy'),
('CUE','CUE','kg CO₂/kWh','Grid emissions / IT energy, as in the model'),
('Makeup','Tower makeup water','m³','makeup_m3'),
('Potable','Potable water (assumed)','m³','Makeup × potable fraction'),
('Evap','Evaporation','m³','meters.onsite.V_evap_acc'),
('Residual','Blowdown and drift estimate','m³','Makeup − evaporation, combined losses'),
('GridWater','Upstream grid water','m³','meters.offsite.V_acc'),
('Waste','Billed wastewater','m³','See Notes for the billing assumption'),
('MatCO2','Model grid emissions','kg CO₂','carbon_kg for comparison only'),
('GridCO2','Grid emissions','kg CO₂','Facility energy × grid factor (source B11)'),
('WaterCO2','Water supply emissions','kg CO₂e','Water supplied in kgal × B22'),
('SewerCO2','Wastewater emissions','kg CO₂e','Wastewater in kgal × B23'),
('Carbon','Total operational emissions','kg CO₂e','Grid + water supply + wastewater treatment'),
('DemandCost','Demand charge','USD','Peak facility demand × B17, see Notes for frequency'),
('Bill','Total electricity bill','USD','Energy charge + demand charge'),
('ElectricCost','Facility energy charge','USD','Facility energy × electricity rate'),
('CoolCost','Cooling energy charge','USD','Included in facility energy charge'),
('WaterCost','Potable water cost','USD','Potable volume in kgal × B18'),
('SewerCost','Estimated sewer cost','USD','Wastewater in kgal × B19'),
('WetCost','Total water and sewer cost','USD','Water supply + sewer charges'),
('Cost','Estimated operating cost','USD','Energy + demand + water + sewer charges'),
('FWS','Mean facility supply','°C','Mean of end-of-hour readings'),
('FWR','Mean facility return','°C','Mean of end-of-hour readings'),
('DT','Mean facility temperature rise','K','Return − supply'),
('HotFW','High facility supply readings','count','End-of-hour value exceeds target plus tolerance'),
('HotCHW','High CHW supply duration','h','supplyHigh_h above 46°F, including startup'),
('Unmet','Unmet cooling energy','kWh_th','E_Unmet / 3.6e6, including transients'),
('Mechanical','Mechanical cooling estimate','h','End-of-hour nRun > 0'),
('Fifth','Standby operation estimate','h','End-of-hour fifthRunning is true'),
('Wet','Hours with evaporation','h','Positive hourly evaporation, approximate runtime'),
('Dry','Dry cooling hours','h','BaselineHX has no dry cooler'),
('Econ','Economizer hours','h','BaselineHX has no waterside economizer'),
('ModelPUE','Final model PUE','—','PUE_annual'),
('ModelSite','Final model WUE site','L/kWh','WUE_site_annual'),
('ModelSource','Final model WUE source','L/kWh','WUE_source_annual'),
('ModelCUE','Final model CUE','kg CO₂/kWh','CUE_annual')]
def summary(h,sl=slice(None)):
    d={k:float(v[sl].sum()) for k,v in h.items() if isinstance(v,np.ndarray)}
    d.update(Dry=0,Econ=0,PeakCool=float(h['Cooling'][sl].max()),PeakTotal=float(h['Total'][sl].max()))
    for k in ('FWS','FWR'):
        if k in h:d[k]=float(h[k][sl].mean())
    if 'FWS' in d and 'FWR' in d:d['DT']=d['FWR']-d['FWS']
    if d['IT']>0:
        d['PUE']=d['Total']/d['IT']
        if 'Makeup' in d:d['Site']=1000*d['Makeup']/d['IT']
        if 'Site' in d and 'GridWater' in d:d['Source']=d['Site']+1000*d['GridWater']/d['IT']
        if 'GridCO2' in d:d['CUE']=d['GridCO2']/d['IT']
    if sl==slice(None):d.update({k:float(v) for k,v in h.items() if k.startswith('Model')})
    return d

def report(cases,opt,out):
    book=Workbook()
    book.remove(book.active)
    def table(title,headers,widths,freeze='B2'):
        ws=book.create_sheet(title)
        ws.append(headers)
        ws.freeze_panes=freeze
        ws.sheet_view.showGridLines=False
        ws.sheet_properties.pageSetUpPr.fitToPage=True
        ws.page_setup.orientation='landscape'
        ws.page_setup.fitToWidth=1
        ws.page_setup.fitToHeight=0
        ws.sheet_properties.tabColor='087E80' if title.startswith('Annual') else '244664'
        ws.row_dimensions[1].height=54
        for col,(c,w) in enumerate(zip(ws[1],widths),1):
            ws.column_dimensions[get_column_letter(col)].width=w
            c.font=Font(bold=True,color='FFFFFF')
            c.fill=PatternFill('solid',fgColor='123655')
            c.alignment=Alignment(wrap_text=True,vertical='center',horizontal='center')
        return ws
    def line(ws,vals):
        ws.append(['N/A' if x is None else x for x in vals])
        i=ws.max_row
        for c in ws[i]:
            if i%2==0:c.fill=PatternFill('solid',fgColor='EAF4F7')
            if isinstance(c.value,(float,int)):c.number_format='#,##0.0000;[Red](#,##0.0000);0'
            if c.value=='N/A':c.font=Font(color='8D6420',italic=True)
    annual=table('Annual',['Metric','Unit','Baseline 30°C','Baseline 40°C','40°C − 30°C','Change vs 30°C','Source and calculation'],[36,17,21,21,21,19,62],'C2')
    sums=[summary(c[0]) for c in cases]
    for k,label,unit,detail in ROWS:
        x,y=[d.get(k) for d in sums]
        delta=y-x if x is not None and y is not None else None
        pct=delta/x if delta is not None and x and k not in ('FWS','FWR','Balance') else None
        line(annual,[label,unit,x,y,delta,pct,detail])
        annual.cell(annual.max_row,6).number_format='+0.00%;[Red]-0.00%;0.00%'
        if k in ['Cooling','PUE','Site','Source','Potable','Carbon','Cost','PeakTotal']:
            for c in annual[annual.max_row]:
                c.fill=PatternFill('solid',fgColor='CDEEE7')
                c.font=Font(color='075654',bold=True)
    annual.page_setup.fitToHeight=1
    monthlyrows=[r for r in ROWS if not r[0].startswith('Model')]
    monthly=table('Monthly',['Case','Month']+[r[1]+' ('+r[2]+')' for r in monthlyrows],[14,10]+[23]*len(monthlyrows),'C2')
    notes=table('Notes',['Item','Details'],[31,122])
    for a,b in [
        ('Input','Dymola MAT, 0 to 31536000 s. Hour 1 starts on January 1 of a non-leap year.'),
        ('Time','8760 hourly intervals. Cumulative totals use end minus start. Duplicate timestamps use the last record.'),
        ('Missing values','N/A indicates missing data or an undefined ratio. Zero includes equipment absent from this baseline.'),
        ('Energy boundary','Facility energy includes IT and cooling only. Peak demand uses hourly averages.'),
        ('Water','Site WUE uses all makeup water. Source WUE includes grid water. Drift is not metered separately.'),
        ('Runtime','Hourly states can miss brief runs. Mechanical cooling and evaporation hours can overlap.'),
        ('Temperature','Facility exceedances count hourly readings. CHW exceedance duration uses the model integral.'),
        ('Supply tolerance (K)',opt.band),('Potable fraction',opt.potable),
        ('Tariff workbook',opt.origin),
        ('Unit','1 kgal = 3.785411784 m³. 1 metric tonne CO₂/MWh = 1 kg CO₂/kWh.'),
        ('Demand billing','Monthly peak hourly facility demand, charged in the final hour of each month.' if opt.demand=='monthly' else 'Annual peak hourly facility demand, charged in the final hour of the year.'),
        ('Sewer volume','Makeup minus evaporation, including unmetered drift.' if opt.sewer_base=='residual' else 'All makeup water is billed for sewer service.'),
        ('Cost assumptions','All makeup water is potable. Cooling energy charges are counted once. Taxes are excluded.'),
        ('Carbon','Total emissions include grid, water and sewer services. CUE uses grid emissions only.'),
        ('Scope','For PSUDC BaselineHX30/40 only. Other cooling systems or water sources require separate accounting.'),
        ('Help','python analyze_baseline.py --help')]:line(notes,[a,b])
    rt=table('Rates',['Source worksheet','Cell','Item','Original value','Unit'],[32,14,30,44,28])
    for k,label,unit in [('B11','Grid emissions','t CO₂/MWh'),('B16','Energy rate','USD/kWh'),('B17','Demand charge','USD/kW'),('B18','Water rate','USD/kgal'),('B19','Sewer rate','USD/kgal'),('B22','Water supply emissions','kg CO₂e/kgal'),('B23','Wastewater emissions','kg CO₂e/kgal')]:
        line(rt,[SHEET,k,label,opt.raw[k],unit])
    for target,(h,src,warnings),summary_year in zip([30,40],cases,sums):
        start=0
        for month in range(1,13):
            end=start+calendar.monthrange(2025,month)[1]*24
            d=summary(h,slice(start,end))
            line(monthly,[f'{target}°C',month]+[d.get(r[0]) for r in monthlyrows])
            monthly.cell(monthly.max_row,2).number_format='0'
            start=end
        keys=[r for r in ROWS if r[0] in h and not r[0].startswith('Model')]
        labels={'FWS':'Facility supply at hour end','FWR':'Facility return at hour end','Mechanical':'Mechanical cooling at hour end','Fifth':'Standby at hour end','Wet':'Evaporation detected','HotFW':'Supply above limit'}
        ws=table('Hourly_'+str(target),['Hour','End time (s)']+[labels.get(k,label)+' ('+('0/1' if k in ('Mechanical','Fifth','Wet','HotFW') else unit)+')' for k,label,unit,_ in keys],[12,18]+[22]*len(keys),'C2')
        for j in range(8760):
            ws.append([j+1,(j+1)*3600]+[float(h[r[0]][j]) for r in keys])
        for j in range(3,len(keys)+3):ws.column_dimensions[get_column_letter(j)].number_format='#,##0.0000'
        line(notes,[f'{target}°C file',f'BaselineHX{target}_8760h.mat'])
        for k in ('PUE','Site','Source','CUE'):
            if k in summary_year and 'Model'+k in summary_year and abs(summary_year[k]-summary_year['Model'+k])>0.001:
                warnings.append(k+' differs from the final model value by more than 0.001.')
        if abs(summary_year.get('Balance',0))>0.001*summary_year['Cooling']:
            warnings.append('Cooling energy residual exceeds 0.1% of cooling energy.')
        for msg in warnings:
            line(notes,[f'{target}°C warning',msg])
            print(f'{target} C: {msg}')
        for k,name in src.items():line(notes,[f'{target}°C / {k}',name])
    for ws in book:ws.auto_filter.ref=ws.dimensions
    for tab in (annual,notes,rt):
        for row in tab.iter_rows(min_row=2):
            tab.row_dimensions[row[0].row].height=30
            for cell in row:
                cell.alignment=Alignment(vertical="center",wrap_text=True)
    for tab in (monthly,book["Hourly_30"],book["Hourly_40"]):
        tab.sheet_view.zoomScale=85
    book.save(out)

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--data',type=Path,default=ROOT/'Data',help='MAT data directory')
    p.add_argument('--out',type=Path,default=ROOT/'Reports'/'Baseline_Comparison.xlsx')
    p.add_argument('--workbook',type=Path,help='Official Excel file containing the Utilty Carbon Emission sheet')
    p.add_argument('--demand',choices=['monthly','annual'],default='monthly')
    p.add_argument('--sewer-base',choices=['residual','makeup'],default='residual')
    p.add_argument('--band',type=float,default=1,help='Facility supply tolerance in K, default 1 for diagnostics')
    opt=p.parse_args()
    opt.potable=1.0
    if opt.band<0 or not np.isfinite(opt.band):p.error('Tolerance must be finite and nonnegative')
    read_rates(opt)
    paths=[opt.data/f'BaselineHX{v}_8760h.mat' for v in (30,40)]
    missing=[str(f) for f in paths if not f.is_file()]
    if missing:p.error('Place both MAT files in the Data folder beside the script. Missing '+', '.join(missing))
    if opt.out.suffix.lower()!='.xlsx':p.error('--out must be an .xlsx file')
    if opt.workbook and opt.out.resolve()==opt.workbook.resolve():p.error("Cannot overwrite the input workbook")
    cases=[]
    for f,v in zip(paths,(30,40)):
        print('Reading',f)
        cases.append(read(f,v,opt))
    opt.out.parent.mkdir(parents=True,exist_ok=True)
    report(cases,opt,opt.out)
    print('Saved',opt.out)
if __name__=='__main__':
    main()
