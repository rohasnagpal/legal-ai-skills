// Shared transport for optional read-only source adapters. No redirects or retries of paid requests.
import { readFile } from 'node:fs/promises';
export const stringField = (description = '') => ({ type: 'string', minLength: 1, maxLength: 1000, description });
export const intField = (maximum = 20) => ({ type: 'integer', minimum: 1, maximum, default: Math.min(10, maximum) });
export function tool(name, description, properties, required = []) {
  return { name, description, inputSchema: { type: 'object', properties, required, additionalProperties: false } };
}
export function text(value, label, pattern = /^.{1,1000}$/s) {
  if (typeof value !== 'string' || !pattern.test(value.trim())) throw new Error(`${label} is invalid`);
  return value.trim();
}
export function integer(value, fallback, min = 1, max = 20) {
  const n = value ?? fallback;
  if (!Number.isInteger(n) || n < min || n > max) throw new Error(`Integer must be between ${min} and ${max}`);
  return n;
}
export function secret(name) {
  const value = process.env[name]?.trim();
  if (!value) throw new Error(`Not configured: set ${name} and restart the MCP server. No lookup was performed.`);
  return value;
}
export function clean(value) {
  const secrets = Object.entries(process.env).filter(([k,v]) => /(?:KEY|SECRET|TOKEN|PASSWORD|AUTH_EMAIL|USERNAME|CLIENT_ID)$/.test(k) && v?.length >= 4).map(([,v]) => v);
  const redact = s => secrets.reduce((out, key) => out.split(key).join('[REDACTED]'), s);
  function walk(x) {
    if (typeof x === 'string') return redact(x);
    if (Array.isArray(x)) return x.map(walk);
    if (x && typeof x === 'object') return Object.fromEntries(Object.entries(x).map(([k,v]) => [k, /^(?:api[_-]?key|access[_-]?token|authorization|password|clientsecret|clientid|x-next-gen-cso|x-.*(?:key|secret))$/i.test(k) ? '[REDACTED]' : walk(v)]));
    return x;
  }
  return walk(value);
}
export function provenance(source, url, warning, extra = {}) {
  const safe = new URL(url); for (const key of ['api_key','apikey','access_token']) safe.searchParams.delete(key);
  return { source, source_url: safe.href, retrieved_at: new Date().toISOString(), access_status: 'retrieved', coverage_warning: warning, ...extra };
}
export async function request(url, { method = 'GET', headers = {}, body, json = true } = {}) {
  const controller = new AbortController(); const timer = setTimeout(() => controller.abort(), 30000);
  try {
    const response = await fetch(url, { method, headers: { Accept: json ? 'application/json' : 'text/html,application/xml', 'User-Agent': 'Legal-AI-Skills-by-Rohas (+https://github.com/rohasnagpal/legal-ai-skills)', ...headers }, ...(body === undefined ? {} : { body: typeof body === 'string' ? body : JSON.stringify(body) }), redirect: 'error', signal: controller.signal });
    if (!response.ok) throw new Error(`Source returned HTTP ${response.status}; no successful lookup. Check entitlement, quota and source availability.`);
    if (Number(response.headers.get('content-length')) > 2_000_000) throw new Error('Source response exceeds the 2 MB bounded retrieval limit');
    let raw = ''; const decoder = new TextDecoder(); let size = 0;
    if (response.body?.getReader) {
      const reader = response.body.getReader();
      while (true) { const {done,value} = await reader.read(); if (done) break; size += value.byteLength; if (size > 2_000_000) { await reader.cancel(); throw new Error('Source response exceeds the 2 MB bounded retrieval limit'); } raw += decoder.decode(value,{stream:true}); }
      raw += decoder.decode();
    } else { raw = await response.text(); if (Buffer.byteLength(raw) > 2_000_000) throw new Error('Source response exceeds the 2 MB bounded retrieval limit'); }
    if (!json) return { body: raw, last_modified: response.headers.get('last-modified'), etag: response.headers.get('etag') };
    try { return clean(JSON.parse(raw)); } catch { throw new Error('Source did not return valid JSON; no successful lookup.'); }
  } catch (error) {
    if (error?.name === 'AbortError') throw new Error('Source request timed out; no successful lookup.');
    if (/^Source /.test(error.message)) throw error;
    throw new Error('Source request failed; no successful lookup. Credentials and response bodies are omitted.');
  } finally { clearTimeout(timer); }
}
export function htmlText(html) {
  return String(html).replace(/<(script|style|nav|header|footer)\b[^>]*>[\s\S]*?<\/\1>/gi, ' ').replace(/<[^>]*>/g,' ').replace(/&nbsp;/g,' ').replace(/&amp;/g,'&').replace(/&lt;/g,'<').replace(/&gt;/g,'>').replace(/&quot;/g,'"').replace(/&#39;/g,"'").replace(/\s+/g,' ').trim();
}
export function extractHtml(html, max = 12000) {
  if (/captcha|cf-chl-|access denied|verify you are human|just a moment|javascript is disabled|enable javascript/i.test(html)) throw new Error('Source presented an access challenge or JavaScript-only page. Use the official source manually; no verified extract is available.');
  let container = html.match(/<(?:main|article)\b[^>]*>([\s\S]*?)<\/(?:main|article)>/i)?.[1];
  // The public eLitigation GD viewer uses nested divs rather than main/article.
  if (!container) {
    const start = /<div\b[^>]*\bid=["']divJudgement["'][^>]*>/i.exec(html);
    if (start) {
      const rest = html.slice(start.index + start[0].length); let depth = 1;
      for (const tag of rest.matchAll(/<\/?div\b[^>]*>/gi)) {
        depth += /^<\//.test(tag[0]) ? -1 : 1;
        if (depth === 0) { container = rest.slice(0, tag.index); break; }
      }
    }
  }
  if (!container) throw new Error('Source content structure is unsupported; no verified extract is available.');
  const value = htmlText(container); if (value.length < 100) throw new Error('Source returned insufficient substantive text; use manual retrieval.');
  return { text_extract: value.slice(0,max), truncated: value.length > max, extraction_warning: 'Bounded plain-text extract; verify provision/paragraph numbering and omitted structure on the original.' };
}
// Account-only APIs: load explicit administrator-verified lookup contracts, never guess private endpoints.
export async function configuredLookup(source, operation, args, hosts) {
  const path = secret(`${source}_CONTRACT_FILE`);
  const config = JSON.parse(await readFile(path, 'utf8'));
  const item = config.operations?.[operation];
  if (!config.verified_at || !config.documentation_url || !item || item.read_only !== true || !['GET','POST'].includes(item.method)) throw new Error('Verified read-only account contract required; no lookup was performed.');
  const url = new URL(item.url); const docs = new URL(config.documentation_url);
  if (docs.protocol !== 'https:' || !hosts.includes(docs.hostname) || url.protocol !== 'https:' || !hosts.includes(url.hostname) || url.username || url.password || url.port || url.hash || url.search) throw new Error('Account contract must use an approved HTTPS source host without credentials or query parameters.');
  if (/(?:submit|delete|filing|payment|subscription|top.?up)/i.test(url.pathname)) throw new Error('Only read-only lookup operations are allowed.');
  const headers = {}; for (const [header,env] of Object.entries(item.header_env || {})) { if (!/^[A-Za-z][A-Za-z0-9-]*$/.test(header) || !new RegExp(`^${source}_[A-Z0-9_]+$`).test(env)) throw new Error('Invalid account header mapping'); const prefix = item.header_prefix?.[header] ?? ''; if (!['','Bearer ','Token '].includes(prefix)) throw new Error('Invalid credential header prefix'); headers[header] = prefix + secret(env); }
  if (!Object.keys(headers).length) throw new Error('Account contract requires credential header mappings.');
  const values = {};
  for (const [arg,field] of Object.entries(item.parameter_map || {})) {
    if (!/^[a-zA-Z][a-zA-Z0-9_]*$/.test(field) || !Object.hasOwn(args,arg)) throw new Error('Invalid account parameter mapping');
    values[field] = args[arg];
  }
  if (!Object.keys(values).length) throw new Error('Account contract requires an explicit lookup parameter mapping.');
  if (item.method === 'GET') for (const [key,value] of Object.entries(values)) url.searchParams.set(key,String(value));
  else headers['Content-Type'] = 'application/json';
  const record = await request(url, { method: item.method, headers, ...(item.method === 'POST' ? {body:values} : {}) });
  return { ...provenance(source,url,'Account-scoped lookup; verify identifiers, returned dates, provider status codes and entitlement. Configuration does not prove source verification.', { contract_verified_at: config.verified_at, documentation_url: config.documentation_url, response_status: 'provider_response_requires_review' }), record };
}
