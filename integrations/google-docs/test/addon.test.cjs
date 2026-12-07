const {test} = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const root = path.join(__dirname, '../src');
function runtime(options = {}) {
  const calls = [], paragraphs = [];
  let locked = false;
  const tab = {getId: () => options.tab || 'tab-1', asDocumentTab: () => ({getBody: () => ({appendParagraph: t => paragraphs.push(t)})})};
  const doc = {getId: () => 'doc-1', getActiveTab: () => tab, getSelection: () => options.selection || null};
  const ctx = vm.createContext({
    DocumentApp: {getActiveDocument: () => doc, ElementType: {TEXT: 'TEXT'}},
    LockService: {getDocumentLock: () => ({tryLock: () => (locked = true), releaseLock: () => {locked = false;}})},
    UrlFetchApp: {fetch: (url, args) => {
      calls.push({url, args});
      if (options.network) throw new Error('secret transport details');
      return {getResponseCode: () => options.status || 200,
        getContentText: () => options.body === undefined ? JSON.stringify({candidates: [{finishReason: 'STOP', content: {parts: [{text: 'Proposed wording'}]}}]}) : options.body};
    }}
  });
  for (const file of ['Prompts.gs', 'Code.gs']) vm.runInContext(fs.readFileSync(path.join(root, file), 'utf8'), ctx);
  return {ctx, calls, paragraphs, locked: () => locked};
}
function request(extra = {}) {
  return {action: 'review', apiKey: 'test-key', model: 'gemini-2.5-flash', jurisdiction: 'India',
    party: 'Buyer', text: 'Clause 1: Payment within 30 days.', instructions: '', consent: true, ...extra};
}
function range(text, start, end) {
  return {getElement: () => ({getType: () => 'TEXT', asText: () => ({getText: () => text})}),
    isPartial: () => start !== undefined, getStartOffset: () => start, getEndOffsetInclusive: () => end};
}
test('only supplied excerpt is sent; key is in header, not URL or payload', () => {
  const {ctx, calls} = runtime();
  assert.equal(ctx.runLegalTask(request()).text, 'Proposed wording');
  assert.equal(calls.length, 1);
  assert.equal(calls[0].args.headers['x-goog-api-key'], 'test-key');
  assert.ok(!calls[0].url.includes('test-key'));
  assert.ok(!calls[0].args.payload.includes('test-key'));
  const body = JSON.parse(calls[0].args.payload);
  assert.equal(JSON.parse(body.contents[0].parts[0].text).selectedDocumentText, request().text);
  assert.match(body.systemInstruction.parts[0].text, /No research, MCP/);
});
test('validation blocks requests before network access', () => {
  const {ctx, calls} = runtime();
  for (const invalid of [{consent: false}, {party: ''}, {jurisdiction: ''}, {model: '../bad'},
    {apiKey: 'bad\nkey'}, {action: 'unknown'}, {text: ''}, {text: 'a'.repeat(20001)},
    {action: 'draft', text: '', instructions: ''}]) assert.throws(() => ctx.runLegalTask(request(invalid)));
  assert.equal(calls.length, 0);
});
test('draft permits no selection when instructions are supplied', () => {
  const {ctx} = runtime();
  assert.equal(ctx.runLegalTask(request({action: 'draft', text: '', instructions: 'Draft a payment clause'})).text, 'Proposed wording');
});
test('HTTP and transport errors do not disclose provider bodies or secrets', () => {
  for (const status of [400, 401, 403, 404, 429, 500]) {
    const {ctx} = runtime({status, body: 'secret-key and client document'});
    assert.throws(() => ctx.runLegalTask(request()), error => /Gemini returned HTTP/.test(error.message) && !/secret|client document/.test(error.message));
  }
  assert.throws(() => runtime({network: true}).ctx.runLegalTask(request()), /Could not reach Gemini/);
});
test('blocked, incomplete, malformed and empty responses cannot become insertable results', () => {
  for (const body of ['invalid json', '{}', JSON.stringify({candidates: [{finishReason: 'MAX_TOKENS'}]}),
    JSON.stringify({candidates: [{finishReason: 'STOP', content: {parts: [{text: 'internal', thought: true}]}}]})]) {
    assert.throws(() => runtime({body}).ctx.runLegalTask(request()));
  }
});
test('capture respects partial offsets and paragraph boundaries', () => {
  const {ctx} = runtime({selection: {getRangeElements: () => [range('abcDEFghi', 3, 5), range('Second')]}});
  const result = ctx.captureSelection();
  assert.equal(result.text, 'DEF\nSecond');
  assert.equal(result.tabId, 'tab-1');
});
test('missing and unsupported selections fail clearly', () => {
  assert.throws(() => runtime().ctx.captureSelection(), /Select document text/);
  const {ctx} = runtime({selection: {getRangeElements: () => [{getElement: () => ({getType: () => 'TABLE'})}]}});
  assert.throws(() => ctx.captureSelection(), /plain text/);
});
test('approved insertion appends only to original document tab and releases lock', () => {
  const {ctx, paragraphs, locked} = runtime();
  assert.throws(() => ctx.insertApprovedText({documentId: 'other', tabId: 'tab-1', text: 'Draft'}), /Return to/);
  assert.throws(() => ctx.insertApprovedText({documentId: 'doc-1', tabId: 'other', text: 'Draft'}), /Return to/);
  assert.equal(paragraphs.length, 0);
  ctx.insertApprovedText({documentId: 'doc-1', tabId: 'tab-1', text: 'Approved\nSecond line'});
  assert.deepEqual(paragraphs, ['Approved', 'Second line']);
  assert.equal(locked(), false);
});
test('sidebar JavaScript parses and does not render model HTML or persist keys', () => {
  const html = fs.readFileSync(path.join(root, 'Sidebar.html'), 'utf8');
  new vm.Script(html.match(/<script>([\s\S]*?)<\/script>/)[1]);
  assert.doesNotMatch(html, /innerHTML|localStorage|sessionStorage/);
  const server = fs.readFileSync(path.join(root, 'Code.gs'), 'utf8');
  assert.doesNotMatch(server, /Logger\.|console\.|PropertiesService|CacheService/);
  const manifest = JSON.parse(fs.readFileSync(path.join(root, 'appsscript.json'), 'utf8'));
  assert.ok(manifest.oauthScopes.includes('https://www.googleapis.com/auth/documents.currentonly'));
  assert.equal(manifest.oauthScopes.length, 3);
});
