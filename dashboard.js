"use strict";
const main = document.querySelector("#dashboard");
const buttons = [...document.querySelectorAll("[data-page]")];
const count = n => n.toLocaleString("en-US");
const money = n => new Intl.NumberFormat("en-US",{style:"currency",currency:"USD",maximumFractionDigits:0}).format(n/100);
const rate = (a,b) => b ? (100*a/b).toFixed(1)+"%" : "—";
const total = (rows,index) => rows.reduce((sum,row)=>sum+row[index],0);
const unique = (rows,index) => [...new Set(rows.map(row=>row[index]))].sort();
const calendarOffset = (month,n) => new Date(Date.UTC(+month.slice(0,4),+month.slice(5)-1+n,1)).toISOString().slice(0,7);
const values = () => [...main.querySelectorAll("select")].map(s=>s.value);
const match = (choice,value) => !choice || choice===value;
const configs = {
 sales: {title:"Sales performance and revenue drivers", blurb:"Compare 2024 and 2025 net revenue, profitability and volume by region, channel and product.",
         controls:[["Region",unique(recordsSales,1)],["Channel",unique(recordsSales,2)],["Product",unique(recordsSales,3)]], run:sales},
 funnel:{title:"Acquisition funnel and paid retention", blurb:"Trace signups through trial and paid conversion, then compare paid cohorts after acquisition.",
         controls:[["Channel",unique(recordsFunnel,1)],["Signup month",unique(recordsFunnel,0)]],run:funnel},
 crm:{title:"CRM cleanup and reporting readiness",blurb:"Audit duplicate removal, field validity and the share of records ready for reporting.",
      controls:[["Team",unique(recordsCRM,0)]],run:crm}
};
function table(title,columns,rows) {
 return '<section class="panel"><h3>'+title+'</h3><div class="table-wrap"><table><thead><tr>'+columns.map(c=>'<th scope="col">'+c+'</th>').join("")+'</tr></thead><tbody>'+rows.map(r=>'<tr>'+r.map(v=>'<td>'+v+'</td>').join("")+'</tr>').join("")+'</tbody></table></div></section>';
}
function bars(title,rows,format) {
 const max = Math.max(1,...rows.map(r=>Math.abs(r[1])));
 return '<section class="panel"><h3>'+title+'</h3><div class="bars">'+rows.map(([k,v])=>'<div class="bar"><span>'+k+'</span><span class="track" aria-hidden="true"><span class="fill '+(v<0?'negative':'')+'" style="width:'+(100*Math.abs(v)/max)+'%"></span></span><strong>'+format(v)+'</strong></div>').join("")+'</div></section>';
}
function result(metrics,sections,finding) {
 return '<div class="metrics">'+metrics.map(([k,v])=>'<div class="metric"><span>'+k+'</span><strong>'+v+'</strong></div>').join("")+'</div><div class="grid">'+sections.join("")+'</div><aside class="finding"><h3>Decision note</h3><p>'+finding+'</p></aside>';
}
function sales([region,channel,product]) {
 const rows=recordsSales.filter(r=>match(region,r[1])&&match(channel,r[2])&&match(product,r[3]));
 const current=rows.filter(r=>r[0].startsWith("2025")),previous=rows.filter(r=>r[0].startsWith("2024"));
 const a=total(current,4), b=total(previous,4), profit=total(current,5);
 const groups=unique(rows,1).flatMap(r=>unique(rows,3).map(p=>[r+" / "+p,total(current.filter(x=>x[1]===r&&x[3]===p),4)-total(previous.filter(x=>x[1]===r&&x[3]===p),4)]));
 const losers=groups.filter(r=>r[1]<0).sort((a,b)=>a[1]-b[1]).slice(0,5);
 const monthly=Array.from({length:12},(_,i)=>String(i+1).padStart(2,"0")).map(m=>{
   const x=total(current.filter(r=>r[0].endsWith("-"+m)),4),y=total(previous.filter(r=>r[0].endsWith("-"+m)),4);
   return [m,money(y),money(x),rate(x-y,y)];
 });
 return result([["2025 net revenue",money(a)],["Revenue YoY",rate(a-b,b)],["2025 profit",money(profit)],["2025 profit margin",rate(profit,a)],["2025 source order count",count(total(current,6))]],
 [table("Monthly revenue comparison",["Month","2024","2025","YoY"],monthly),
 bars("Largest negative revenue contributions",losers,money)],
 losers.length?"Revenue changed by "+money(a-b)+". "+losers[0][0]+" had the largest negative contribution ("+money(losers[0][1])+"). Check volume, average revenue per order and discounts before assigning a cause.":"Revenue changed by "+money(a-b)+". This selection has no negative regional product contribution.");
}
function funnel([channel,month]) {
 const rows=recordsFunnel.filter(r=>match(channel,r[1])&&match(month,r[0]));
 const trial=total(rows,2),paid=total(rows,3);
 const cohorts=unique(rows.filter(r=>r[4]),4).map(m=>{
   const x=rows.filter(r=>r[4]===m);
   const cell=n=>{const t=calendarOffset(m,n);if(t>"2025-08")return "Pending";const y=x.filter(r=>r.slice(5).includes(t)).length;return rate(y,x.length)+" ("+y+"/"+x.length+")"};
   return [m,count(x.length),cell(1),cell(2)];
 });
 return result([["Signups",count(rows.length)],["Trials",count(trial)],["Paid",count(paid)],["Signup → paid",rate(paid,rows.length)],["Trial → paid",rate(paid,trial)]],
 [bars("30-day funnel",[["Signups",rows.length],["Trials",trial],["Paid",paid]],count),
 table("Paid-cohort retention",["Paid month","Paid","Month 1","Month 2"],cohorts)],
 (rows.length-trial)+" signups did not reach trial and "+(trial-paid)+" trials did not convert. Compare both losses by channel. Retention uses activity in the exact calendar month after payment, with August 2025 as the last observed month.");
}
function crm([team]) {
 const rows=recordsCRM.filter(r=>match(team,r[0])),kept=rows.filter(r=>r[1]);
 const badStage=kept.filter(r=>!r[2]).length,badEmail=kept.filter(r=>!r[3]).length,ready=kept.filter(r=>r[2]&&r[3]);
 return result([["Raw rows",count(rows.length)],["Unique leads",count(kept.length)],["Duplicates removed",count(rows.length-kept.length)],["Report-ready leads",count(ready.length)],["Ready rate",rate(ready.length,kept.length)]],
 [bars("Field issues among unique leads",[["Invalid stage",badStage],["Invalid email",badEmail],["Any field issue",kept.length-ready.length]],count),
 table("Report-ready lead stages",["Stage","Leads"],["new","booked","attended","closed"].map(stage=>[stage,count(ready.filter(r=>r[4]===stage).length)]))],
 (kept.length-ready.length)+" canonical records need remediation. Field issue counts can overlap. The newest record wins by updated date, with row ID used to break ties.");
}
function openProject(key) {
 const c=configs[key];
 buttons.forEach(b=>b.setAttribute("aria-current",String(b.dataset.page===key)));
 main.innerHTML='<article><div class="intro"><div><h2>'+c.title+'</h2><p>'+c.blurb+'</p></div><span class="status">Simulated data</span></div><div class="filters">'+c.controls.map(([k,choices])=>'<label>'+k+'<select><option value="">All</option>'+choices.map(x=>'<option>'+x+'</option>').join("")+'</select></label>').join("")+'<button type="button" id="reset">Reset filters</button></div><div id="results" aria-live="polite"></div></article>';
 const update=()=>{document.querySelector("#results").innerHTML=c.run(values());};
 main.querySelectorAll("select").forEach(s=>s.addEventListener("change",update));
 main.querySelector("#reset").addEventListener("click",()=>{main.querySelectorAll("select").forEach(s=>s.value="");update();});
 update();
}
function route(){const key=window.location.hash.slice(1);openProject(Object.hasOwn(configs,key)?key:"sales");}
buttons.forEach(b=>b.addEventListener("click",()=>{window.location.hash=b.dataset.page}));
window.addEventListener("hashchange",route);
route();

