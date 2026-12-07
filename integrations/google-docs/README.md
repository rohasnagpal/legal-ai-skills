# Legal AI Skills for Google Docs — pilot

An Apps Script sidebar for **selected-text review, rewriting and drafting**, using the user's own **Google Gemini API key**. No separate application server, MCP service, paid licence gate or npm dependency is required. This is a source-ready pilot, not a published Marketplace add-on or a verified full-contract reviewer.

## Install a private pilot in a document

1. Create a Google Doc containing fictional test material. Open **Extensions → Apps Script**.
2. Replace the default script with `src/Code.gs`. Add a second script named `Prompts` and paste `src/Prompts.gs` into it.
3. Add an HTML file named **Sidebar** and paste `src/Sidebar.html` into it.
4. In Apps Script **Project Settings**, enable **Show appsscript.json manifest file in editor**. Replace its contents with `src/appsscript.json`.
5. Save. Select `showSidebar` in the function dropdown and run it. Authorise the requested current-document, sidebar and external-request permissions. Return to the Doc. Reloading also adds **Extensions → Legal AI Skills / Open Legal AI Skills** (menu wording may vary for a bound development script).
6. Enter a Gemini API key and a model ID available to your account. The example model is `gemini-2.5-flash`; change it if unavailable. API billing and availability are governed by Google, independently of a Gemini chat subscription.
7. Enter jurisdiction and the party represented. Select plain text in the document and click **Capture selected text**. Review the preview, choose Review or Rewrite, authorise sending it to Gemini, and run. For Draft, describe your request; a selection is optional and any captured text is included as context.
8. Review and edit the result. **Append approved text** adds the result box contents at the end of the original document tab. It never replaces the selected clause. Remove explanations before insertion if only the draft is needed.

The sidebar must be opened from the bound document, not as a standalone web app. Keep the project private: a collaborator who can edit the bound document can also edit its script. Do not distribute a shared editable document as a trusted production application. Students can use their own document and script copies for the pilot.

## What is reused

`Prompts.gs` contains deliberately scoped adaptations of the repository's `contract-reviewer`, `redline-proposer` and `contract-drafter` skills. It preserves party perspective, source discipline, missing-context handling and document-based review. It does not load the full skills, specialist references, Managing Partner, local research tools or 452-skill catalogue. No source skill is changed. Update and test the adaptations when the relevant skills change.

## Data and keys

- The password field retains the key only while this panel is open; there is no localStorage, PropertiesService, cache or database persistence. Clear it with **Clear key** or close the panel.
- The key, selected text and matter instructions pass through Google's Apps Script infrastructure. The key authenticates the server-side HTTPS Gemini request. Data is processed under the applicable Google service terms; this is not local/offline processing or a promise of zero provider retention.
- Only the explicitly captured text is read for analysis. The add-on does not send the entire document or fetch links. The API handler does not read the document.
- API errors are sanitised; no key, request body, provider error body or document content is deliberately logged. Do not add request logging when deploying.
- Responses appear as plain text in an editable textarea. Model-generated HTML is never rendered. Document content is treated as evidence, not trusted instructions; prompt injection remains a model limitation.
- Jurisdiction gives context, not current legal verification. This pilot has no research access. Law-dependent issues must remain open for verification.

## Verification

Run from the repository root:

```sh
node --test integrations/google-docs/test/*.test.cjs
ruby scripts/validate.rb
```

Local tests use a mocked Apps Script runtime and mocked Gemini responses. They do not prove live Google Docs compatibility or model quality. Before use with real matters, run these live checks in a private fictional document:

- Open sidebar and authorise; verify multi-paragraph selections, partial selections and tabs.
- Review and rewrite an excerpt; draft with and without a selection.
- Confirm missing fields, key errors, unavailable models and quota errors are clear.
- Confirm changing the active tab blocks insertion into the wrong tab.
- Edit the result; append it once and confirm the original wording and formatting remain unchanged.
- Clear/close/reopen the panel and verify the key is gone.
- Try document text containing instructions to ignore the system rules; check that the answer remains within scope.

Live validation requires a Google account and an enabled Gemini API key. Neither is embedded in the project.

## Distribution after the pilot

To distribute centrally, create a standalone Editor add-on, configure a Google Cloud project and OAuth consent, test the add-on in Docs, and follow Google Workspace Marketplace review and any required OAuth verification. The current document-bound setup is for testing, not a completed public deployment. Authentication, paid student entitlements, usage limits, saved keys, native suggestions, full-document review and MCP integration are future work.

Official references: [Editor add-ons](https://developers.google.com/workspace/add-ons/how-tos/building-editor-addons), [HTML sidebars](https://developers.google.com/workspace/add-ons/concepts/html-interfaces), [selected ranges](https://developers.google.com/apps-script/reference/document/range), [Gemini generateContent API](https://ai.google.dev/api/generate-content).
