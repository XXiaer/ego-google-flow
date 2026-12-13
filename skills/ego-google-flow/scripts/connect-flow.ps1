[CmdletBinding()]
param(
    [ValidatePattern('^https://flow\.google\.com/project/[a-zA-Z0-9_-]+/?$')]
    [string]$ProjectUrl,
    [switch]$CheckOnly
)

# Run after reading "ego-browser skill". Never submit, create a Flow project or change settings.
$ErrorActionPreference = 'Stop'
$spaceName = 'Flow-' + [guid]::NewGuid().ToString('N').Substring(0,12)
$url = if ($ProjectUrl) { $ProjectUrl } else { 'https://flow.google.com/' }
$mode = if ($ProjectUrl) { 'project' } else { 'home' }
$source = @'
const task = await createTaskSpace('SPACE_NAME');
const p = task.page('p1');
await p.goto('FLOW_URL');
const ready = await p.waitForFunction(mode => {
  if (location.hostname !== 'flow.google.com') return false;
  if (mode === 'project') return !!document.querySelector('[contenteditable=true]');
  return !!document.querySelector('a[href^=\'/project/\']') ||
    Array.from(document.querySelectorAll('button')).some(b =>
      /new project|create project|\u65b0\u589e\u5c08\u6848|\u65b0\u5efa\u9879\u76ee|\u521b\u5efa\u9879\u76ee/i.test(b.innerText));
}, 'FLOW_MODE', {timeout:15000}).catch(()=>false);
console.log(JSON.stringify({space:task.name,page:'p1',mode:'FLOW_MODE',ready,
 host:await p.evaluate(()=>location.hostname)}));
if (!ready) throw new Error('Flow UI is not ready. Check for sign-in or a changed layout.');
'@
$source = $source.Replace('SPACE_NAME',$spaceName).Replace('FLOW_URL',$url).Replace('FLOW_MODE',$mode)
$source = $source -replace '[\r\n]+', ' '
Write-Host "Ego space: $spaceName"
& ego-browser nodejs -e $source
if ($LASTEXITCODE -ne 0) { throw "Inspect the existing Ego space $spaceName before continuing." }
if ($CheckOnly) {
    & ego-browser nodejs -e "const task=await useTaskSpace('$spaceName'); await task.finish({keep:[]});"
    if ($LASTEXITCODE -ne 0) { throw "Could not finish $spaceName." }
}
