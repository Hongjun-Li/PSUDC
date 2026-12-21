from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
from xml.sax.saxutils import escape
from xml.etree import ElementTree as ET
import openpyxl as xl
from openpyxl.styles import Font,Alignment,Border,Side
from openpyxl.utils import get_column_letter as col
p=Path(__file__).resolve().parent/"Reports"/"v28"/"six_cases"
src=list(xl.load_workbook(p/'ashrae_report.xlsx',data_only=True)['Summary'].values)
data=[dict(zip(src[0],r)) for r in src[1:]]
eq=[('Open cooling tower',600000,0,5,5),('Dry cooler',2100000,5,0,5),('Water-cooled chiller',3300000,5,5,5),('Plate-and-frame HX (4 MW)',300000,5,5,5),('Liquid-to-liquid CDU (2 MW)',1500000,9,9,9)]
cap=[sum(r[1]*r[i] for r in eq) for i in [2,2,3,3,4,4]]
cost=[x['totalCost_USD'] for x in data]
total=[(c+20*o)/1e6 for c,o in zip(cap,cost)]
rank=[sorted(total).index(t)+1 for t in total]
assert rank==[6,3,4,1,5,2]
title="Table 2.  Annual performance and cost comparison under the proposed controller."
base_idx = [d['case'] for d in data].index('Evap30')
note="CAPEX covers the five quoted equipment types at 15 MW IT. Annual OPEX includes energy, demand, water and sewer charges. The 20-year cost assumes constant OPEX without discounting. Simple payback vs Evap30 equals incremental CAPEX divided by annual OPEX savings. Evap40 saves operating costs with no additional investment. Calculations use unrounded values."
rows=[['Metric']+[d['case'] for d in data]]
digits=[0]
for label,k,n in [('Chiller energy (MWh)','chiller_MWh',0),('Pump energy (MWh)','pump_MWh',0),('Heat rejection fan energy (MWh)','fan_MWh',0),('Facility energy (MWh)','facility_MWh',0),('Cooling energy (MWh)','cooling_MWh',0),('Peak cooling demand (kW)','peakCool_kW',0),('PUE','PUE_annual',3),('Tower evaporation (m³)','evaporation_m3',0),('Tower blowdown (m³)','blowdown_m3',0),('Potable water (m³)','potable_m3',0),('Site WUE (L/kWh)','WUE_site_L_per_kWh',2),('Source WUE (L/kWh)','WUE_source_L_per_kWh',2),('Full FC (h)','H_fullFC',0),('Mechanical cooling (h)','H_mechanical',0),('Wet operation (h)','H_wetReject',0),('Carbon (t CO₂e)','carbon_t',0)]:
 rows.append([label]+[d[k] for d in data]);digits.append(n)
for label,k in [('Energy charge ($)','energyCost_USD'),('Demand charge ($)','demandCost_USD'),('Electricity cost ($)','electricity_USD'),('Water supply cost ($)','water_USD'),('Sewer cost ($)','sewer_USD'),('Water and sewer cost ($)','waterSewerCost_USD')]:
 rows.append([label]+[d[k] for d in data]);digits.append(0)
rows.extend([['Annual OPEX ($M)']+[v/1e6 for v in cost],['Equipment CAPEX ($M)']+[v/1e6 for v in cap],['CAPEX ($/kW IT)']+[v/15000 for v in cap],['20-year cost ($M)']+total,['20-year cost rank']+rank])
digits.extend([3,2,0,2,0])
def payback(i,b):
 if i==b:return "Ref."
 if cost[i]>=cost[b]:return "None"
 return max(0,cap[i]-cap[b])/(cost[b]-cost[i])
rows.append(["Simple payback vs Evap30 (yr)"]+[payback(i,base_idx) for i in range(6)])
digits.append(2)
def bold(i,j):return i==0 or j==6 or (i in (26,27) and j==4)
def fmt(i,j,v):
 if isinstance(v,str):return v
 return f'{v:,.{digits[i]}f}' if v else '0'
w=xl.Workbook();s=w.active;s.title='Table 2';s.sheet_view.showGridLines=False
s.merge_cells('A1:G1');s['A1']=title;s['A1'].font=Font(name='Times New Roman',size=15,bold=True);s['A1'].alignment=Alignment(horizontal='center')
s.row_dimensions[1].height=28
for i,row in enumerate(rows):
 for j,v in enumerate(row):
  cell=s.cell(i+2,j+1,v)
  cell.font=Font(name='Times New Roman',size=12,bold=bold(i,j))
  cell.alignment=Alignment(horizontal='center' if j else 'left',vertical='center')
  cell.border=Border(top=Side(style='medium' if i==0 else 'thin' if i in (17,23) else None),bottom=Side(style='medium' if i==28 else 'thin' if i==0 else None))
  if i and j:cell.number_format='#,##0'+('.'+'0'*digits[i] if digits[i] else '')+';-#,##0;0'
  s.column_dimensions[col(j+1)].width=37 if j==0 else 15
 s.row_dimensions[i+2].height=21
s.merge_cells('A31:G31');s['A31']=note;s['A31'].alignment=Alignment(wrap_text=True);s.row_dimensions[31].height=76
s.freeze_panes='B3';s.sheet_properties.pageSetUpPr.fitToPage=True;s.page_setup.orientation='landscape';s.page_setup.fitToWidth=1;s.page_setup.fitToHeight=1
q=w.create_sheet('Equipment');q.append(['Equipment','Unit cost (USD)','Dry units','Evap units','Hybrid units','Dry (USD)','Evap (USD)','Hybrid (USD)'])
for i,e in enumerate(eq,2):q.append(list(e)+[f'=B{i}*{k}{i}' for k in 'CDE'])
q.append(['Total CAPEX (USD)',None,None,None,None]+[f'=SUM({k}2:{k}6)' for k in 'FGH'])
q.append(['IT load (kW)',15000]);q.append(['Study period (years)',20])
q.append(['Configuration','Annual OPEX (USD)'])
for d,v in zip(data,cost):q.append([d['case'],v])
for j in range(1,9):q.column_dimensions[col(j)].width=38 if j==1 else 21
for row in q:
 for c in row:
  if c.row in (1,7,10):c.font=Font(bold=True)
  if c.row>1 and c.column>1:c.number_format='#,##0'
for j,k in enumerate('FFGGHH',2):
 a=col(j)
 for i,f in enumerate([f'Equipment!B{j+9}/1000000',f'Equipment!{k}7/1000000',f'{a}26*1000000/Equipment!B8',f'{a}26+{a}25*Equipment!B9',f'RANK({a}28,$B$28:$G$28,1)'],25):s.cell(i,j).value='='+f
pay=w.create_sheet('Simple payback')
pay.append(['Alternative','Reference','Extra CAPEX (USD)','OPEX saved (USD/yr)','Simple payback (yr)'])
for i,alt in enumerate(data):
 for b,base in enumerate(data):
  if i==b:continue
  l=pay.max_row+1
  a=col(i+2);z=col(b+2)
  pay.append([alt['case'],base['case'],f"=('Table 2'!{a}26-'Table 2'!{z}26)*1000000",f"=('Table 2'!{z}25-'Table 2'!{a}25)*1000000",f'=IF(D{l}<=0,"None",MAX(0,C{l})/D{l})'])
  if b==base_idx:s[f'{a}30']=f"='Simple payback'!E{l}"
  for k in 'CDE':pay[f'{k}{l}'].number_format='#,##0.00'
pay.freeze_panes='C2';pay.auto_filter.ref=pay.dimensions
for k in 'ABCDE':pay.column_dimensions[k].width=25
pay['A33']='None = no annual operating savings. Zero = no extra capital and positive annual savings.'
for cell in pay[1]:cell.font=Font(bold=True)
w.save(p/'Table_2_complete.xlsx')
def para(t,b=False,align='left',sz=19):
 return f'<w:p><w:pPr><w:spacing w:after="35" w:before="35"/><w:jc w:val="{align}"/></w:pPr><w:r><w:rPr><w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman"/><w:sz w:val="{sz}"/>'+('<w:b/>' if b else '')+'</w:rPr><w:t>'+escape(t)+'</w:t></w:r></w:p>'
widths=[3160]+[1120]*6
body=para(title,True,'center',22)+'<w:tbl><w:tblPr><w:tblW w:w="9880" w:type="dxa"/><w:jc w:val="center"/><w:tblLayout w:type="fixed"/><w:tblCellMar><w:left w:w="35" w:type="dxa"/><w:right w:w="35" w:type="dxa"/></w:tblCellMar></w:tblPr><w:tblGrid>'+''.join(f'<w:gridCol w:w="{v}"/>' for v in widths)+'</w:tblGrid>'
for i,row in enumerate(rows):
 body+='<w:tr>'
 for j,v in enumerate(row):
  border=''.join(f'<w:{side} w:val="single" w:sz="{size}" w:color="000000"/>' for side,size in [('top',14 if i==0 else 5 if i==11 else 0),('bottom',14 if i==15 else 6 if i==0 else 0)] if size)
  body+=f'<w:tc><w:tcPr><w:tcW w:w="{widths[j]}" w:type="dxa"/><w:tcBorders>{border}</w:tcBorders></w:tcPr>'+para(fmt(i,j,v),bold(i,j),'center' if j else 'left')+'</w:tc>'
 body+='</w:tr>'
body+='</w:tbl>'+para(note,sz=17)+'<w:sectPr><w:pgSz w:w="12240" w:h="15840"/><w:pgMar w:top="1080" w:bottom="1080" w:left="1080" w:right="1080"/></w:sectPr>'
with ZipFile(p/'Table_2_complete.docx','w',ZIP_DEFLATED) as z:
 z.writestr('[Content_Types].xml','<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/></Types>')
 z.writestr('_rels/.rels','<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/></Relationships>')
 z.writestr('word/document.xml','<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:body>'+body+'</w:body></w:document>')
with ZipFile(p/'Table_2_complete.docx') as z:
 for name in z.namelist():ET.fromstring(z.read(name))
assert xl.load_workbook(p/'Table_2_complete.xlsx').active['G30'].value.startswith('=')
assert s['D30'].value == 'Ref.'
print("Table 2 complete. Hybrid40 payback vs Evap30: %.2f years" % payback(5,base_idx))
