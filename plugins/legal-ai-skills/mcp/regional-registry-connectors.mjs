import { tool, stringField as str, intField, text, integer, secret, request, provenance, configuredLookup } from './connector-utils.mjs';
export const REGISTRY_TOOLS = [
  tool('search_sg_acra_entities','Search one explicitly identified ACRA data.gov.sg dataset by name or UEN. Monthly snapshots, not a live comprehensive registry clearance.',{query:str(),dataset_id:str('ACRA dataset ID from the official catalogue; each query covers only this dataset.'),limit:intField(),offset:{type:'integer',minimum:0,maximum:1000}},['query','dataset_id']),
  tool('get_sg_acra_marketplace_record','Read an entitled ACRA profile, financial record or trustBar verification using an administrator-verified account API contract. May consume paid credits; explicit approval required.',{operation:{type:'string',enum:['entity_profile','financial_information','trustbar_verification']},identifier:str('UEN or document verification identifier required by the subscribed API.'),paid_access_approved:{type:'boolean',const:true}},['operation','identifier','paid_access_approved']),
  tool('check_sg_gst_registration','Check IRAS GST registration using the approved sandbox or production API. Requires client credentials and onboarding; no tax filing.',{registration_id:str('UEN or GST registration number. Do not supply personal NRIC identifiers.'),environment:{type:'string',enum:['sandbox','production'],default:'sandbox'}},['registration_id']),
  tool('search_uk_fca_register','Search firms in the FCA Financial Services Register using registered API credentials; no bulk extraction.',{query:str()},['query']),
  tool('get_uk_fca_firm','Get an FCA firm record, permissions or requirements by firm reference number. Match contact details and exact permissions; no regulatory clearance.',{frn:str(),resource:{type:'string',enum:['record','permissions','requirements','disciplinary_history'],default:'record'}},['frn'])
];
export async function registryConnector(name,args) {
  if (name === 'search_sg_acra_entities') {
    const dataset = text(args.dataset_id,'dataset_id',/^d_[a-f0-9]{32}$/); const query = text(args.query,'query');
    const limit=integer(args.limit,10); const offset=integer(args.offset,0,0,1000);
    const url=new URL('https://data.gov.sg/api/action/datastore_search'); url.searchParams.set('resource_id',dataset);url.searchParams.set('q',query);url.searchParams.set('limit',String(limit));url.searchParams.set('offset',String(offset));
    const data=await request(url); if(data.success!==true || !Array.isArray(data.result?.records)) throw new Error('ACRA dataset query failed; no registry conclusion is available.');
    return {...provenance('ACRA open data / data.gov.sg',url,'Single selected dataset only. Confirm the dataset publisher is ACRA; snapshots update monthly. No result is not proof an entity does not exist.',{dataset_id:dataset,snapshot_date:data.result?.last_modified ?? null, snapshot_warning:'Verify snapshot date in the official dataset catalogue; retrieval date is not data currency.',catalogue_url:`https://data.gov.sg/datasets/${dataset}/view`}),total_in_dataset:data.result.total,offset,results:data.result.records.slice(0,limit)};
  }
  if (name==='get_sg_acra_marketplace_record') {
    if(args.paid_access_approved!==true) throw new Error('Explicit approval to consume ACRA subscription credits is required. No lookup was performed.');
    const op=text(args.operation,'operation',/^(entity_profile|financial_information|trustbar_verification)$/); const id=text(args.identifier,'identifier',/^[A-Za-z0-9-]{3,100}$/);
    return configuredLookup('ACRA',op,{identifier:id},['www.bizfile.gov.sg','api.bizfile.gov.sg','www.acra.gov.sg','apim.acra.gov.sg']);
  }
  if(name==='check_sg_gst_registration') {
    const id=text(args.registration_id,'registration_id',/^[A-Za-z0-9]{8,12}$/).toUpperCase();
    if(/^[STFGM]\d{7}[A-Z]$/.test(id)) throw new Error('Personal NRIC/FIN lookup is outside this business-only tool.');
    const environment=args.environment??'sandbox';if(!['sandbox','production'].includes(environment)) throw new Error('Invalid IRAS environment');
    if(environment==='production' && process.env.IRAS_PRODUCTION_ENABLED!=='true') throw new Error('IRAS production requires approved onboarding and IRAS_PRODUCTION_ENABLED=true; no test calls to production.');
    const client=secret('IRAS_CLIENT_ID');const key=secret('IRAS_CLIENT_SECRET');
    const url=environment==='sandbox'?'https://apisandbox.iras.gov.sg/iras/sb/GSTListing/SearchGSTRegistered':'https://apiservices.iras.gov.sg/iras/prod/GSTListing/SearchGSTRegistered';
    const data=await request(url,{method:'POST',headers:{'X-IBM-Client-Id':client,'X-IBM-Client-Secret':key,'Content-Type':'application/json'},body:{clientID:client,regID:id}});
    if(![10,20].includes(data.returnCode)) throw new Error('IRAS did not report a successful lookup. Do not infer registration or non-registration.');
    return {...provenance('IRAS GST Register',url,'GST registration only, not tax clearance or proof of entity legitimacy.',{environment,identifier:id,provider_return_code:data.returnCode,access_status:environment==='sandbox'?'sandbox_response_not_live_verification':data.returnCode===20?'retrieved_with_provider_warning':'retrieved'}),record:data.data,provider_info:data.info};
  }
  if(name==='search_uk_fca_register'||name==='get_uk_fca_firm') {
    const base='https://register.fca.org.uk/services/V0.1';let url;
    if(name==='search_uk_fca_register'){url=new URL(`${base}/Search`);url.searchParams.set('q',text(args.query,'query'));url.searchParams.set('type','firm');}
    else {const frn=text(args.frn,'frn',/^\d{5,10}$/);const resource=args.resource??'record';const suffix={record:'',permissions:'/Permissions',requirements:'/Requirements',disciplinary_history:'/DisciplinaryHistory'}[resource];if(suffix===undefined)throw new Error('Invalid FCA resource');url=new URL(`${base}/Firm/${frn}${suffix}`);}
    const record=await request(url,{headers:{'X-Auth-Email':secret('FCA_AUTH_EMAIL'),'X-Auth-Key':secret('FCA_AUTH_KEY')}});
    return {...provenance('FCA Financial Services Register',url,'One firm lookup. Verify exact entity, permissions, restrictions, status date and contact details; not a guarantee or regulatory clearance.',{response_status:'provider_response_requires_review'}),record};
  }
  throw new Error(`Unknown registry connector: ${name}`);
}
