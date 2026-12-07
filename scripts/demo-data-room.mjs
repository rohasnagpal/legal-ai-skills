#!/usr/bin/env node
// Synthetic local demonstration only. Creates temporary storage and always removes it.
import {mkdtemp,rm} from 'node:fs/promises';
import {tmpdir} from 'node:os';
import {join} from 'node:path';
import {fileURLToPath} from 'node:url';
import {callTool} from '../plugins/legal-ai-skills/mcp/data-room-server.mjs';
const directory=await mkdtemp(join(tmpdir(),'legal-data-room-demo-'));
const previous={...process.env};
try{
 Object.assign(process.env,{LEGAL_AI_DATA_ROOM_ROOT:directory,LEGAL_AI_DATA_ROOM_PRINCIPAL:'synthetic-demo-owner',LEGAL_AI_DATA_ROOM_ADMIN:'true',LEGAL_AI_DATA_ROOM_IMPORT_ROOTS:fileURLToPath(new URL('../examples/data-room/synthetic-merger',import.meta.url))});
 const room=await callTool('create_data_room',{title:'Synthetic India–Singapore combination with UK/US subsidiaries'});
 const batch=await callTool('ingest_data_room_folder',{room_id:room.room_id,source_directory:process.env.LEGAL_AI_DATA_ROOM_IMPORT_ROOTS});
 const result=await callTool('search_data_room',{room_id:room.room_id,query:'consent indemnity',limit:3});
 const audit=await callTool('get_data_room_audit',{room_id:room.room_id});
 console.log(JSON.stringify({synthetic_only:true,ingestion:batch.files.map(f=>({filename:f.filename,status:f.status})),retrieved:result.results,coverage:result.retrieval_coverage,audit_chain_verified:audit.chain_verified,storage:'Temporary local store; removed when this demo finishes. No APIs, external documents or paid services were invoked.'},null,2));
}finally{
 for(const key of Object.keys(process.env))if(!(key in previous))delete process.env[key];Object.assign(process.env,previous);
 await rm(directory,{recursive:true,force:true});
}
