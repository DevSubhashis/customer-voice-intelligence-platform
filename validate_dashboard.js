// Optional Node.js test; simulates DOM for dashboard render and filter logic, not visual rendering.
const fs=require('fs'),vm=require('vm'),assert=require('assert/strict'),path=require('path');
const dir=path.join(__dirname,'outputs');
const html=fs.readFileSync(path.join(dir,'11_management_dashboard.html'),'utf8');
const script=html.match(/<script>([\s\S]*?)<\/script>/)[1], els={};
function el(){return {value:'',children:[],listeners:{},innerHTML:'',textContent:'',appendChild(o){this.children.push(o);if(!this.value)this.value=o.value},addEventListener(e,f){this.listeners[e]=f}}}
const document={getElementById(id){return els[id]??=el()},createElement(){return el()}};
vm.runInContext(script,vm.createContext({document}));assert(els.scope.textContent.includes('2,400'));
const fixed=els.customer.innerHTML;
const data=JSON.parse(fs.readFileSync(path.join(dir,'11_dashboard_data.json'),'utf8'));
let n=0;for(const v of data.views){els.channel.value=v.channel;els.region.value=v.region;els.channel.listeners.change();assert(els.scope.textContent.includes(v.records.toLocaleString('en-IN')+' records'));assert(els.kpis.innerHTML.includes(v.negative_pct.toLocaleString('en-IN',{minimumFractionDigits:2,maximumFractionDigits:2})+'%'));assert.equal(els.customer.innerHTML,fixed);n++}
els.reset.listeners.click();assert.equal(els.channel.value,'All');assert.equal(els.region.value,'All');assert(els.scope.textContent.includes('2,400'));assert.equal((els.actions.innerHTML.match(/<tr>/g)||[]).length,7);
console.log('PASS: '+n+' filter views; reset, fixed customer scope and seven actions checked with simulated DOM. Browser visual QA remains manual.');
