# Hämta de 4 senaste händelserna från Windows Defender-loggen
$events = Get-WinEvent -FilterHashtable @{
    LogName = 'Microsoft-Windows-Windows Defender/Operational'
    Id      = 1116, 1117
} -MaxEvents 4 -ErrorAction SilentlyContinue

Write-Host "=== Windows Defender Telemetri (Event ID 1116 & 1117) ===" -ForegroundColor Cyan

if ($events) {
    $events | Format-List TimeCreated, Id, Message
} else {
    Write-Host "Inga logghändelser hittades. Kör 'python av-test.py' först!" -ForegroundColor Red
}
