import path from 'node:path';
import {chromium} from 'playwright';

// Reuse an installed browser; this module never installs a browser or dependency.
export function launchReviewBrowser(options={}) {
  const executablePath=process.env.QA_BROWSER_EXECUTABLE??(process.platform==='win32'
    ?path.join(process.env.ProgramFiles??'C:/Program Files','Google/Chrome/Application/chrome.exe')
    :undefined);
  return chromium.launch({executablePath,headless:true,...options});
}
