// Current scientific-editor regression; no hosted API, image cache or reference screenshots.
process.env.QA_OUTPUT??='audit/editor-review';
await import('./scientific-audit-browser.mjs');
