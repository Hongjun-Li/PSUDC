"""Export a Dymola MAT result to hourly, monthly and annual CSV files.
Run: python export_hourly.py DryWetMea.mat --out results30
Requires numpy and scipy. Dymola must save the named variables and hourly output.
"""
import argparse, csv, datetime as dt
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

def save(path,rows):
    with path.open('w',newline='',encoding='utf-8-sig') as f:
        w=csv.DictWriter(f,fieldnames=list(rows[0])); w.writeheader();w.writerows(rows)

def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('mat');p.add_argument('--out',default='results');p.add_argument('--year',type=int,default=2025);p.add_argument('--electricity-rate',type=float,help='Optional flat USD/kWh; not a demand tariff');p.add_argument('--water-sewer-rate',type=float,help='Optional flat combined USD/m3 of potable makeup');a=p.parse_args()
    r=Result(a.mat); t=np.arange(8761)*3600.; out=Path(a.out);out.mkdir(parents=True,exist_ok=True)
    if r.t[0]>1e-6 or r.t[-1]<t[-1]-1e-3: raise ValueError('A complete 365-day run is required.')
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
    if a.electricity_rate is not None:x['electricity_cost_USD_flat']=x['facility_energy_kWh']*a.electricity_rate
    if a.water_sewer_rate is not None:x['water_sewer_cost_USD_flat']=x['potable_water_m3']*a.water_sewer_rate
    if a.electricity_rate is not None and a.water_sewer_rate is not None:x['operating_cost_USD_flat']=x['electricity_cost_USD_flat']+x['water_sewer_cost_USD_flat']
    start=dt.datetime(a.year,1,1)
    if (dt.datetime(a.year+1,1,1)-start).days!=365:raise ValueError('Use a non-leap reporting year.')
    dates=[start+dt.timedelta(hours=i) for i in range(8760)]
    rows=[]
    for i,date in enumerate(dates):
        z={k:float(v[i]) for k,v in x.items()};rows.append(dict(hour_index=i+1,hour_start=date.isoformat(sep=' '),**z,**ratios(z)))
    save(out/'hourly_8760.csv',rows)
    def summary(mask,label):
        z={k:float(np.sum(v[mask])) for k,v in x.items() if not k.startswith('T_') and not k.endswith('_avg_kW')}
        z.update({k:float(np.mean(v[mask])) for k,v in x.items() if k.endswith('_avg_C')})
        z.update(peak_hourly_cooling_kW=float(np.max(x['cooling_avg_kW'][mask])),peak_hourly_facility_kW=float(np.max(x['facility_avg_kW'][mask])))
        return dict(period=label,**z,**ratios(z))
    month=np.array([v.month for v in dates]);save(out/'monthly.csv',[summary(month==i,f'{a.year}-{i:02d}') for i in range(1,13)])
    annual=summary(np.ones(8760,dtype=bool),str(a.year));annual.update(peak_recorded_cooling_kW=float(np.max(r.raw('PCoolingElectrical'))/1000),peak_recorded_facility_kW=float(np.max(r.raw('P_Total'))/1000),max_recorded_supply_C=float(np.max(r.raw('TWaterSupply'))-273.15),max_recorded_CPU_C=float(np.max(r.raw('TCPU'))-273.15),CO2_metric_tonnes=annual['CO2_kg']/1000)
    save(out/'annual.csv',[annual]); print(f'Exported {len(rows)} hourly rows, 12 monthly rows, 1 annual row to {out}')
    print(f"Annual PUE={annual['PUE']:.6f}, WUE_site={annual['WUE_site_L_per_kWh']:.6f}, CUE={annual['CUE_kgCO2_per_kWh']:.6f}")
    print('Check hourly energy closure, water balance, solver tolerance, and thermal compliance before reporting.')
if __name__=='__main__':main()
