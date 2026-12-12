
$Folder = "H:\contoh_folder"

$TI = "NT SERVICE\TrustedInstaller"
$SYSTEM = "NT AUTHORITY\SYSTEM"
$ADMIN = "BUILTIN\Administrators"
$EVERYONE = "Everyone"

if (!(Test-Path -LiteralPath $Folder)) {
    Write-Host "Folder tidak ditemukan!" -ForegroundColor Red
    exit
}

# Ambil ACL
$ACL = Get-Acl -LiteralPath $Folder

# Putus inheritance
$ACL.SetAccessRuleProtection($true, $false)

# Hapus seluruh ACL lama
$ACL.Access | ForEach-Object {
    $ACL.RemoveAccessRuleSpecific($_)
}

# TrustedInstaller Full Control
$TIrule = New-Object System.Security.AccessControl.FileSystemAccessRule(
    $TI,
    "FullControl",
    "ContainerInherit,ObjectInherit",
    "None",
    "Allow"
)

# SYSTEM Read & Execute
$SYSrule = New-Object System.Security.AccessControl.FileSystemAccessRule(
    $SYSTEM,
    "ReadAndExecute",
    "ContainerInherit,ObjectInherit",
    "None",
    "Allow"
)

# Administrators Read & Execute
$ADMINrule = New-Object System.Security.AccessControl.FileSystemAccessRule(
    $ADMIN,
    "ReadAndExecute",
    "ContainerInherit,ObjectInherit",
    "None",
    "Allow"
)

# Everyone Read & Execute
$EVERULE = New-Object System.Security.AccessControl.FileSystemAccessRule(
    $EVERYONE,
    "ReadAndExecute",
    "ContainerInherit,ObjectInherit",
    "None",
    "Allow"
)

$ACL.AddAccessRule($TIrule)
$ACL.AddAccessRule($SYSrule)
$ACL.AddAccessRule($ADMINrule)
$ACL.AddAccessRule($EVERULE)

# Ubah Owner
$ACL.SetOwner(
    [System.Security.Principal.NTAccount]$TI
)

# Terapkan ACL
Set-Acl -LiteralPath $Folder -AclObject $ACL

# Terapkan ownership TrustedInstaller ke seluruh isi
icacls "$Folder" /setowner "$TI" /T /C

Write-Host "Proteksi TrustedInstaller diterapkan!" -ForegroundColor Green
