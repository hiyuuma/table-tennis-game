// Capability probe only. Never changes the environment's browser/WebGL policy.
import {createRequire} from 'node:module';
import {writeFileSync} from 'node:fs';
const require = createRequire(import.meta.url);
const {chromium} = require(process.env.PLAYWRIGHT_MODULE || '/opt/hatch/skills/spaces/ts-runtime/dist/node_modules/playwright');
const result = {timestamp_utc:new Date().toISOString(), executable:process.env.BROWSER_BIN || '/opt/meta-chromium/chrome', status:'NOT_RUN', web_game_test:'NOT_RUN'};
let browser;
try {
  browser = await chromium.launch({executablePath:result.executable, headless:true, args:['--no-sandbox']});
  const page = await browser.newPage();
  await page.setContent('<canvas id="canvas"></canvas>');
  result.webgl2 = await page.evaluate(() => !!document.querySelector('canvas').getContext('webgl2'));
  result.status = result.webgl2 ? 'PASS_CAPABILITY_ONLY' : 'BLOCKED';
} catch (error) {
  result.status = 'BLOCKED';
  result.error = error.message;
} finally {
  if (browser) await browser.close();
}
writeFileSync(new URL('../reports/browser_probe.json',import.meta.url), JSON.stringify(result,null,2)+'\n');
console.log(result.status, result.error?.match(/Hatch WebGL[^\n]+/)?.[0] || 'WebGL2: '+result.webgl2);
