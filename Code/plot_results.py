"""PSUDC one-step MAT -> classified Excel + figures.
Place in PSUDC/code/plot_results.py; run with Python 3.9+.
Dependencies: numpy scipy pandas matplotlib openpyxl.
"""
import argparse, datetime as dt
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from pathlib import Path
import numpy as np
from scipy.io import loadmat

class Result:
    def __init__(self,path):
        m=loadmat(path,chars_as_strings=False)
        def strings(a):
            return [''.join(str(c) for c in row).rstrip(' \x00') for row in a]
        aclass=strings(m['Aclass'])
        trans='binTrans' in aclass
        if not trans and 'binNormal' not in aclass:
            raise ValueError(f'Unrecognized Dymola MAT layout: {aclass}')
        self.names=strings(m['name'].T if trans else m['name'])
        self.info=m['dataInfo'] if trans else m['dataInfo'].T
        self.d={i:np.asarray(m[f'data_{i}'] if trans else m[f'data_{i}'].T,dtype=float) for i in (1,2)}
        self.index={n:i for i,n in enumerate(self.names)}
        self.t=self.d[2][0]
        if np.any(np.diff(self.t)<0): raise ValueError('Result time is not monotonic')
    def raw(self,n):
        if n not in self.index: raise KeyError(f'Missing result variable: {n}. Enable variable storage in Dymola.')
        i=self.index[n]; block,j=map(int,self.info[:2,i]); j0=abs(j)-1
        if block==0: return self.t
        if block not in self.d or j==0: raise ValueError(f'Unsupported dataInfo for {n}')
        v=self.d[block][j0]*np.sign(j)
        return v if block==2 else np.full(len(self.t),v[0])
    def grid(self,n,t):
        v=self.raw(n)
        # Use post-event values at exact duplicate time points. Integrated states are continuous.
        keep=np.r_[self.t[1:]!=self.t[:-1],True]
        return np.interp(t,self.t[keep],v[keep])


def extract(a):
    r=Result(a.mat); t=np.arange(8761)*3600.; out=Path(a.out);out.mkdir(parents=True,exist_ok=True)
    if abs(r.t[0])>1e-6 or abs(r.t[-1]-t[-1])>1e-3: raise ValueError('A complete 365-day run is required.')
    # Hour boundaries must be stored. Do not interpolate across missing hourly intervals.
    j=np.searchsorted(r.t,t); j0=np.maximum(0,j-1); j1=np.minimum(len(r.t)-1,j)
    if np.max(np.minimum(abs(r.t[j0]-t),abs(r.t[j1]-t)))>0.01: raise ValueError('Missing hourly output points. Simulate with Interval=3600.')
    def d(n,scale=1):return np.diff(r.grid(n,t))/scale
    def end(n,offset=0):return r.grid(n,t)[1:]-offset
    x={
      'IT_energy_kWh':d('E_IT',3.6e6),'cooling_energy_kWh':d('E_Cooling',3.6e6),
      'chiller_energy_kWh':d('E_Chiller',3.6e6),'fan_energy_kWh':d('E_Fans',3.6e6),'pump_energy_kWh':d('E_Pumps',3.6e6),
      'dry_heat_rejected_kWh':d('E_DryHeat',3.6e6),'wet_heat_rejected_kWh':d('E_WetHeat',3.6e6),
      'evaporation_m3':d('onsite.V_evap_acc'),'makeup_m3':d('onsite.V_DCW_acc'),'drift_m3':d('V_Drift'),'blowdown_m3':d('V_Blowdown'),
      'potable_water_m3':d('V_Potable'),'upstream_water_m3':d('offsite.V_acc'),'CO2_kg':d('offsite.m_CO2_acc'),
      'dry_active_hours':d('Hours_DryActive'),'FC_hours':d('Hours_FC'),'FMC_hours':d('Hours_FMC'),'dry_only_hours':d('Hours_DryOnly'),'wet_assist_hours':d('Hours_WetAssist.y'),'two_CT_hours':d('Hours_2CT.y'),'supply_above_target_plus_1K_hours':d('CHWOverTemperatureHours'),
      'T_facility_sup_avg_C':d('Int_TFacilitySupply',3600),'T_facility_ret_avg_C':d('Int_TFacilityReturn',3600),'T_outdoor_DB_avg_C':d('Int_TAir',3600),'T_outdoor_WB_avg_C':d('Int_TAirWetBulb',3600),
      'T_facility_sup_end_C':end('TWaterSupply',273.15),'T_facility_ret_end_C':end('TWaterReturn',273.15),'T_CPU_end_C':end('TCPU',273.15),'T_oil_end_C':end('TOil',273.15)}
    # Read the actual model cost outputs, including separate sewer and reclaimed water.
    for name in ('Cost_electricity_USD','Cost_cooling_USD','Cost_water_USD','Cost_reclaimed_USD','Cost_sewer_USD','Cost_water_sewer_USD','Cost_total_USD','Cost_cooling_total_USD'):
        x[name]=d(name)
    x['facility_energy_kWh']=x['IT_energy_kWh']+x['cooling_energy_kWh']
    x['IT_avg_kW']=x['IT_energy_kWh'];x['cooling_avg_kW']=x['cooling_energy_kWh'];x['facility_avg_kW']=x['facility_energy_kWh']
    def ratios(z):
        it=z['IT_energy_kWh'];
        if it<=0: raise ValueError('Nonpositive IT energy in reporting period')
        return dict(PUE=z['facility_energy_kWh']/it,WUE_site_L_per_kWh=1000*z['potable_water_m3']/it,WUE_source_L_per_kWh=1000*(z['potable_water_m3']+z['upstream_water_m3'])/it,WUE_makeup_L_per_kWh=1000*z['makeup_m3']/it,CUE_kgCO2_per_kWh=z['CO2_kg']/it)
    start=dt.datetime(a.year,1,1)
    if (dt.datetime(a.year+1,1,1)-start).days!=365:raise ValueError('Use a non-leap reporting year.')
    dates=[start+dt.timedelta(hours=i) for i in range(8760)]
    rows=[]
    for i,date in enumerate(dates):
        z={k:float(v[i]) for k,v in x.items()};rows.append(dict(hour_index=i+1,hour_start=date.isoformat(sep=' '),**z,**ratios(z)))
    def summary(mask,label):
        z={k:float(np.sum(v[mask])) for k,v in x.items() if not k.startswith('T_') and not k.endswith('_avg_kW')}
        z.update({k:float(np.mean(v[mask])) for k,v in x.items() if k.endswith('_avg_C')})
        z.update({k.replace('_end_C','_max_hour_end_C'):float(np.max(v[mask])) for k,v in x.items() if k.endswith('_end_C')})
        z.update(peak_hourly_cooling_kW=float(np.max(x['cooling_avg_kW'][mask])),peak_hourly_facility_kW=float(np.max(x['facility_avg_kW'][mask])))
        return dict(period=label,**z,**ratios(z))
    month=np.array([v.month for v in dates])
    monthly=[summary(month==i,f'{a.year}-{i:02d}') for i in range(1,13)]
    annual=summary(np.ones(8760,dtype=bool),str(a.year))
    annual.update(peak_recorded_cooling_kW=float(np.max(r.raw('PCoolingElectrical'))/1000),peak_recorded_facility_kW=float(np.max(r.raw('P_Total'))/1000),max_recorded_supply_C=float(np.max(r.raw('TWaterSupply'))-273.15),max_recorded_CPU_C=float(np.max(r.raw('TCPU'))-273.15),CO2_metric_tonnes=annual['CO2_kg']/1000)
    for z in monthly:
        z['CO2_metric_tonnes']=z['CO2_kg']/1000
    h,m,y=pd.DataFrame(rows),pd.DataFrame(monthly),pd.DataFrame([annual])
    for df in (h,m,y):
        if not np.isfinite(df.select_dtypes(include='number').to_numpy()).all():
            raise ValueError('Non-finite reporting values in MAT-derived data')
    checks=pd.DataFrame([
        ('Cooling component energy closure, max hourly absolute residual','kWh',float(np.max(abs(h.cooling_energy_kWh-h.chiller_energy_kWh-h.fan_energy_kWh-h.pump_energy_kWh)))),
        ('Water balance, max hourly absolute residual','m3',float(np.max(abs(h.makeup_m3-h.evaporation_m3-h.blowdown_m3-h.drift_m3)))),
        ('Utility cost closure, max hourly absolute residual','USD',float(np.max(abs(h.Cost_total_USD-h.Cost_electricity_USD-h.Cost_water_sewer_USD)))),
        ('FC + FMC annual hours','h',float(h.FC_hours.sum()+h.FMC_hours.sum())),
        ('Supply above target + 1 K','h',float(h.supply_above_target_plus_1K_hours.sum())),
        ('Solver convergence','-',None),
    ],columns=['Check','Unit','Value'])
    return h,m,y,checks

def report(h,m,y,checks,folder):
    figs=folder/"Figures"; figs.mkdir(parents=True,exist_ok=True)
    if len(h)!=8760 or len(m)!=12 or len(y)!=1: raise ValueError('Expected 8760 hourly, 12 monthly and 1 annual rows')
    metrics=[('Annual cooling energy','cooling_energy_kWh','kWh'),('Peak hourly cooling electrical demand','peak_hourly_cooling_kW','kW'),('Peak recorded cooling electrical demand','peak_recorded_cooling_kW','kW'),('Annual potable water','potable_water_m3','m3'),('Dry cooling active hours','dry_active_hours','h'),('Economizer hours','FC_hours','h'),('Evaporative enabled hours','wet_assist_hours','h'),('Mechanical cooling hours','FMC_hours','h'),('Annual energy cost - facility','Cost_electricity_USD','USD'),('Annual water and sewer cost','Cost_water_sewer_USD','USD'),('Total annual utility operating cost','Cost_total_USD','USD'),('Operational carbon','CO2_metric_tonnes','tCO2'),('PUE','PUE','-'),('Site WUE','WUE_site_L_per_kWh','L/kWh'),('Source WUE','WUE_source_L_per_kWh','L/kWh'),('CUE','CUE_kgCO2_per_kWh','kgCO2/kWh'),('Cooling electricity cost','Cost_cooling_USD','USD'),('Potable water cost','Cost_water_USD','USD'),('Reclaimed water cost','Cost_reclaimed_USD','USD'),('Sewer cost','Cost_sewer_USD','USD'),('Cooling-only utility cost','Cost_cooling_total_USD','USD')]
    missing=[k for _,k,_ in metrics if k not in y]
    if missing: raise ValueError('Missing annual columns: '+', '.join(missing)+'; check MAT variable storage')
    summary=pd.DataFrame([(label,y.iloc[0][key],unit) for label,key,unit in metrics],columns=['Metric','Value','Unit'])
    cost=['Cost_electricity_USD','Cost_cooling_USD','Cost_water_USD','Cost_reclaimed_USD','Cost_sewer_USD','Cost_water_sewer_USD','Cost_total_USD','Cost_cooling_total_USD']
    for df in (h,m,y):
        if df[cost].isna().any().any(): raise ValueError('Missing cost values')
    notes=pd.DataFrame({'Note':['Single-case reporting aid, not complete competition workbook.','Costs read directly from MAT; flat reference tariffs, not verified competition tariffs.','Electricity cost includes IT; cooling-only cost is shown separately.','Peak hourly demand differs from recorded solver/output peak and tariff billing demand.','Operating hours may overlap; evaporative hours indicate enabled wet assist.','Calendar labels use the selected non-leap reporting year; source weather/load timestamps are not independently verified.','Solver convergence requires a separate tighter-tolerance simulation.','Official requirements: https://www.ashrae.org/communities/student-zone/competitions/ashrae-topical-data-center-conference-design-competition']})
    # Each category has its own hourly, monthly and annual tables.
    from openpyxl.styles import Font, PatternFill, Alignment
    from openpyxl.utils import get_column_letter

    categories = {
        'Temperature': lambda c: c.startswith('T_') or c in ('max_recorded_supply_C','max_recorded_CPU_C'),
        'PUE WUE CUE': lambda c: c == 'PUE' or c.startswith(('WUE_','CUE_')),
        'Energy and Power': lambda c: c.endswith(('_kWh','_kW')) and not c.startswith(('WUE_','CUE_','Cost_')),
        'Water': lambda c: c.endswith('_m3'),
        'Carbon': lambda c: c.startswith('CO2_'),
        'Cost': lambda c: 'cost' in c.lower(),
        'Operating Hours': lambda c: c.endswith('_hours'),
    }
    # Confirm every source column is preserved in a category or in Other Outputs.
    ids = {'hour_index','hour_start','period'}
    all_cols = set(h.columns) | set(m.columns) | set(y.columns)
    other = all_cols - ids - {c for c in all_cols if any(fn(c) for fn in categories.values())}
    if other:
        categories['Other Outputs'] = lambda c: c in other

    def fmt_sheet(s):
        s.sheet_view.showGridLines = False
        for cells in s.iter_cols():
            width = max((len(str(c.value)) for c in cells[:min(len(cells),30)] if c.value is not None), default=12)
            s.column_dimensions[cells[0].column_letter].width = min(46,max(15,width+3))

    def header(s, row):
        for cell in s[row]:
            if cell.value is not None:
                cell.fill=PatternFill('solid',fgColor='193B55')
                cell.font=Font(color='FFFFFF',bold=True)
                cell.alignment=Alignment(wrap_text=True,vertical='center')
        s.row_dimensions[row].height=32

    def number_format(name):
        if 'cost' in name.lower(): return '#,##0.00;[Red](#,##0.00)'
        if name=='PUE' or name.startswith(('WUE_','CUE_')): return '0.000000'
        if name=='hour_index': return '0'
        return '#,##0.000'

    with pd.ExcelWriter(folder/'Competition_Results.xlsx',engine='openpyxl') as w:
        summary.to_excel(w,sheet_name='Case Summary',index=False)
        sh=w.sheets['Case Summary']; header(sh,1); sh.freeze_panes='A2'
        for i in range(2,sh.max_row+1):
            unit=sh.cell(i,3).value
            sh.cell(i,2).number_format = '#,##0.00' if unit=='USD' else ('0.000000' if unit in ('-','L/kWh','kgCO2/kWh') else '#,##0.000')
        fmt_sheet(sh); sh.column_dimensions['A'].width=49
        for name,selector in categories.items():
            # Annual at the top, then monthly; hourly in a separate dedicated tab.
            annual_cols=['period']+[c for c in y if selector(c)]
            monthly_cols=['period']+[c for c in m if selector(c)]
            hourly_cols=['hour_index','hour_start']+[c for c in h if selector(c)]
            # Same set/order of columns in both summary sections, with blanks for unavailable fields.
            cols=list(dict.fromkeys(annual_cols+monthly_cols))
            y.reindex(columns=cols).to_excel(w,sheet_name=name,index=False,startrow=1)
            m.reindex(columns=cols).to_excel(w,sheet_name=name,index=False,startrow=5)
            sh=w.sheets[name]
            for row,title in [(1,'ANNUAL TOTAL / PERIOD METRIC'),(5,'MONTHLY TOTAL / PERIOD METRIC')]:
                sh.cell(row,1,title).font=Font(bold=True,color='193B55',size=13)
            for row in (2,6): header(sh,row)
            for row in [3]+list(range(7,19)):
                for i,c in enumerate(cols,1): sh.cell(row,i).number_format=number_format(c)
            sh.freeze_panes='B7'; fmt_sheet(sh); sh.column_dimensions['A'].width=39
            if len(hourly_cols)>2:
                hn='Hourly '+name
                h[hourly_cols].to_excel(w,sheet_name=hn,index=False)
                sh=w.sheets[hn]; header(sh,1); sh.freeze_panes='C2'; sh.auto_filter.ref=sh.dimensions
                for i,c in enumerate(hourly_cols,1):
                    if c!='hour_start':
                        for cell in sh[get_column_letter(i)][1:]: cell.number_format=number_format(c)
                fmt_sheet(sh)
        checks.to_excel(w,sheet_name='Validation',index=False)
        sh=w.sheets['Validation']; header(sh,1); fmt_sheet(sh); sh.column_dimensions['A'].width=76
        notes.to_excel(w,sheet_name='Assumptions',index=False)
        sh=w.sheets['Assumptions']; header(sh,1); sh.column_dimensions['A'].width=110
        for row in sh.iter_rows(min_row=2):
            row[0].alignment=Alignment(wrap_text=True,vertical='top'); sh.row_dimensions[row[0].row].height=32

    def plot(name,columns,ylabel,scale=1,monthly=False,stack=False):
        df=m if monthly else h; x=range(1,13) if monthly else (h.hour_index-1)/24
        fig,ax=plt.subplots(figsize=(12,4)); bottom=0
        for col,label in columns:
            v=df[col]/scale
            if monthly: ax.bar(x,v,bottom=bottom if stack else None,label=label); bottom=bottom+v
            else: ax.plot(x,v,lw=.7,label=label)
        ax.set(xlabel='Month' if monthly else 'Day',ylabel=ylabel,title=name.replace('_',' ')); ax.grid(alpha=.25)
        if monthly: ax.set_xticks(range(1,13))
        else: ax.set_xlim(0,365)
        if len(columns)>1: ax.legend()
        fig.tight_layout(); fig.savefig(figs/(name+'.png'),dpi=300); plt.close(fig)
    for name,cols,unit,scale in [('IT_Load',[('IT_avg_kW','IT')],'MW',1000),('Facility_Temperatures',[('T_facility_sup_avg_C','Supply'),('T_facility_ret_avg_C','Return')],'°C',1),('PUE',[('PUE','PUE')],'-',1),('WUE',[('WUE_site_L_per_kWh','Site'),('WUE_source_L_per_kWh','Source')],'L/kWh',1),('CUE',[('CUE_kgCO2_per_kWh','CUE')],'kgCO2/kWh',1),('Cooling_Power',[('cooling_avg_kW','Cooling')],'kW',1),('Weather',[('T_outdoor_DB_avg_C','DB'),('T_outdoor_WB_avg_C','WB')],'°C',1),('Hourly_Cooling_Cost',[('Cost_cooling_total_USD','Cooling utility')],'USD/hour',1)]: plot(name,cols,unit,scale)
    plot('Monthly_Cooling_Energy',[('cooling_energy_kWh','Cooling')],'MWh',1000,True)
    plot('Monthly_Potable_Water',[('potable_water_m3','Potable')],'m3',1,True)
    plot('Monthly_Cooling_Cost',[('Cost_cooling_USD','Cooling electricity'),('Cost_water_USD','Potable'),('Cost_reclaimed_USD','Reclaimed'),('Cost_sewer_USD','Sewer')],'USD',1,True,True)
    plot('Monthly_Total_Cost',[('Cost_electricity_USD','Facility electricity'),('Cost_water_sewer_USD','Water and sewer')],'USD',1,True,True)
    print(summary.to_string(index=False)); print('Saved', (folder/'Competition_Results.xlsx').resolve()); print('Cost sheets: Cost, Hourly Cost')

    plot('CPU_Oil_Temperatures',[('T_CPU_end_C','CPU'),('T_oil_end_C','Oil')],'°C')
    plot('Monthly_Carbon',[('CO2_kg','CO2')],'t CO2',1000,True)


def main():
    root=Path(__file__).resolve().parent.parent
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('mat',nargs='?',type=Path,default=root/'DryWetMea.mat')
    p.add_argument('--out',type=Path,default=root/'Results')
    p.add_argument('--year',type=int,default=2025,help='Non-leap calendar label; not a verified source year')
    p.add_argument('--csv',action='store_true',help='Also save optional intermediate CSV files')
    a=p.parse_args()
    if not a.mat.is_file(): p.error(f'MAT file not found: {a.mat}. Pass its path explicitly.')
    print(f'Reading {a.mat.resolve()}')
    h,m,y,checks=extract(a)
    if a.csv:
        for df,name in [(h,'hourly_8760.csv'),(m,'monthly.csv'),(y,'annual.csv')]:
            df.to_csv(a.out/name,index=False,encoding='utf-8-sig')
    report(h,m,y,checks,a.out)
    print('Completed. Inspect Validation and Assumptions before reporting.')

if __name__=='__main__':
    main()
