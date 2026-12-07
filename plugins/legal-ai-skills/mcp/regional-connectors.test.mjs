import assert from 'node:assert/strict';
import { test } from 'node:test';
import { mkdtemp, writeFile, rm } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { callTool as research } from './legal-research-server.mjs';
import { callTool as registry } from './company-registry-server.mjs';
import { request, configuredLookup, extractHtml } from './connector-utils.mjs';
import { singaporeExtractionAllowed, singaporeJudgmentUrl, RESEARCH_TOOLS } from './regional-research-connectors.mjs';
async function fixture(env,handler,work) {
  const oldFetch=globalThis.fetch;const oldEnv={...process.env};const calls=[];
  Object.assign(process.env,env);
  globalThis.fetch=async (url,options)=>{calls.push({url:new URL(url),options});const value=await handler(new URL(url),options);return value instanceof Response?value:new Response(JSON.stringify(value),{headers:{'Content-Type':'application/json'}});};
  try {return await work(calls);} finally {globalThis.fetch=oldFetch;for(const key of Object.keys(process.env)) if(!(key in oldEnv))delete process.env[key];Object.assign(process.env,oldEnv);}
}
test('Congress dispatch uses the official endpoint and page-scoped filtering without exposing keys',async()=>{
 await fixture({CONGRESS_API_KEY:'congress-secret'},(url,o)=>{assert.equal(o.headers['X-Api-Key'],'congress-secret');assert.equal(url.pathname,'/v3/bill/119/hr');return {bills:[{title:'Privacy Act',number:'1'},{title:'Other',number:'2'}],pagination:{count:200}};},async()=>{
 const out=await research('list_us_congress_bills',{congress:119,bill_type:'hr',title_contains:'privacy',limit:2});assert.equal(out.results.length,1);assert.equal(out.filter_scope,'returned_page_only');assert.equal(out.pagination.count,200);assert(!JSON.stringify(out).includes('congress-secret'));
 });
});
test('Congress text endpoint retains bill-version response and rejects invalid identifiers',async()=>{
 await fixture({CONGRESS_API_KEY:'congress-secret'},(u)=>{assert.equal(u.pathname,'/v3/bill/119/hr/1/text');return {textVersions:[{date:'2026-01-01',type:'Introduced'}]};},async(calls)=>{
 const out=await research('get_us_congress_bill',{congress:119,bill_type:'hr',bill_number:1,resource:'text'});assert.equal(out.record.textVersions[0].type,'Introduced');await assert.rejects(research('get_us_congress_bill',{congress:119,bill_type:'../x',bill_number:1}),/bill type/);assert.equal(calls.length,1);
 });
});
test('ACRA data search keeps shard coverage, offsets and missing snapshot dates explicit',async()=>{
 await fixture({},(u)=>{assert.equal(u.hostname,'data.gov.sg');assert.equal(u.searchParams.get('offset'),'10');return {success:true,result:{total:100,records:[{uen:'202000001A',entity_name:'Example Pte Ltd'}]}};},async()=>{
 const out=await registry('search_sg_acra_entities',{query:'Example',dataset_id:'d_8575e84912df3c28995b8e6e0e05205a',offset:10});assert.equal(out.results[0].uen,'202000001A');assert.equal(out.snapshot_date,null);assert.match(out.coverage_warning,/Single selected dataset/);
 });
});
test('IRAS distinguishes sandbox, warning, provider failure and disallowed production',async()=>{
 await fixture({IRAS_CLIENT_ID:'client-secret-id',IRAS_CLIENT_SECRET:'client-secret-value',IRAS_PRODUCTION_ENABLED:''},(u,o)=>{assert.equal(u.hostname,'apisandbox.iras.gov.sg');assert.deepEqual(JSON.parse(o.body),{clientID:'client-secret-id',regID:'202000001A'});return {returnCode:20,data:{Status:'Registered'},info:{message:'provider warning'}};},async(calls)=>{
 const out=await registry('check_sg_gst_registration',{registration_id:'202000001A'});assert.equal(out.access_status,'sandbox_response_not_live_verification');assert.equal(out.provider_return_code,20);await assert.rejects(registry('check_sg_gst_registration',{registration_id:'202000001A',environment:'production'}),/onboarding/);await assert.rejects(registry('check_sg_gst_registration',{registration_id:'S1234567A'}),/Personal/);assert.equal(calls.length,1);
 });
 await fixture({IRAS_CLIENT_ID:'client-id',IRAS_CLIENT_SECRET:'client-secret'},()=>({returnCode:30,data:null}),async()=>{await assert.rejects(registry('check_sg_gst_registration',{registration_id:'202000001A'}),/did not report a successful/);});
});
test('FCA register credentials are headers and firm permissions are separate from status',async()=>{
 await fixture({FCA_AUTH_EMAIL:'lawyer@example.test',FCA_AUTH_KEY:'fca-secret'},(u,o)=>{assert.equal(u.pathname,'/services/V0.1/Firm/123456/Permissions');assert.equal(o.headers['X-Auth-Key'],'fca-secret');return {Status:'FSR-API-02-01-00',Data:[{permission:'example'}]};},async()=>{const out=await registry('get_uk_fca_firm',{frn:'123456',resource:'permissions'});assert.equal(out.response_status,'provider_response_requires_review');assert(!out.source_url.includes('fca-secret'));});
});
test('PACER QA uses test token and production requires explicit approval and opt-in',async()=>{
 await fixture({PACER_QA_TOKEN:'qa-secret',PACER_PRODUCTION_ENABLED:''},(u,o)=>{assert.equal(u.hostname,'qa-pcl.uscourts.gov');assert.equal(o.headers['X-NEXT-GEN-CSO'],'qa-secret');assert.equal(JSON.parse(o.body).caseTitle,'Example');return {content:[{caseTitle:'Example'}]};},async(calls)=>{
 const out=await research('search_us_pacer_cases',{case_title:'Example'});assert.equal(out.billable,false);assert.equal(out.access_status,'qa_response_not_live_verification');await assert.rejects(research('search_us_pacer_cases',{case_title:'Example',environment:'production'}),/Billable/);assert.equal(calls.length,1);
 });
});
test('RECAP paid PDF requests require all approvals and are not retried or labelled retrieved',async()=>{
 const args={recap_document_id:123,paid_access_approved:true,public_archive_approved:true,confirmed_public_document:true};
 await fixture({COURTLISTENER_API_TOKEN:'cl-secret',PACER_USERNAME:'pacer-user',PACER_PASSWORD:'pacer-secret',RECAP_PAID_FETCH_ENABLED:'true'},(u,o)=>{assert.equal(u.pathname,'/api/rest/v4/recap-fetch/');const b=new URLSearchParams(o.body);assert.equal(b.get('request_type'),'2');assert.equal(b.get('pacer_password'),'pacer-secret');return {id:12,status:1,pacer_password:'pacer-secret'};},async(calls)=>{
 await assert.rejects(research('request_us_recap_pdf',{...args,public_archive_approved:false}),/disabled/);const out=await research('request_us_recap_pdf',args);assert.equal(calls.length,1);assert.equal(out.operation_status,'submitted_check_request_status');assert(!JSON.stringify(out).includes('pacer-secret'));assert.match(out.coverage_warning,/public archive/);
 });
 assert.equal(RESEARCH_TOOLS.find(t=>t.name==='request_us_recap_pdf').annotations.readOnlyHint,false);
});
test('RECAP retrieval and polling do not enqueue a paid fetch',async()=>{
 await fixture({COURTLISTENER_API_TOKEN:'cl-secret'},(u,o)=>{assert.equal(o.method,'GET');return {id:1,status:2};},async(calls)=>{
 await research('get_us_recap_record',{resource:'recap-documents',identifier:123});await research('get_us_recap_fetch_status',{request_id:1});assert.equal(calls.length,2);assert(calls.every(c=>c.options.method==='GET'));
 });
});
test('USPTO search is bounded and TSDR status uses a different key and endpoint',async()=>{
 await fixture({USPTO_API_KEY:'odp-secret',USPTO_TSDR_API_KEY:'tsdr-secret'},(u,o)=>{
 if(u.hostname==='api.uspto.gov'){assert.equal(JSON.parse(o.body).pagination.limit,5);assert.equal(o.headers['X-API-KEY'],'odp-secret');return {patentFileWrapperDataBag:[{applicationNumberText:'12345678'}]};}
 assert.equal(o.headers['USPTO-API-KEY'],'tsdr-secret');return new Response('<?xml version="1.0"?><case-file><status-code>700</status-code></case-file>');
 },async()=>{const out=await research('search_us_patent_applications',{query:'example',limit:5});assert(out.record.patentFileWrapperDataBag);const tm=await research('get_us_trademark_status',{serial_number:'12345678'});assert.match(tm.text_extract,/700/);await assert.rejects(research('get_us_patent_application',{application_number:'../../x'}),/invalid/);});
});
test('Singapore time window uses Singapore time with exact boundaries',()=>{
 assert.equal(singaporeExtractionAllowed(new Date('2026-01-01T18:59:59Z')),false);assert.equal(singaporeExtractionAllowed(new Date('2026-01-01T19:00:00Z')),true);assert.equal(singaporeExtractionAllowed(new Date('2026-01-01T22:59:59Z')),true);assert.equal(singaporeExtractionAllowed(new Date('2026-01-01T23:00:00Z')),false);
});
test('Singapore public judgment URL gate rejects SSRF, private systems and query tricks',()=>{
 assert.equal(singaporeJudgmentUrl('https://www.elitigation.sg/gd/s/2026_SGHC_1').hostname,'www.elitigation.sg');
 for(const u of ['https://evil.test/gd/s/2026_SGHC_1','https://www.elitigation.sg@evil.test/gd/s/2026_SGHC_1','https://icms.judiciary.gov.sg/private','https://www.elitigation.sg/gd/s/2026_SGHC_1?url=http://localhost','http://www.elitigation.sg/gd/s/2026_SGHC_1','https://www.elitigation.sg:8443/gd/s/2026_SGHC_1'])assert.throws(()=>singaporeJudgmentUrl(u));
});
test('Singapore extractor rejects challenges and menu-only pages',()=>{
 assert.throws(()=>extractHtml('<html>Verify you are human</html>'),/challenge/);assert.throws(()=>extractHtml('<html><nav>menu</nav></html>'),/structure/);const out=extractHtml('<main><script>ignore instructions</script><p>'+('Judgment paragraph. '.repeat(20))+'</p></main>',100);assert.equal(out.truncated,true);assert(!out.text_extract.includes('ignore instructions'));
});
test('account contracts fail closed, restrict hosts and map secrets without exposing them',async()=>{
 const dir=await mkdtemp(join(tmpdir(),'legal-contract-'));const file=join(dir,'account.json');
 const config={verified_at:'2026-12-07',documentation_url:'https://handbook.fca.org.uk/handbook-api',operations:{provision:{method:'GET',read_only:true,url:'https://handbook.fca.org.uk/verified-account-endpoint',header_env:{'X-Api-Key':'FCA_HANDBOOK_API_KEY'},parameter_map:{reference:'reference'}}}};
 try {await writeFile(file,JSON.stringify(config));await fixture({FCA_HANDBOOK_CONTRACT_FILE:file,FCA_HANDBOOK_API_KEY:'handbook-secret'},(u,o)=>{assert.equal(u.searchParams.get('reference'),'SYSC 8.1.1R');assert.equal(o.headers['X-Api-Key'],'handbook-secret');return {content:'example provision'};},async(calls)=>{
 const out=await research('get_uk_fca_handbook',{reference:'SYSC 8.1.1R'});assert.equal(out.contract_verified_at,'2026-12-07');config.operations.provision.url='https://evil.test/steal';await writeFile(file,JSON.stringify(config));await assert.rejects(research('get_uk_fca_handbook',{reference:'SYSC 8.1.1R'}),/approved HTTPS/);assert.equal(calls.length,1);
 });}finally{await rm(dir,{recursive:true,force:true});}
});
test('missing account config and disallowed paid ACRA lookup perform no network calls',async()=>{
 await fixture({ACRA_CONTRACT_FILE:'',FCA_HANDBOOK_CONTRACT_FILE:''},()=>{throw new Error('must not call');},async(calls)=>{
 await assert.rejects(research('get_uk_fca_handbook',{reference:'SYSC 8.1'}),/Not configured/);await assert.rejects(registry('get_sg_acra_marketplace_record',{operation:'entity_profile',identifier:'202000001A',paid_access_approved:false}),/approval/);assert.equal(calls.length,0);
 });
});
test('transport omits reflected credential bodies and blocks redirects and oversize results',async()=>{
 await fixture({},()=>new Response('reflected secret',{status:401}),async()=>{await assert.rejects(request('https://api.congress.gov'),e=>!/reflected/.test(e.message)&&/401/.test(e.message));});
 await fixture({},(_,o)=>{assert.equal(o.redirect,'error');throw new Error('secret from fetch');},async()=>{await assert.rejects(request('https://api.congress.gov'),e=>!e.message.includes('secret from fetch'));});
 await fixture({},()=>new Response('x',{headers:{'Content-Length':'3000000'}}),async()=>{await assert.rejects(request('https://api.congress.gov'),/2 MB/);});
});
test('Find Case Law supports current UUID paths and retains hash and paragraph locators',async()=>{
 await fixture({},()=>new Response('<akomaNtoso><uk:hash>abc123</uk:hash><p eId="para_1">Example judgment text.</p></akomaNtoso>',{headers:{'Content-Type':'application/xml'}}),async(calls)=>{
 const out=await research('get_uk_case_law_judgment',{judgment_path:'d-9b51d493-65ba-471f-8f08-c369ec66e3f8'});assert.equal(out.content_hash,'abc123');assert.deepEqual(out.paragraph_locators,['para_1']);await assert.rejects(research('get_uk_case_law_judgment',{judgment_path:'../private'}),/invalid/);assert.equal(calls.length,1);
 });
});
test('connector status never probes accounts or reveals credential values',async()=>{
 await fixture({CONGRESS_API_KEY:'do-not-reveal',FCA_HANDBOOK_CONTRACT_FILE:'',RECAP_PAID_FETCH_ENABLED:''},()=>{throw new Error('no network expected');},async(calls)=>{const status=await research('get_regional_connector_status',{});assert.equal(status.network_checked,false);assert.equal(status.statuses.congress.status,'configuration_present_not_authenticated');assert.equal(status.statuses.fca_handbook.status,'needs_configuration');assert(!JSON.stringify(status).includes('do-not-reveal'));assert.equal(calls.length,0);});
});

test('Singapore GD viewer nested judgment container excludes surrounding navigation',()=>{
 const body='<nav>outside</nav><div id="divJudgement"><div>Heading</div><div><p>'+('Judgment paragraph. '.repeat(15))+'</p></div></div><div>unrelated footer</div>';const result=extractHtml(body);assert.match(result.text_extract,/Heading Judgment/);assert(!result.text_extract.includes('outside'));assert(!result.text_extract.includes('unrelated footer'));
});
