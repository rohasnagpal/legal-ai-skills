import { tool, stringField as str, intField, text, integer, secret, request, provenance, configuredLookup, extractHtml, htmlText } from './connector-utils.mjs';
const approve={type:'boolean',const:true};
export const RESEARCH_TOOLS = [
  tool('get_regional_connector_status','Report local credential/configuration presence for optional US, UK and Singapore adapters. Makes no network calls and does not claim authentication or successful source access.',{},[]),
  tool('list_us_congress_bills','List a bounded page of Congress.gov bills, optionally filter that page by title. This is not full-text bill search or proof of enactment.',{congress:{type:'integer',minimum:1,maximum:300},bill_type:{type:'string',enum:['hr','s','hjres','sjres','hconres','sconres','hres','sres']},title_contains:str(),limit:intField(),offset:{type:'integer',minimum:0,maximum:1000}},['congress']),
  tool('get_us_congress_bill','Retrieve one Congress.gov bill, actions, amendments or text-version links. Distinguish bills, enacted laws and version dates.',{congress:{type:'integer',minimum:1,maximum:300},bill_type:{type:'string',enum:['hr','s','hjres','sjres','hconres','sconres','hres','sres']},bill_number:{type:'integer',minimum:1,maximum:100000},resource:{type:'string',enum:['record','actions','amendments','text'],default:'record'},limit:intField()},['congress','bill_type','bill_number']),
  tool('search_us_pacer_cases','Search PACER Case Locator by case title, one page at a time. Production searches are billable and need explicit approval; QA is test data.',{case_title:str(),environment:{type:'string',enum:['qa','production'],default:'qa'},page:{type:'integer',minimum:0,maximum:20},paid_access_approved:approve},['case_title']),
  tool('get_us_recap_record','Retrieve an existing CourtListener RECAP docket, docket entry or document metadata record; does not purchase missing documents or download arbitrary URLs.',{resource:{type:'string',enum:['dockets','docket-entries','recap-documents']},identifier:{type:'integer',minimum:1,maximum:2147483647}},['resource','identifier']),
  tool('request_us_recap_pdf','OPTIONAL PAID ACTION: request one public PACER PDF through RECAP. Consumes PACER charges and adds content to the public archive; never use for sealed/restricted records. Disabled unless explicitly enabled in the environment.',{recap_document_id:{type:'integer',minimum:1,maximum:2147483647},paid_access_approved:approve,public_archive_approved:approve,confirmed_public_document:approve},['recap_document_id','paid_access_approved','public_archive_approved','confirmed_public_document']),
  tool('get_us_recap_fetch_status','Check one previously authorised asynchronous RECAP fetch request; status retrieval does not enqueue a purchase.',{request_id:{type:'integer',minimum:1,maximum:2147483647}},['request_id']),
  tool('search_us_patent_applications','Search USPTO ODP patent application data with a bounded query. Requires an ODP API key; public application coverage only, not an IP clearance opinion.',{query:str(),limit:intField()},['query']),
  tool('get_us_patent_application','Retrieve USPTO ODP metadata for one patent application number; verify status, dates and prosecution documents separately.',{application_number:str()},['application_number']),
  tool('get_us_trademark_status','Retrieve a bounded TSDR status XML extract by US trademark serial number. Not a trademark availability search or clearance.',{serial_number:str(),max_chars:{type:'integer',minimum:1000,maximum:20000,default:12000}},['serial_number']),
  tool('get_uk_fca_handbook','Read a current FCA Handbook provision via an administrator-verified account API contract. Historical retrieval is unsupported.',{reference:str('Handbook provision reference, e.g. SYSC 8.1.1R.')},['reference']),
  tool('get_sg_legislation','Retrieve a bounded Singapore Statutes Online HTML extract for one Act or subsidiary instrument. Automated extraction only 03:00–07:00 Singapore time; no bypass of access challenges.',{legislation_path:str('Act/PDPA2012 or SL/... from the official SSO URL.'),valid_date:str('Optional YYYYMMDD historical date.'),max_chars:{type:'integer',minimum:1000,maximum:20000,default:12000}},['legislation_path']),
  tool('get_sg_public_judgment','Retrieve one publicly accessible Singapore judgment HTML page from an allowlisted official host, for permitted research or authorised reuse. No private court files or filing access.',{url:str('Official judiciary.gov.sg/judgments/... or elitigation.sg/gd/s/... URL.'),use_basis:{type:'string',enum:['permitted_research','permission_obtained']},max_chars:{type:'integer',minimum:1000,maximum:20000,default:12000}},['url','use_basis'])
];
for (const item of RESEARCH_TOOLS) item.annotations = { readOnlyHint: item.name !== 'request_us_recap_pdf', destructiveHint: false, openWorldHint: true, idempotentHint: !['request_us_recap_pdf','search_us_pacer_cases'].includes(item.name) };
export function singaporeExtractionAllowed(now=new Date()) { const h=(now.getUTCHours()+8)%24;return h>=3&&h<7; }
export function singaporeJudgmentUrl(value) {
  const u=new URL(text(value,'url'));if(u.protocol!=='https:'||u.username||u.password||u.port||u.search||u.hash)throw new Error('Use a clean official HTTPS judgment URL');
  if(!((u.hostname==='www.judiciary.gov.sg'&&/^\/judgments\/[a-z0-9/_-]+$/i.test(u.pathname))||(['www.elitigation.sg','elitigation.sg'].includes(u.hostname)&&/^\/gd\/s\/\d{4}_[A-Z0-9]+_\d+$/i.test(u.pathname))))throw new Error('Only official public judgment paths are allowed');return u;
}
export async function researchConnector(name,a) {
  if(name==='get_regional_connector_status') {
    const sources={congress:['CONGRESS_API_KEY'],pacer_qa:['PACER_QA_TOKEN'],pacer_production:['PACER_TOKEN'],recap:['COURTLISTENER_API_TOKEN'],uspto_odp:['USPTO_API_KEY'],uspto_tsdr:['USPTO_TSDR_API_KEY'],fca_register:['FCA_AUTH_EMAIL','FCA_AUTH_KEY'],fca_handbook:['FCA_HANDBOOK_CONTRACT_FILE'],acra_marketplace:['ACRA_CONTRACT_FILE'],iras:['IRAS_CLIENT_ID','IRAS_CLIENT_SECRET']};
    return {network_checked:false,statuses:Object.fromEntries(Object.entries(sources).map(([id,vars])=>[id,{status:vars.every(v=>process.env[v]?.trim())?'configuration_present_not_authenticated':'needs_configuration',missing_environment_variables:vars.filter(v=>!process.env[v]?.trim())}])),keyless_sources:['ACRA selected data.gov.sg dataset search','Find Case Law bounded retrieval','Singapore public judgment permitted retrieval'],singapore_statutes_extraction_window_open:singaporeExtractionAllowed(),paid_recap_enabled:process.env.RECAP_PAID_FETCH_ENABLED==='true',warning:'Configuration presence is not authentication, entitlement, a paid-action approval or successful retrieval. Account contracts also require their mapped credential variables.'};
  }
  if(name==='list_us_congress_bills'||name==='get_us_congress_bill') {
    const congress=integer(a.congress,undefined,1,300);const types=['hr','s','hjres','sjres','hconres','sconres','hres','sres'];if(a.bill_type&&!types.includes(a.bill_type))throw new Error('Invalid bill type');
    let path=`/v3/bill/${congress}`;
    if(name==='get_us_congress_bill'){if(!types.includes(a.bill_type))throw new Error('bill_type is required');path+=`/${a.bill_type}/${integer(a.bill_number,undefined,1,100000)}`;const r=a.resource??'record';if(!['record','actions','amendments','text'].includes(r))throw new Error('Invalid bill resource');if(r!=='record')path+=`/${r}`;}
    else if(a.bill_type)path+=`/${a.bill_type}`;
    const url=new URL(path,'https://api.congress.gov');url.searchParams.set('format','json');url.searchParams.set('limit',String(integer(a.limit,10)));url.searchParams.set('offset',String(integer(a.offset,0,0,1000)));
    const data=await request(url,{headers:{'X-Api-Key':secret('CONGRESS_API_KEY')}});
    if(name==='list_us_congress_bills') {if(!Array.isArray(data.bills))throw new Error('Congress.gov returned no valid bill list');const title=a.title_contains?text(a.title_contains,'title_contains').toLowerCase():null;return {...provenance('Congress.gov',url,'This is a bounded bill-list page, not an exhaustive keyword search. A bill is not enacted law.',{filter_scope:'returned_page_only',version_basis:'Use bill updateDate and dated actions/text versions.'}),results:data.bills.filter(b=>!title||String(b.title).toLowerCase().includes(title)),pagination:data.pagination};}
    return {...provenance('Congress.gov',url,'Verify enacted-law references, actions and text-version dates. Proposed bills are not controlling law.'),record:data};
  }
  if(name==='search_us_pacer_cases') {
    const env=a.environment??'qa';if(!['qa','production'].includes(env))throw new Error('Invalid PACER environment');
    if(env==='production'&&(process.env.PACER_PRODUCTION_ENABLED!=='true'||a.paid_access_approved!==true))throw new Error('Billable PACER production lookup needs PACER_PRODUCTION_ENABLED=true and explicit paid_access_approved.');
    const url=new URL(`https://${env==='qa'?'qa-pcl':'pcl'}.uscourts.gov/pcl-public-api/rest/cases/find`);url.searchParams.set('page',String(integer(a.page,0,0,20)));
    const record=await request(url,{method:'POST',headers:{'X-NEXT-GEN-CSO':secret(env==='qa'?'PACER_QA_TOKEN':'PACER_TOKEN'),'Content-Type':'application/json'},body:{caseTitle:text(a.case_title,'case_title')}});
    return {...provenance('PACER Case Locator',url,'Federal case index, not state-court coverage, a complete docket or litigation clearance.',{environment:env,access_status:env==='qa'?'qa_response_not_live_verification':'retrieved',billable:env==='production'}),record};
  }
  if(['get_us_recap_record','request_us_recap_pdf','get_us_recap_fetch_status'].includes(name)) {
    const headers={Authorization:`Token ${secret('COURTLISTENER_API_TOKEN')}`};const base='https://www.courtlistener.com/api/rest/v4';let url,record;
    if(name==='get_us_recap_record'){if(!['dockets','docket-entries','recap-documents'].includes(a.resource))throw new Error('Invalid RECAP resource');url=`${base}/${a.resource}/${integer(a.identifier,undefined,1,2147483647)}/`;record=await request(url,{headers});}
    if(name==='get_us_recap_fetch_status'){url=`${base}/recap-fetch/${integer(a.request_id,undefined,1,2147483647)}/`;record=await request(url,{headers});}
    if(name==='request_us_recap_pdf') {
      if(process.env.RECAP_PAID_FETCH_ENABLED!=='true'||a.paid_access_approved!==true||a.public_archive_approved!==true||a.confirmed_public_document!==true)throw new Error('RECAP purchase disabled: explicit paid/public-archive approvals and confirmation of a public unrestricted document are required.');
      const id=integer(a.recap_document_id,undefined,1,2147483647);url=`${base}/recap-fetch/`;
      const body=new URLSearchParams({request_type:'2',recap_document:String(id),pacer_username:secret('PACER_USERNAME'),pacer_password:secret('PACER_PASSWORD')});headers['Content-Type']='application/x-www-form-urlencoded';
      record=await request(url,{method:'POST',headers,body:body.toString()});
    }
    return {...provenance('CourtListener RECAP',url,'RECAP coverage may be incomplete. A fetch request is asynchronous and may fail; request creation is not proof of document retrieval. Paid fetch adds content to the public archive.',{operation_status:name==='request_us_recap_pdf'?'submitted_check_request_status':'response_requires_review'}),record};
  }
  if(name==='search_us_patent_applications'||name==='get_us_patent_application') {
    const headers={'X-API-KEY':secret('USPTO_API_KEY')};let url,record;
    if(name==='search_us_patent_applications'){url='https://api.uspto.gov/api/v1/patent/applications/search';headers['Content-Type']='application/json';record=await request(url,{method:'POST',headers,body:{q:text(a.query,'query'),pagination:{offset:0,limit:integer(a.limit,10)}}});}
    else{url=`https://api.uspto.gov/api/v1/patent/applications/${text(a.application_number,'application_number',/^\d{8}$/)}`;record=await request(url,{headers});}
    return {...provenance('USPTO Open Data Portal',url,'Published patent-application data only. Verify application identity, status/date, claims and prosecution record; not patent validity or freedom-to-operate clearance.'),record};
  }
  if(name==='get_us_trademark_status') {
    const serial=text(a.serial_number,'serial_number',/^\d{8}$/);const url=`https://tsdrapi.uspto.gov/ts/cd/casestatus/sn${serial}/info.xml`;
    const {body}=await request(url,{json:false,headers:{'USPTO-API-KEY':secret('USPTO_TSDR_API_KEY'),Accept:'application/xml'}});
    if(!/^\s*(?:<\?xml[^>]*>\s*)?</.test(body)||/<html\b/i.test(body))throw new Error('TSDR did not return status XML');
    const value=htmlText(body);const max=integer(a.max_chars,12000,1000,20000);return {...provenance('USPTO TSDR',url,'One serial-number status record only, not a trademark search or clearance.'),identifier:serial,text_extract:value.slice(0,max),truncated:value.length>max};
  }
  if(name==='get_uk_fca_handbook')return configuredLookup('FCA_HANDBOOK','provision',{reference:text(a.reference,'reference')},['handbook.fca.org.uk','www.handbook.fca.org.uk']);
  if(name==='get_sg_legislation') {
    const path=text(a.legislation_path,'legislation_path',/^(?:Act|SL)\/[A-Za-z0-9-]+$/);const url=new URL(`https://sso.agc.gov.sg/${path}`);url.searchParams.set('WholeDoc','1');
    if(a.valid_date)url.searchParams.set('ValidDate',text(a.valid_date,'valid_date',/^\d{8}$/));
    if(!singaporeExtractionAllowed())return {...provenance('Singapore Statutes Online',url,'SSO automated extraction is permitted only 03:00–07:00 Asia/Singapore under its terms.',{access_status:'outside_permitted_extraction_window',terms_url:'https://sso.agc.gov.sg/Terms-of-Use'}),retrieved_at:null,text_extract:null,manual_url:url.href};
    const {body,last_modified}=await request(url,{json:false});return {...provenance('Singapore Statutes Online',url,'Verify commencement, amendments, historical version and source provision numbering. No AGC endorsement.',{requested_valid_date:a.valid_date??null,last_modified,terms_url:'https://sso.agc.gov.sg/Terms-of-Use'}),...extractHtml(body,integer(a.max_chars,12000,1000,20000))};
  }
  if(name==='get_sg_public_judgment') {
    if(!['permitted_research','permission_obtained'].includes(a.use_basis))throw new Error('Specify permitted research or obtained permission; commercial reuse may require permission.');
    const url=singaporeJudgmentUrl(a.url);const {body,last_modified}=await request(url,{json:false});
    return {...provenance('Singapore public judgments',url,'Public material only. Check actual judgment versus summary, appeal history, paragraph references and source reuse terms. No eLitigation filing or private case-file access.',{use_basis:a.use_basis,last_modified,terms_url:'https://www.judiciary.gov.sg/terms-of-use'}),...extractHtml(body,integer(a.max_chars,12000,1000,20000))};
  }
  throw new Error(`Unknown research connector: ${name}`);
}
