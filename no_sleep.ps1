param($minutes = 200)

$myshell = New-Object -com "Wscript.Shell"

for ($i = 0; $i -lt $minutes; $i++) {
  Start-Sleep -Seconds 60
  echo 'sleeping'
  $myshell.sendkeys(".")
}