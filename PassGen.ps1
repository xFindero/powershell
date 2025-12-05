function New-RandomPassword {
    param(
        [Parameter(Mandatory=$false)]
        [int]$Length = 16,

        [switch]$IncludeUppercase = $true,
        [switch]$IncludeLowercase = $true,
        [switch]$IncludeNumbers = $true,
        [switch]$IncludeSymbols = $true,
        [switch]$ExcludeAmbiguous = $true,  # Excludes 0,O,1,l,I etc.
        [switch]$CopyToClipboard
    )

    # Character sets
    $lower   = 'abcdefghjkmnpqrstuvwxyz'      # excluded: i,l,o
    $upper   = 'ABCDEFGHJKMNPQRSTUVWXYZ'      # excluded: I,O
    $numbers = '23456789'                     # excluded: 0,1
    $symbols = '!@#$%^&*_-+=?<>.,'

    # Ambiguous characters to exclude if requested
    if (-not $ExcludeAmbiguous) {
        $lower   = 'abcdefghijklmnopqrstuvwxyz'
        $upper   = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'
        $numbers = '0123456789'
    }

    $chars = ''
    $chars += if ($IncludeLowercase)  { $lower }   else { '' }
    $chars += if ($IncludeUppercase)   { $upper }   else { '' }
    $chars += if ($IncludeNumbers)    { $numbers } else { '' }
    $chars += if ($IncludeSymbols)    { $symbols } else { '' }

    if ($chars.Length -eq 0) {
        Throw "Error: No character types selected. You must include at least one character type."
    }

    # Ensure at least one character from each selected type (for better entropy)
    $password = @()
    if ($IncludeLowercase)  { $password += $lower   | Get-Random -Count 1 }
    if ($IncludeUppercase)  { $password += $upper   | Get-Random -Count 1 }
    if ($IncludeNumbers)    { $password += $numbers | Get-Random -Count 1 }
    if ($IncludeSymbols)    { $password += $symbols | Get-Random -Count 1 }

    # Fill the rest randomly
    for ($i = $password.Count; $i -lt $Length; $i++) {
        $password += $chars | Get-Random -Count 1
    }

    # Shuffle
    $securePassword = ($password | Get-Random -Count $Length) -Shuffle) -join ''

    if ($CopyToClipboard) {
        $securePassword | Set-Clipboard
        Write-Host "Password copied to clipboard!" -ForegroundColor Green
    }

    return $securePassword
}

# Examples of usage:

# Default 16-char password (all character types, no ambiguous chars)
New-RandomPassword

# 20-character password
New-RandomPassword -Length 20

# Only letters and numbers, include ambiguous characters
New-RandomPassword -Length 12 -IncludeSymbols:$false -ExcludeAmbiguous:$false

# Copy directly to clipboard
#New-RandomPassword -Length 18 -CopyToClipboard