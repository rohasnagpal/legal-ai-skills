/** Legal AI Skills — Google Docs pilot. No keys or document content are persisted. */
function onOpen() {
  DocumentApp.getUi().createAddonMenu().addItem('Open Legal AI Skills', 'showSidebar').addToUi();
}
function onInstall() { onOpen(); }
function showSidebar() {
  DocumentApp.getUi().showSidebar(HtmlService.createHtmlOutputFromFile('Sidebar').setTitle('Legal AI Skills'));
}

function captureSelection() {
  var doc = DocumentApp.getActiveDocument();
  var selection = doc.getSelection();
  if (!selection) throw new Error('Select document text first, then capture it.');
  var chunks = selection.getRangeElements().map(function(range) {
    var element = range.getElement();
    if (element.getType() !== DocumentApp.ElementType.TEXT) {
      throw new Error('Select plain text only. Tables, images and other objects are not supported in this pilot.');
    }
    var text = element.asText().getText();
    return range.isPartial() ? text.substring(range.getStartOffset(), range.getEndOffsetInclusive() + 1) : text;
  });
  var text = chunks.join('\n');
  if (!text.trim()) throw new Error('The selection contains no text.');
  if (text.length > 20000) throw new Error('Select up to 20,000 characters.');
  return {text: text, documentId: doc.getId(), tabId: doc.getActiveTab().getId()};
}

function runLegalTask(request) {
  if (!request || !['review', 'rewrite', 'draft'].includes(request.action)) throw new Error('Choose a supported action.');
  var key = bounded_(request.apiKey, 300, 'API key');
  if (!/^[A-Za-z0-9_-]+$/.test(key)) throw new Error('Check the Gemini API key.');
  var model = bounded_(request.model, 100, 'Model');
  if (!/^gemini-[a-zA-Z0-9.-]+$/.test(model)) throw new Error('Enter a Gemini model ID, for example gemini-2.5-flash.');
  var jurisdiction = bounded_(request.jurisdiction, 200, 'Jurisdiction');
  var party = bounded_(request.party, 200, 'Party represented');
  var instructions = bounded_(request.instructions || '', 4000, 'Instructions', true);
  var text = bounded_(request.text || '', 20000, 'Selected text', request.action === 'draft');
  if (request.action === 'draft' && !instructions) throw new Error('Describe the clause or document to draft.');
  if (request.consent !== true) throw new Error('Confirm permission to send this material to Google Gemini.');
  var system = legalPrompt_(request.action);
  var user = JSON.stringify({jurisdiction: jurisdiction, partyRepresented: party,
    instructions: instructions, selectedDocumentText: text});
  var response;
  try {
    response = UrlFetchApp.fetch('https://generativelanguage.googleapis.com/v1beta/models/' + model + ':generateContent', {
      method: 'post', contentType: 'application/json', headers: {'x-goog-api-key': key},
      payload: JSON.stringify({systemInstruction: {parts: [{text: system}]},
        contents: [{role: 'user', parts: [{text: user}]}], generationConfig: {maxOutputTokens: 8192}}),
      muteHttpExceptions: true
    });
  } catch (error) { throw new Error('Could not reach Gemini. Check your connection and try again.'); }
  var status = response.getResponseCode();
  if (status !== 200) {
    // Never expose raw provider bodies: they may contain request material or credentials.
    var advice = {400: 'Check the model and request settings.', 401: 'Check your API key.',
      403: 'Check API key permissions and regional availability.', 404: 'Check that your account supports this model.',
      429: 'Check your API quota or billing, then try again later.'};
    throw new Error('Gemini returned HTTP ' + status + '. ' + (advice[status] || 'Try again later.'));
  }
  var data;
  try { data = JSON.parse(response.getContentText()); }
  catch (error) { throw new Error('Gemini returned an unreadable response.'); }
  var candidate = data.candidates && data.candidates[0];
  if (!candidate || candidate.finishReason !== 'STOP') {
    throw new Error('Gemini did not return a complete answer. Try a shorter selection or different instructions.');
  }
  var output = ((candidate.content && candidate.content.parts) || []).filter(function(part) {
    return typeof part.text === 'string' && !part.thought;
  }).map(function(part) { return part.text; }).join('\n');
  if (!output.trim() || output.length > 60000) throw new Error('No usable answer was returned. Try a smaller request.');
  return {text: output, model: data.modelVersion || model};
}

function bounded_(value, limit, label, optional) {
  if (typeof value !== 'string' || value.length > limit || (!optional && !value.trim())) {
    throw new Error(label + ' is required and must be within ' + limit + ' characters.');
  }
  return value.trim();
}

/** Append approved text to the same tab; never overwrite or replace original text. */
function insertApprovedText(request) {
  if (!request) throw new Error('No result to insert.');
  var text = bounded_(request.text, 60000, 'Approved text');
  var doc = DocumentApp.getActiveDocument();
  if (doc.getId() !== request.documentId || doc.getActiveTab().getId() !== request.tabId) {
    throw new Error('Return to the document tab where you started this request.');
  }
  var lock = LockService.getDocumentLock();
  if (!lock || !lock.tryLock(5000)) throw new Error('Document busy. Try again.');
  try {
    var body = doc.getActiveTab().asDocumentTab().getBody();
    text.split('\n').forEach(function(line) { body.appendParagraph(line); });
  } finally { lock.releaseLock(); }
  return 'Approved text appended to the end of this document tab.';
}

function getDocumentContext() {
  var doc = DocumentApp.getActiveDocument();
  return {documentId: doc.getId(), tabId: doc.getActiveTab().getId()};
}
