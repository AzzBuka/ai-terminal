# module/Get-AICommand.psd1 - Module Manifest
@{
    ModuleVersion     = '1.0.0'
    GUID              = 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'
    Author            = 'YOUR_USERNAME'
    Description       = 'Windows terminal AI assistant via Ollama. Converts Russian task descriptions to CMD/PowerShell commands.'
    PowerShellVersion = '5.1'
    RootModule        = 'Get-AICommand.psm1'
    FunctionsToExport = @('Get-AICommand')
    AliasesToExport   = @('ai')
    PrivateData       = @{
        PSData = @{
            Tags       = @('Ollama', 'AI', 'Terminal', 'Windows', 'PowerShell')
            ProjectUri = 'https://github.com/YOUR_USERNAME/ai-terminal'
            LicenseUri = 'https://github.com/YOUR_USERNAME/ai-terminal/blob/main/LICENSE'
        }
    }
}
