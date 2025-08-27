$Target = "Vlan"
$ModuleName="PSPHPIPAM"
Context "$Target" -tag "API" {
    Remove-Module $ModuleName -ErrorAction SilentlyContinue |Out-Null
    Import-Module "$PSScriptRoot\..\$ModuleName"
    if(test-path "$PSScriptRoot\..\phpipam_env_vars.ps1"){
        . "$PSScriptRoot\..\phpipam_env_vars.ps1"
    }else{
        throw "can not found $("$PSScriptRoot\..\phpipam_env_vars.ps1")"
    }

    try {
        Invoke-WebRequest -Uri $PHPIPAM_HTTP_URL -ErrorAction stop | out-null
    } catch {
        $script:PSDefaultParameterValues = @{
            'It:Skip' = $true
        }
    }
    context "$Target Test Using Cred Auth (SSL with user token)" -Tag API {

        It "New-PhpIpamSession using cred auth (SSL with user token)" {
            New-PhpIpamSession -useCredAuth -PhpIpamApiUrl "$PHPIPAM_HTTPS_URL/api" -AppID $PHPIPAM_SSL_WITH_USER_TOKERN_APPID -userName $PHPIPAM_USER_NAME -password $PHPIPAM_USER_PASS | Should -Be true
        }

        $script:vlan = $null
        $vlanName = "vlan-test-ps"
        $vlanNumber = "3999"

        it "Create vlan should work"{
            Remove-PhpIpamVlan -Name $vlanName -ErrorAction SilentlyContinue | Out-Null
            $script:vlan = New-PhpIpamVlan -Params @{name=$vlanName; number=$vlanNumber}
            $script:vlan | Should -Not -BeNullOrEmpty
            $script:vlan.name | Should -Be $vlanName
            $script:vlan.number | Should -Be $vlanNumber
        }

        it "Get Vlans should work"{
            Get-PhpIpamVlans | Should -Not -BeNullOrEmpty
        }

        it "Get Vlan by ID should work"{
            $retrievedVlan = Get-PhpIpamVlan -ID $script:vlan.id
            $retrievedVlan | Should -Not -BeNullOrEmpty
            $retrievedVlan.name | Should -Be $vlanName
            $retrievedVlan.number | Should -Be $vlanNumber
        }

        it "Delete vlan should work"{
            Remove-PhpIpamVlan -ID $script:vlan.id | Should -Be $true
        }

        it "Get Vlan by ID after delete should be null or empty"{
            Get-PhpIpamVlan -ID $script:vlan.id | Should -BeNullOrEmpty
        }
    }
}
