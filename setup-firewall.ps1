# Run this script in an elevated (Administrator) PowerShell to allow Android devices
# on your local Wi-Fi to reach the Fundora C++ backend on TCP port 8080.

$ruleName = "Fundora C++ Backend (TCP 8080)"
$existing = Get-NetFirewallRule -DisplayName $ruleName -ErrorAction SilentlyContinue

if ($existing) {
    Write-Host "Firewall rule '$ruleName' already exists."
} else {
    New-NetFirewallRule `
        -DisplayName $ruleName `
        -Direction Inbound `
        -Protocol TCP `
        -LocalPort 8080 `
        -Action Allow `
        -Profile Private,Domain
    Write-Host "Added inbound Windows Firewall rule for TCP port 8080."
}
